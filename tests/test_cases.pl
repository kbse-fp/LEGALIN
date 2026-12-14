/*  tests/test_cases.pl -- the 24 test cases (TC-01 to TC-24) in plunit

    Owner: D (QA and report lead). Cases and expected outputs:
    tests/cases.pl, described in tests/cases.md.
    Run:   make test-cases
           swipl -g run_tests -t halt tests/test_cases.pl

    For every case:
      status       every document gets its expected status (status/4)
      api          the API path (json_io + hasil) gives the same statuses
                   as status/4, from the same profile sent as JSON
      sitasi       each expected Dokumen-Ref pair is cited in the
                   explanation of that document (penjelasan/3)
      penjelasan   every wajib document has a reason chain, and every
                   source it cites exists in sumber/3 (C1); every
                   belum_dapat_ditentukan document says what is missing
      konsisten    ten runs of the API path give identical results
      bersih       no case fact is left in working memory afterwards
*/

:- prolog_load_context(directory, Dir),
   file_directory_name(Dir, Root),
   asserta(user:file_search_path(legalin, Root)).

:- ensure_loaded(legalin('kb/legalin')).
:- ensure_loaded(legalin('tests/cases')).
:- use_module(legalin('server/json_io')).
:- use_module(legalin('server/hasil')).
:- use_module(legalin('server/referensi')).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

:- if(exists_source(library(json))).
:- use_module(library(json)).
:- else.
:- use_module(library(http/json)).
:- endif.

%   hasil_api(+Profil, -Hasil): the result dict from the API path, with the
%   profile sent as a JSON text, exactly as the HTTP handler receives it.
hasil_api(Profil, Hasil) :-
    json_profil(Profil, Teks),
    atom_json_dict(Teks, Dict, [value_string_as(string)]),
    once(profil_dari_json(Dict, uji_api, "", Facts, Tanggal)),
    once(evaluasi_json(uji_api, Facts, Tanggal, Hasil)).

status_api(Hasil, Pasangan) :-
    findall(D-S, ( dokumen(D, _, _),
                   member(Dok, Hasil.dokumen), Dok.id == D, S = Dok.status ),
            Pasangan).

dengan_profil(U, Profil, Goal) :-
    fakta_profil(U, Profil, Facts),
    setup_call_cleanup(load_case(U, Facts), Goal, clear_case(U)).

:- begin_tests(kasus).

test(status, [forall(kasus(Id, _, _, _, _, _)), true(Hasil == Harapan)]) :-
    kasus(Id, _, Profil, _, _, _),
    harapan(Id, Harapan0),
    status_aturan(k, Profil, Hasil0),
    % Report only the documents that differ, labelled with the case.
    findall(D-S, ( member(D-S, Hasil0), \+ memberchk(D-S, Harapan0) ), Hasil1),
    findall(D-S, ( member(D-S, Harapan0), \+ memberchk(D-S, Hasil0) ), Harapan1),
    Hasil = Id-Hasil1,
    Harapan = Id-Harapan1.

test(api, [forall(kasus(Id, _, _, _, _, _)), true(Api == Aturan)]) :-
    kasus(Id, _, Profil, _, _, _),
    status_aturan(k, Profil, Aturan0),
    hasil_api(Profil, Hasil),
    status_api(Hasil, Api0),
    Api = Id-Api0,
    Aturan = Id-Aturan0.

test(sitasi, [forall(( kasus(Id, _, _, _, _, Sitasi), member(D-Ref, Sitasi) ))]) :-
    kasus(Id, _, Profil, _, _, _),
    dengan_profil(k, Profil,
        ( penjelasan(k, D, Langkah),
          (   once(langkah_ref(Langkah, Ref))
          ->  true
          ;   format(user_error, "~w: ~w does not cite ~w~n", [Id, D, Ref]),
              fail
          ) )).

test(penjelasan, [forall(kasus(Id, _, _, _, _, _))]) :-
    kasus(Id, _, Profil, _, _, _),
    hasil_api(Profil, Hasil),
    forall(member(Dok, Hasil.dokumen),
           penjelasan_lengkap(Id, Dok)).

test(konsisten, [forall(kasus(Id, _, _, _, _, _)), true(N == 1)]) :-
    kasus(Id, _, Profil, _, _, _),
    % Compared as JSON text: dict tags are fresh variables in every run.
    findall(T, ( between(1, 10, _), hasil_api(Profil, H),
                 atom_json_dict(T, H, [width(0)]) ),
            Semua),
    sort(Semua, Beda),
    length(Beda, N).

test(bersih, [forall(kasus(Id, _, _, _, _, _))]) :-
    kasus(Id, _, Profil, _, _, _),
    hasil_api(Profil, _),
    status_aturan(k, Profil, _),
    \+ kbli_pengguna(_, _, _),
    \+ modal(_, _),
    \+ omzet(_, _),
    \+ jawaban(_, _, _),
    \+ tanggal_periksa(_).

:- end_tests(kasus).

penjelasan_lengkap(Id, Dok) :-
    (   Dok.status == wajib
    ->  Dok.alasan \== [],
        forall(member(A, Dok.alasan),
               ( A.langkah \== [],
                 forall(member(L, A.langkah), sumber_terdaftar(Id, Dok.id, L.sumber.id)) ))
    ;   Dok.status == belum_dapat_ditentukan
    ->  (   Dok.info_kurang \== [] -> true
        ;   Dok.alasan \== []
        )
    ;   forall(member(A, Dok.alasan),
               forall(member(L, A.langkah), sumber_terdaftar(Id, Dok.id, L.sumber.id)))
    ),
    !.
penjelasan_lengkap(Id, Dok) :-
    format(user_error, "~w: explanation of ~w is incomplete~n", [Id, Dok.id]),
    fail.

sumber_terdaftar(_, _, Ref) :-
    sumber(Ref, _, _), !.
sumber_terdaftar(Id, D, Ref) :-
    format(user_error, "~w: ~w cites ~w, which is not in sumber/3~n", [Id, D, Ref]),
    fail.
