/*  server/referensi.pl -- reference data endpoints

    Owner: C (integration engineer). Contract: docs/API.md
    (GET /api/health, /api/kbli, /api/pertanyaan, /api/sumber/{id}).
    Reads the domain facts loaded by kb/legalin.pl (module user) and the
    source register docs/sources.csv for URLs and access dates.
*/

:- module(referensi,
          [ health_json/1,
            kbli_json/2,
            pertanyaan_json/1,
            sumber_json/2,
            sumber_ringkas/2,
            mode_aturan/1
          ]).

:- use_module(library(csv)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(errors).

%!  mode_aturan(-Mode) is det.
%   aktif when the rules (kb/rules/) are loaded, stub otherwise.
mode_aturan(Mode) :-
    (   current_predicate(user:status/4)
    ->  Mode = aktif
    ;   Mode = stub
    ).

% Fact groups counted in docs/DATABASE.md ("Size") and DECISION.md D9.
kelompok_fakta([ kbli/4, konversi_kbli/3, risiko_kbli/4, pb_umku/4,
                 pb_umku_bersyarat/5, ambang_skala/3, izin_risiko/2,
                 persyaratan_dasar/1, jadwal_halal/3, jadwal_halal_jasa/3,
                 kelompok_jasa/1 ]).

jumlah_fakta(Total) :-
    kelompok_fakta(Daftar),
    foldl(tambah_klausa, Daftar, 0, Total).

tambah_klausa(Nama/Arity, N0, N) :-
    functor(Head, Nama, Arity),
    (   predicate_property(user:Head, number_of_clauses(C)) -> true ; C = 0 ),
    N is N0 + C.

%!  health_json(-Dict) is det.
health_json(_{status: ok, versi_kb: Versi, jumlah_fakta: Jumlah, mode_aturan: Mode}) :-
    (   current_predicate(user:meta/2), user:meta(versi_kb, V) -> Versi = V ; Versi = null ),
    jumlah_fakta(Jumlah),
    mode_aturan(Mode).

%!  kbli_json(+Versi, -Daftar) is det.
%   Versi is kbli2020, kbli2025, or semua. Throws validasi_gagal otherwise.
kbli_json(Versi, Daftar) :-
    (   memberchk(Versi, [kbli2020, kbli2025, semua])
    ->  true
    ;   gagal(validasi_gagal,
              "Parameter versi harus kbli2020 atau kbli2025.", versi)
    ),
    findall(Item,
            ( user:kbli(V, Kode, Judul, Kelompok),
              ( Versi == semua -> true ; V == Versi ),
              kbli_item(V, Kode, Judul, Kelompok, Item)
            ),
            Daftar).

kbli_item(kbli2020, Kode, Judul, Kelompok,
          _{versi: kbli2020, kode: Kode, judul: Judul, kelompok: Kelompok,
            pola: null, padanan: []}).
kbli_item(kbli2025, Kode, Judul, Kelompok,
          _{versi: kbli2025, kode: Kode, judul: Judul, kelompok: Kelompok,
            pola: Pola, padanan: Padanan}) :-
    (   user:konversi_kbli(Kode, _, pecah) -> Pola = pecah ; Pola = satu_satu ),
    findall(_{kode: K, judul: J},
            ( user:konversi_kbli(Kode, K, _),
              user:kbli(kbli2020, K, J, _) ),
            Padanan).

%!  pertanyaan_json(-Daftar) is det.
pertanyaan_json(Daftar) :-
    findall(_{atribut: A, teks: T, penjelasan: P},
            user:pertanyaan(A, T, P),
            Daftar).

%!  sumber_ringkas(+Id, -Dict) is semidet.
%   The short form used inside results: id, dokumen, pasal.
sumber_ringkas(Id, _{id: Id, dokumen: Dok, pasal: Pasal}) :-
    user:sumber(Id, Dok, Pasal), !.

%!  sumber_json(+Id, -Dict) is det.
%   Throws tidak_ditemukan for an unknown ID.
sumber_json(Id, Dict) :-
    (   sumber_ringkas(Id, Ringkas)
    ->  (   register(Id, Url, Diakses) -> true ; Url = null, Diakses = null ),
        Dict = Ringkas.put(_{url: Url, diakses: Diakses})
    ;   format(string(Pesan), "Sumber ~w tidak ditemukan.", [Id]),
        gagal(tidak_ditemukan, Pesan, null)
    ).

% URL and access date from docs/sources.csv, read once and cached.
:- dynamic register_cache/3.

register(Id, Url, Diakses) :-
    muat_register,
    register_cache(Id, Url, Diakses).

muat_register :-
    register_cache(_, _, _), !.
muat_register :-
    with_mutex(legalin_register, muat_register_sekali).

muat_register_sekali :-
    register_cache(_, _, _), !.
muat_register_sekali :-
    (   absolute_file_name(legalin('docs/sources.csv'), File,
                           [access(read), file_errors(fail)])
    ->  csv_read_file(File, [_Header|Rows], [convert(false), strip(true)]),
        forall(member(Row, Rows), simpan_baris(Row))
    ;   true
    ),
    (   register_cache(_, _, _) -> true ; assertz(register_cache('', null, null)) ).

simpan_baris(Row) :-
    Row =.. [_, Id, _Dok, _Pasal, Url, Diakses | _],
    kosong_jadi_null(Url, U),
    kosong_jadi_null(Diakses, D),
    atom_string(IdA, Id),
    assertz(register_cache(IdA, U, D)).

kosong_jadi_null('', null) :- !.
kosong_jadi_null(X, S) :- atom_string(X, S).
