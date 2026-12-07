/*  server/json_io.pl -- request validation and conversion to case facts

    Owner: C (integration engineer). Contract: docs/API.md, POST /api/evaluasi
    ("Request"). The frontend validates too, but the API must not trust the
    client (docs/ARCHITECTURE.md, "Cross-cutting concerns").

    profil_dari_json(+Dict, +U, +Prefix, -Facts, -Tanggal) turns one profile
    into the working-memory facts of kb/case.pl:

        kbli_pengguna(U, Versi, Kode)       one per activity
        modal(U, N), omzet(U, N)            only when the value is known
        jawaban(U, Atribut, ya|tidak)       only when the answer is known
        jawaban(U, pilih_kbli(K25), KLamp)  one per split-code choice
        tanggal_periksa(date(Y,M,D))        always; today when omitted

    null is never turned into a fact: absence means "unknown" (DATABASE.md).
    Every problem throws api_error/4 (errors.pl) with a message for the user.
*/

:- module(json_io, [ profil_dari_json/5, tanggal_iso/2 ]).

:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(dicts)).
:- use_module(errors).

kunci_profil([kegiatan, pilihan_kbli, modal, omzet, jawaban, tanggal_periksa]).

maks_kegiatan(5).

%!  profil_dari_json(+Dict, +U, +Prefix, -Facts, -Tanggal) is det.
%   Prefix is "" for /api/evaluasi and "sebelum." or "sesudah." for
%   /api/bandingkan, so error fields name the right side.
profil_dari_json(Dict, U, Prefix, Facts, Tanggal) :-
    (   is_dict(Dict)
    ->  true
    ;   field(Prefix, null, F0),
        gagal(validasi_gagal, "Profil usaha harus berupa objek JSON.", F0)
    ),
    cek_kunci(Dict, Prefix),
    kegiatan_facts(Dict, U, Prefix, Kegiatan, KFacts),
    pilihan_facts(Dict, U, Prefix, Kegiatan, PFacts),
    uang_fact(Dict, modal, U, Prefix, MFacts),
    uang_fact(Dict, omzet, U, Prefix, OFacts),
    jawaban_facts(Dict, U, Prefix, JFacts),
    tanggal(Dict, Prefix, Tanggal),
    append([KFacts, PFacts, MFacts, OFacts, JFacts, [tanggal_periksa(Tanggal)]], Facts).

% ------------------------------------------------------------------ keys

cek_kunci(Dict, Prefix) :-
    kunci_profil(Boleh),
    dict_keys(Dict, Kunci),
    (   member(K, Kunci), \+ memberchk(K, Boleh)
    ->  field(Prefix, K, F),
        format(string(P), "Kolom ~w tidak dikenal.", [K]),
        gagal(validasi_gagal, P, F)
    ;   true
    ).

field(Prefix, null, F) :- !,
    (   Prefix == "" -> F = null ; sub_string(Prefix, 0, _, 1, F) ).
field(Prefix, Nama, F) :-
    format(string(F), "~w~w", [Prefix, Nama]).

% -------------------------------------------------------------- kegiatan

kegiatan_facts(Dict, U, Prefix, Kegiatan, Facts) :-
    field(Prefix, kegiatan, F),
    (   get_dict(kegiatan, Dict, Daftar), is_list(Daftar), Daftar \== []
    ->  true
    ;   gagal(validasi_gagal, "Pilih minimal satu kegiatan usaha (KBLI).", F)
    ),
    maks_kegiatan(Maks),
    length(Daftar, N),
    (   N =< Maks
    ->  true
    ;   format(string(P), "Pilih paling banyak ~w kegiatan usaha.", [Maks]),
        gagal(validasi_gagal, P, F)
    ),
    numlist_dari_nol(N, Indeks),
    maplist(satu_kegiatan(Prefix), Indeks, Daftar, Kegiatan),
    cek_duplikat(Kegiatan, F),
    findall(kbli_pengguna(U, V, K), member(V-K, Kegiatan), Facts).

numlist_dari_nol(0, []) :- !.
numlist_dari_nol(N, L) :- Hi is N - 1, numlist(0, Hi, L).

satu_kegiatan(Prefix, I, Item, Versi-Kode) :-
    format(string(Dasar), "~wkegiatan[~w]", [Prefix, I]),
    (   is_dict(Item)
    ->  true
    ;   gagal(validasi_gagal, "Setiap kegiatan harus berisi versi dan kode.", Dasar)
    ),
    dict_keys(Item, Kunci),
    (   member(K, Kunci), \+ memberchk(K, [versi, kode])
    ->  format(string(FK), "~w.~w", [Dasar, K]),
        format(string(PK), "Kolom ~w tidak dikenal.", [K]),
        gagal(validasi_gagal, PK, FK)
    ;   true
    ),
    format(string(FV), "~w.versi", [Dasar]),
    format(string(FKode), "~w.kode", [Dasar]),
    (   get_dict(versi, Item, VS), string(VS), atom_string(Versi, VS),
        memberchk(Versi, [kbli2020, kbli2025])
    ->  true
    ;   gagal(validasi_gagal, "Versi KBLI harus kbli2020 atau kbli2025.", FV)
    ),
    (   get_dict(kode, Item, KS), string(KS), string_length(KS, 5),
        string_codes(KS, Cs), maplist(digit, Cs)
    ->  atom_string(Kode, KS)
    ;   gagal(validasi_gagal, "Kode KBLI harus lima angka, misalnya \"56102\".", FKode)
    ),
    (   user:kbli(Versi, Kode, _, _)
    ->  true
    ;   label_versi(Versi, LV),
        format(string(P), "Kode ~w tidak ada dalam daftar ~w yang didukung LEGALIN.", [Kode, LV]),
        gagal(kbli_tidak_dikenal, P, FKode)
    ).

digit(C) :- code_type(C, digit).

label_versi(kbli2020, 'KBLI 2020').
label_versi(kbli2025, 'KBLI 2025').

cek_duplikat(Kegiatan, F) :-
    (   append(_, [V-K|Sisa], Kegiatan), memberchk(V-K, Sisa)
    ->  format(string(P), "Kegiatan ~w dipilih lebih dari sekali.", [K]),
        gagal(validasi_gagal, P, F)
    ;   true
    ).

% ---------------------------------------------------------- pilihan_kbli

pilihan_facts(Dict, U, Prefix, Kegiatan, Facts) :-
    field(Prefix, pilihan_kbli, F),
    (   get_dict(pilihan_kbli, Dict, Pilihan), Pilihan \== null
    ->  (   is_dict(Pilihan)
        ->  true
        ;   gagal(validasi_gagal, "pilihan_kbli harus berupa objek.", F)
        ),
        dict_pairs(Pilihan, _, Pairs),
        maplist(satu_pilihan(U, F, Kegiatan), Pairs, Facts)
    ;   Facts = []
    ).

satu_pilihan(U, F, Kegiatan, Kode25-Nilai, jawaban(U, pilih_kbli(Kode25), KodeLamp)) :-
    format(string(FK), "~w.~w", [F, Kode25]),
    (   memberchk(kbli2025-Kode25, Kegiatan),
        user:konversi_kbli(Kode25, _, pecah)
    ->  true
    ;   format(string(P), "~w bukan kode KBLI 2025 terbagi yang ada di profil ini.", [Kode25]),
        gagal(validasi_gagal, P, FK)
    ),
    (   string(Nilai), atom_string(KodeLamp, Nilai),
        user:konversi_kbli(Kode25, KodeLamp, pecah)
    ->  true
    ;   format(string(P2), "Pilihan untuk KBLI 2025 ~w harus salah satu padanannya.", [Kode25]),
        gagal(pilihan_kbli_tidak_valid, P2, FK)
    ).

% ---------------------------------------------------------- modal, omzet

label_uang(modal, "Modal usaha").
label_uang(omzet, "Hasil penjualan tahunan").

uang_fact(Dict, Kunci, U, Prefix, Facts) :-
    field(Prefix, Kunci, F),
    label_uang(Kunci, Label),
    (   get_dict(Kunci, Dict, Nilai), Nilai \== null
    ->  (   integer(Nilai)
        ->  true
        ;   format(string(P), "~w harus berupa bilangan bulat rupiah.", [Label]),
            gagal(validasi_gagal, P, F)
        ),
        (   Nilai >= 0
        ->  true
        ;   format(string(P2), "~w tidak boleh bernilai negatif.", [Label]),
            gagal(validasi_gagal, P2, F)
        ),
        Fact =.. [Kunci, U, Nilai],
        Facts = [Fact]
    ;   Facts = []
    ).

% --------------------------------------------------------------- jawaban

jawaban_facts(Dict, U, Prefix, Facts) :-
    field(Prefix, jawaban, F),
    (   get_dict(jawaban, Dict, Jawaban), Jawaban \== null
    ->  (   is_dict(Jawaban)
        ->  true
        ;   gagal(validasi_gagal, "jawaban harus berupa objek.", F)
        ),
        dict_pairs(Jawaban, _, Pairs),
        foldl(satu_jawaban(U, F), Pairs, [], Rev),
        reverse(Rev, Facts)
    ;   Facts = []
    ).

satu_jawaban(U, F, Atribut-Nilai, Acc0, Acc) :-
    format(string(FA), "~w.~w", [F, Atribut]),
    (   Atribut \== pilih_kbli, user:pertanyaan(Atribut, _, _)
    ->  true
    ;   format(string(P), "Pertanyaan ~w tidak dikenal.", [Atribut]),
        gagal(validasi_gagal, P, FA)
    ),
    (   Nilai == null
    ->  Acc = Acc0
    ;   string(Nilai), memberchk(Nilai, ["ya", "tidak"])
    ->  atom_string(A, Nilai),
        Acc = [jawaban(U, Atribut, A)|Acc0]
    ;   gagal(validasi_gagal, "Jawaban harus \"ya\", \"tidak\", atau null.", FA)
    ).

% --------------------------------------------------------------- tanggal

tanggal(Dict, Prefix, Tanggal) :-
    field(Prefix, tanggal_periksa, F),
    (   get_dict(tanggal_periksa, Dict, S), S \== null
    ->  (   string(S), tanggal_iso(Tanggal, S)
        ->  true
        ;   gagal(validasi_gagal,
                  "Tanggal pemeriksaan harus berformat YYYY-MM-DD, misalnya 2026-11-30.", F)
        )
    ;   get_time(Now),
        stamp_date_time(Now, date(Y, M, D, _, _, _, _, _, _), local),
        Tanggal = date(Y, M, D)
    ).

%!  tanggal_iso(?Date, ?String) is semidet.
%   Converts between date(Y,M,D) and "YYYY-MM-DD"; fails on an invalid date
%   such as 2026-02-30.
tanggal_iso(date(Y, M, D), S) :-
    string(S), !,
    split_string(S, "-", "", [SY, SM, SD]),
    string_length(SY, 4), string_length(SM, 2), string_length(SD, 2),
    number_string(Y, SY), number_string(M, SM), number_string(D, SD),
    integer(Y), integer(M), integer(D),
    M >= 1, M =< 12, D >= 1,
    date_time_stamp(date(Y, M, D, 12, 0, 0, 0, -, -), Stamp),
    stamp_date_time(Stamp, date(Y, M, D, _, _, _, _, _, _), 'UTC').
tanggal_iso(date(Y, M, D), S) :-
    format(string(S), "~d-~|~`0t~d~2+-~|~`0t~d~2+", [Y, M, D]).
