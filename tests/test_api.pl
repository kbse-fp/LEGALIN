/*  tests/test_api.pl -- tests for the HTTP API (server/)

    Owner: C (integration engineer). Contract: docs/API.md.
    Run:   make test-api
           swipl -g run_tests -t halt tests/test_api.pl

    Starts the server on a free port and calls it over HTTP, so routing,
    validation, error bodies, and JSON shapes are tested the way the frontend
    sees them. Works in both modes: "stub" (kb/rules/ not loaded, example
    answer) and "aktif" (the rules answer).
*/

:- prolog_load_context(directory, Dir),
   file_directory_name(Dir, Root),
   asserta(user:file_search_path(legalin, Root)).

:- ensure_loaded(legalin('kb/legalin')).
:- use_module(legalin('server/api')).
:- use_module(legalin('server/json_io')).
:- use_module(legalin('server/referensi')).
:- use_module(library(http/http_open)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_client)).
:- use_module(library(plunit)).
:- use_module(library(lists)).

:- dynamic port_uji/1.

mulai :-
    server_start(Port, none),
    assertz(port_uji(Port)).

selesai :-
    retract(port_uji(Port)),
    server_stop(Port).

url(Path, Url) :-
    port_uji(Port),
    format(atom(Url), 'http://localhost:~w/api/~w', [Port, Path]).

%   get(+Path, -Status, -Dict) and post(+Path, +Body, -Status, -Dict)
get(Path, Status, Dict) :-
    url(Path, Url),
    http_open(Url, In, [status_code(Status)]),
    call_cleanup(json_read_dict(In, Dict, [value_string_as(string)]), close(In)).

post(Path, Body, Status, Dict) :-
    url(Path, Url),
    (   string(Body) -> Data = string('application/json', Body) ; Data = json(Body) ),
    http_post(Url, Data, Dict,
              [status_code(Status), json_object(dict), value_string_as(string)]).

warung(_{kegiatan: [_{versi: "kbli2020", kode: "56102"}],
         modal: 200000000, omzet: 600000000,
         jawaban: _{produk_wajib_halal: "ya", menjual_minuman_beralkohol: "tidak"},
         tanggal_periksa: "2026-11-30"}).

error_kode(Dict, Kode, Field) :-
    atom_string(KA, Dict.error.kode), KA == Kode,
    (   Field == null -> Dict.error.field == null ; Dict.error.field == Field ).

:- begin_tests(api, [setup(mulai), cleanup(selesai)]).

% ---------------------------------------------------------- reference data

test(health) :-
    get(health, 200, D),
    D.status == "ok",
    D.jumlah_fakta == 151,
    memberchk(D.mode_aturan, ["aktif", "stub"]).

test(kbli_semua) :-
    get(kbli, 200, D),
    length(D.kbli, 23).

test(kbli_2025_padanan) :-
    get('kbli?versi=kbli2025', 200, D),
    length(D.kbli, 10),
    member(K, D.kbli), K.kode == "56101", !,
    K.pola == "pecah",
    length(K.padanan, 3).

test(kbli_versi_salah) :-
    get('kbli?versi=kbli1990', 400, D),
    error_kode(D, validasi_gagal, "versi").

test(pertanyaan) :-
    get(pertanyaan, 200, D),
    member(P, D.pertanyaan), P.atribut == "gedung_bersama_berizin", !.

test(sumber_dengan_url) :-
    get('sumber/lamp_IL_14', 200, D),
    D.pasal == "Lampiran I.L No. 14",
    D.diakses == "2026-11-30",
    string(D.url).

test(sumber_tidak_ada) :-
    get('sumber/tidak_ada', 404, D),
    error_kode(D, tidak_ditemukan, null).

% ------------------------------------------------------- routing and errors

test(alamat_tidak_ada) :-
    get(tidak_ada, 404, D),
    error_kode(D, tidak_ditemukan, null).

test(metode_salah) :-
    post(health, _{}, 405, D),
    error_kode(D, metode_tidak_diizinkan, null).

test(json_rusak) :-
    post(evaluasi, "{bukan json", 400, D),
    error_kode(D, json_tidak_valid, null).

test(body_terlalu_besar) :-
    length(Cs, 17000), maplist(=(0'a), Cs), string_codes(S, Cs),
    post(evaluasi, _{kegiatan: [], catatan: S}, 413, D),
    error_kode(D, body_terlalu_besar, null).

% -------------------------------------------------------------- validation

test(kegiatan_kosong) :-
    post(evaluasi, _{kegiatan: []}, 400, D),
    error_kode(D, validasi_gagal, "kegiatan").

test(kolom_tidak_dikenal) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2020", kode: "56102"}], modl: 5}, 400, D),
    error_kode(D, validasi_gagal, "modl").

test(modal_negatif) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2020", kode: "56102"}], modal: -1}, 400, D),
    error_kode(D, validasi_gagal, "modal").

test(modal_pecahan) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2020", kode: "56102"}], modal: 1.5}, 400, D),
    error_kode(D, validasi_gagal, "modal").

test(kode_bukan_lima_angka) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2020", kode: "561"}]}, 400, D),
    error_kode(D, validasi_gagal, "kegiatan[0].kode").

test(kode_tidak_dikenal) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2020", kode: "99999"}]}, 422, D),
    error_kode(D, kbli_tidak_dikenal, "kegiatan[0].kode").

test(kegiatan_ganda) :-
    K = _{versi: "kbli2020", kode: "56102"},
    post(evaluasi, _{kegiatan: [K, K]}, 400, D),
    error_kode(D, validasi_gagal, "kegiatan").

test(pilihan_bukan_padanan) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2025", kode: "56101"}],
                     pilihan_kbli: _{'56101': "56303"}}, 422, D),
    error_kode(D, pilihan_kbli_tidak_valid, "pilihan_kbli.56101").

test(jawaban_tidak_dikenal) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2020", kode: "56102"}],
                     jawaban: _{punya_kucing: "ya"}}, 400, D),
    error_kode(D, validasi_gagal, "jawaban.punya_kucing").

test(tanggal_tidak_ada) :-
    post(evaluasi, _{kegiatan: [_{versi: "kbli2020", kode: "56102"}],
                     tanggal_periksa: "2026-02-30"}, 400, D),
    error_kode(D, validasi_gagal, "tanggal_periksa").

test(bandingkan_field_per_sisi) :-
    warung(W),
    post(bandingkan, _{sebelum: W, sesudah: W.put(modal, -1)}, 400, D),
    error_kode(D, validasi_gagal, "sesudah.modal").

% ---------------------------------------------- conversion to case facts

test(null_tidak_jadi_fakta) :-
    profil_dari_json(_{kegiatan: [_{versi: "kbli2020", kode: "56102"}],
                       modal: null, omzet: 5,
                       jawaban: _{produk_wajib_halal: null, gedung_bersama_berizin: "tidak"},
                       tanggal_periksa: "2026-11-30"},
                     u, "", Facts, Tanggal),
    Tanggal == date(2026, 11, 30),
    msort(Facts, Urut),
    msort([kbli_pengguna(u, kbli2020, '56102'), omzet(u, 5),
           jawaban(u, gedung_bersama_berizin, tidak),
           tanggal_periksa(date(2026, 11, 30))], Urut).

test(pilihan_jadi_jawaban) :-
    profil_dari_json(_{kegiatan: [_{versi: "kbli2025", kode: "56101"}],
                       pilihan_kbli: _{'56101': "56102"}},
                     u, "", Facts, _),
    memberchk(jawaban(u, pilih_kbli('56101'), '56102'), Facts).

% ------------------------------------------------------------- evaluation

test(evaluasi_bentuk) :-
    warung(W),
    post(evaluasi, W, 200, D),
    D.tanggal_periksa == "2026-11-30",
    D.skala.usaha.nilai == "mikro",
    forall(member(Dok, D.dokumen),
           ( memberchk(Dok.status, ["wajib", "tidak_wajib", "belum_dapat_ditentukan"]),
             is_list(Dok.alasan), is_list(Dok.info_kurang), is_list(Dok.catatan) )).

% With the rules loaded, the warung example from API.md must come out as documented.
test(evaluasi_contoh_api_md, [condition(mode_aturan(aktif))]) :-
    warung(W),
    post(evaluasi, W, 200, D),
    length(D.dokumen, 15),
    D.ringkasan.wajib == 3,
    D.ringkasan.tidak_wajib == 8,
    D.ringkasan.belum_dapat_ditentukan == 4,
    member(Nib, D.dokumen), Nib.id == "nib", !,
    Nib.status == "wajib".

test(bandingkan_bentuk) :-
    warung(W),
    post(bandingkan, _{sebelum: W, sesudah: W.put(modal, 3000000000)}, 200, D),
    is_list(D.perubahan),
    _ = D.sebelum.dokumen,
    _ = D.sesudah.dokumen.

% The compare example in API.md: a restaurant (56101) grows from micro to small.
test(bandingkan_skala_berubah, [condition(mode_aturan(aktif))]) :-
    R = _{kegiatan: [_{versi: "kbli2020", kode: "56101"}], modal: 800000000,
          omzet: 1500000000, jawaban: _{}, tanggal_periksa: "2026-11-30"},
    post(bandingkan, _{sebelum: R, sesudah: R.put(modal, 3000000000)}, 200, D),
    member(P, D.perubahan), P.dokumen == "sertifikat_standar_terverifikasi", !,
    P.ke == "wajib".

:- end_tests(api).

% ------------------------------------------------ static files (demo mode)

% In demo mode (make run) the server also serves the built frontend. A path
% that is not a file must be a plain 404, not a 500 that shows server paths.
:- dynamic statis_uji/2.

mulai_statis :-
    tmp_file(legalin_statis, Dir),
    make_directory(Dir),
    directory_file_path(Dir, 'index.html', Index),
    setup_call_cleanup(open(Index, write, Out), format(Out, "<p>ok</p>~n", []), close(Out)),
    server_start(Port, Dir),
    assertz(statis_uji(Port, Dir)).

selesai_statis :-
    retract(statis_uji(Port, Dir)),
    server_stop(Port),
    delete_directory_and_contents(Dir).

statis_get(Path, Status, Body) :-
    statis_uji(Port, _),
    format(atom(Url), 'http://localhost:~w~w', [Port, Path]),
    http_open(Url, In, [status_code(Status)]),
    call_cleanup(read_string(In, _, Body), close(In)).

:- begin_tests(statis, [setup(mulai_statis), cleanup(selesai_statis)]).

test(index, [true(S == 200)]) :-
    statis_get('/', S, B),
    once(sub_string(B, _, _, _, "ok")).

test(file_tidak_ada, [true(S == 404)]) :-
    statis_get('/periksa', S, B),
    \+ sub_string(B, _, _, _, "legalin_statis").

test(api_tetap_json, [true(S == 404)]) :-
    statis_uji(Port, _),
    format(atom(Url), 'http://localhost:~w/api/tidak_ada', [Port]),
    http_open(Url, In, [status_code(S)]),
    call_cleanup(json_read_dict(In, D, [value_string_as(string)]), close(In)),
    D.error.kode == "tidak_ditemukan".

% A path that climbs out of the static directory is refused with the same 404.
test(di_luar_folder, [true(S == 404)]) :-
    statis_uji(Port, _),
    format(atom(Url), 'http://localhost:~w/../../etc/passwd', [Port]),
    http_open(Url, In, [status_code(S)]),
    close(In).

:- end_tests(statis).
