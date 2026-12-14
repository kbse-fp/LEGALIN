/*  server/api.pl -- HTTP routes and handlers

    Owner: C (integration engineer). Contract: docs/API.md.

    One prefix handler on /api/ routes every request, so unknown paths and
    wrong methods get the JSON error body from API.md instead of the
    library's HTML pages. Each request runs inside catch/3; api_error/4 terms
    become their status and body, anything else becomes a 500 whose details
    go to the server log only.
*/

:- module(api, [ server_start/2, server_stop/1 ]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- if(exists_source(library(json))).
:- use_module(library(json)).          % SWI-Prolog 10 and newer
:- else.
:- use_module(library(http/json)).     % SWI-Prolog 9
:- endif.
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(errors).
:- use_module(json_io).
:- use_module(referensi).
:- use_module(hasil).

maks_body(16384).   % API.md, "Basics": maximum request body 16 KB

:- http_handler(root(api), api_root, [prefix, spawn([])]).

%!  server_start(+Port, +Static) is det.
%   Starts the HTTP server. Static is a directory to serve at / (demo mode,
%   the built frontend in web/dist) or none.
server_start(Port, Static) :-
    (   Static == none
    ->  true
    ;   http_handler(root(.), statis(Static), [prefix, id(statis)])
    ),
    http_server(http_dispatch, [port(Port)]).

%   statis(+Dir, +Request): a file from the built frontend. The app routes
%   with the URL hash (#/periksa), so any other path that is not a file is
%   a plain 404. http_reply_from_files/3 fails on a missing file and throws
%   a permission error on a path outside Dir (such as /../etc/passwd); the
%   dispatcher would turn both into a 500, the first one showing server
%   paths. Neither is served, and both get the same 404.
statis(Dir, Request) :-
    (   catch(http_reply_from_files(Dir, [indexes(['index.html'])], Request),
              error(permission_error(_, _, _), _),
              fail)
    ->  true
    ;   http_404([], Request)
    ).

server_stop(Port) :-
    http_stop_server(Port, []).

api_root(Request) :-
    catch(rute(Request), E, balas_error(E)).

balas_error(E) :-
    (   E = api_error(_, _, _, _) -> true ; print_message(error, E) ),
    error_ke_json(E, Status, Body),
    reply_json_dict(Body, [status(Status)]).

% --------------------------------------------------------------- routing

rute(Request) :-
    memberchk(method(Method), Request),
    memberchk(path(Path), Request),
    segmen(Path, Segmen),
    (   endpoint(Segmen, Boleh)
    ->  (   Method == Boleh
        ->  layani(Segmen, Request)
        ;   upcase_atom(Boleh, Metode),
            format(string(P), "Gunakan metode ~w untuk alamat ini.", [Metode]),
            gagal(metode_tidak_diizinkan, P, null)
        )
    ;   gagal(tidak_ditemukan, "Alamat API tidak ditemukan.", null)
    ).

%   '/api/sumber/lamp_IL_14' -> [sumber, lamp_IL_14]
segmen(Path, Segmen) :-
    atomic_list_concat(Bagian, '/', Path),
    exclude(==(''), Bagian, [api|Segmen]).

endpoint([health],     get).
endpoint([kbli],       get).
endpoint([pertanyaan], get).
endpoint([sumber, _],  get).
endpoint([evaluasi],   post).
endpoint([bandingkan], post).

% -------------------------------------------------------------- handlers

layani([health], _) :-
    health_json(Dict),
    reply_json_dict(Dict).
layani([kbli], Request) :-
    (   memberchk(search(Query), Request), memberchk(versi=V, Query)
    ->  atom_string(Versi, V)
    ;   Versi = semua
    ),
    kbli_json(Versi, Daftar),
    reply_json_dict(_{kbli: Daftar}).
layani([pertanyaan], _) :-
    pertanyaan_json(Daftar),
    reply_json_dict(_{pertanyaan: Daftar}).
layani([sumber, Id], _) :-
    sumber_json(Id, Dict),
    reply_json_dict(Dict).
layani([evaluasi], Request) :-
    baca_json(Request, Body),
    id_kasus(U),
    profil_dari_json(Body, U, "", Facts, Tanggal),
    evaluasi_json(U, Facts, Tanggal, Hasil),
    reply_json_dict(Hasil).
layani([bandingkan], Request) :-
    baca_json(Request, Body),
    (   is_dict(Body)
    ->  true
    ;   gagal(validasi_gagal, "Isi permintaan harus berupa objek JSON.", null)
    ),
    dict_keys(Body, Kunci),
    (   member(K, Kunci), \+ memberchk(K, [sebelum, sesudah])
    ->  format(string(P), "Kolom ~w tidak dikenal.", [K]),
        gagal(validasi_gagal, P, K)
    ;   true
    ),
    sisi(Body, sebelum, S1),
    sisi(Body, sesudah, S2),
    id_kasus(U1), id_kasus(U2),
    profil_dari_json(S1, U1, "sebelum.", F1, T1),
    profil_dari_json(S2, U2, "sesudah.", F2, T2),
    bandingkan_json(profil(U1, F1, T1), profil(U2, F2, T2), Hasil),
    reply_json_dict(Hasil).

sisi(Body, Nama, Profil) :-
    (   get_dict(Nama, Body, Profil)
    ->  true
    ;   format(string(P), "Profil ~w belum diisi.", [Nama]),
        gagal(validasi_gagal, P, Nama)
    ).

dict_keys(Dict, Kunci) :-
    dict_pairs(Dict, _, Pairs),
    pairs_keys(Pairs, Kunci).

%   A fresh profile ID per request; case facts are thread-local as well.
id_kasus(U) :-
    flag(legalin_kasus, N, N + 1),
    format(atom(U), 'u~d', [N]).

% ------------------------------------------------------------ JSON body

baca_json(Request, Body) :-
    maks_body(Maks),
    (   memberchk(content_length(L), Request), L > Maks
    ->  gagal(body_terlalu_besar, "Isi permintaan melebihi 16 KB.", null)
    ;   true
    ),
    catch(http_read_json_dict(Request, Body, [value_string_as(string)]),
          E,
          json_salah(E)).

json_salah(E) :-
    (   E = api_error(_, _, _, _)
    ->  throw(E)
    ;   gagal(json_tidak_valid, "Isi permintaan bukan JSON yang valid.", null)
    ).
