/*  tests/test_kb_integrity.pl -- knowledge base constraints C1 to C13

    Run:  swipl -g run_tests -t halt tests/test_kb_integrity.pl
    Constraints are defined in docs/DATABASE.md ("Constraints").

    All domain facts are entered (2026-11-30), so every test should pass.
    c9_halal_jasa and c14 cover jadwal_halal_jasa/3 and kelompok_jasa/1.
*/

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(csv)).

:- dynamic root_proyek/1.

:- prolog_load_context(directory, Dir),
   file_directory_name(Dir, Root),
   retractall(root_proyek(_)),
   assertz(root_proyek(Root)),
   directory_file_path(Root, 'kb/legalin.pl', KB),
   ensure_loaded(KB).

% ---------------------------------------------------------------- helpers

ref_dipakai(Ref) :- risiko_kbli(_, _, _, Ref).
ref_dipakai(Ref) :- pb_umku(_, _, _, Ref).
ref_dipakai(Ref) :- pb_umku_bersyarat(_, _, _, _, Ref).
ref_dipakai(Ref) :- jadwal_halal(_, _, Ref).
ref_dipakai(Ref) :- jadwal_halal_jasa(_, _, Ref).

kode_dipakai(K) :- risiko_kbli(K, _, _, _).
kode_dipakai(K) :- pb_umku(K, _, _, _).
kode_dipakai(K) :- pb_umku_bersyarat(K, _, _, _, _).

nilai_dipakai(versi, V)            :- kbli(V, _, _, _).
nilai_dipakai(kelompok, G)         :- kbli(_, _, _, G).
nilai_dipakai(pola, P)             :- konversi_kbli(_, _, P).
nilai_dipakai(kriteria, K)         :- ambang_skala(K, _, _).
nilai_dipakai(skala, S)            :- ambang_skala(_, S, _).
nilai_dipakai(skala, S)            :- risiko_kbli(_, S, _, _).
nilai_dipakai(skala, S)            :- pb_umku(_, S, _, _).
nilai_dipakai(skala, S)            :- pb_umku_bersyarat(_, S, _, _, _), nonvar(S).
nilai_dipakai(skala, S)            :- jadwal_halal(S, _, _).
nilai_dipakai(skala, S)            :- jadwal_halal_jasa(S, _, _).
nilai_dipakai(kelompok, G)         :- kelompok_jasa(G).
nilai_dipakai(risiko, R)           :- risiko_kbli(_, _, R, _).
nilai_dipakai(risiko, R)           :- izin_risiko(R, _).
nilai_dipakai(risiko, R)           :- mulai_operasi(R, _).
nilai_dipakai(kategori_dokumen, K) :- dokumen(_, _, K).

% Documents the obligation rules can produce. This approximates
% "every document produced by wajib_karena/3" from the domain facts;
% B extends it if a rule introduces a document from somewhere else.
dokumen_dipakai(D) :- izin_risiko(_, D).
dokumen_dipakai(D) :- pb_umku(_, _, D, _).
dokumen_dipakai(D) :- pb_umku_bersyarat(_, _, D, _, _).
dokumen_dipakai(D) :- persyaratan_dasar(D).
dokumen_dipakai(sertifikat_halal).

% An attribute exists when pertanyaan/3 has an entry with the same name
% (so pilih_kbli('56102') matches pertanyaan(pilih_kbli, _, _)).
atribut_ada(A) :-
    functor(A, Nama, _),
    once(( pertanyaan(P, _, _), functor(P, Nama, _) )).

kode_lima_digit(K) :-
    atom(K),
    atom_length(K, 5),
    atom_chars(K, Cs),
    forall(member(C, Cs), char_type(C, digit(_))).

register_ids(Ids) :-
    root_proyek(Root),
    directory_file_path(Root, 'docs/sources.csv', F),
    csv_read_file(F, [_Header|Rows], [convert(false), strip(true)]),
    findall(Id,
            ( member(Row, Rows),
              arg(1, Row, Id0),
              normalize_space(atom(Id), Id0),
              Id \== '' ),
            Ids).

% ---------------------------------------------------------------- tests

:- begin_tests(kb_integrity).

test(c1_ref_ada_di_sumber, [forall(distinct(Ref, ref_dipakai(Ref)))]) :-
    once(sumber(Ref, _, _)).

test(c2_kode_ada_di_kbli2020, [forall(distinct(K, kode_dipakai(K)))]) :-
    once(kbli(kbli2020, K, _, _)).

test(c3_konversi_kode_ada, [forall(konversi_kbli(K25, KL, _))]) :-
    once(kbli(kbli2025, K25, _, _)),
    once(kbli(kbli2020, KL, _, _)).

test(c4_jumlah_baris_sesuai_pola,
     [forall(distinct(K, konversi_kbli(K, _, _)))]) :-
    findall(P, konversi_kbli(K, _, P), Ps),
    sort(Ps, [Pola]),                       % one pattern per code
    length(Ps, N),
    (   Pola == satu_satu -> N =:= 1
    ;   Pola == pecah     -> N >= 2
    ).

test(c5_risiko_tanpa_duplikat,
     [forall(distinct(K-S, risiko_kbli(K, S, _, _)))]) :-
    aggregate_all(count, risiko_kbli(K, S, _, _), 1).

test(c6_nilai_sah, [forall(distinct(J-V, nilai_dipakai(J, V)))]) :-
    nilai_sah(J, V).

test(c6_kode_lima_digit, [forall(kbli(_, K, _, _))]) :-
    kode_lima_digit(K).

test(c7_ambang_delapan_baris) :-
    aggregate_all(count, ambang_skala(_, _, _), 8).

test(c7_ambang_naik, [forall(member(Kr, [modal, omzet]))]) :-
    once(ambang_skala(Kr, mikro, B1)),
    once(ambang_skala(Kr, kecil, B2)),
    once(ambang_skala(Kr, menengah, B3)),
    once(ambang_skala(Kr, besar, tak_terbatas)),
    integer(B1), integer(B2), integer(B3),
    B1 < B2, B2 < B3.

test(c8_nib_untuk_semua_risiko,
     [forall((allowed(risiko, Rs), member(R, Rs)))]) :-
    once(izin_risiko(R, nib)).

test(c9_halal_satu_per_skala,
     [forall((allowed(skala, Ss), member(S, Ss)))]) :-
    aggregate_all(count, jadwal_halal(S, _, _), 1),
    once(jadwal_halal(S, date(Y, M, D), _)),
    integer(Y), integer(M), integer(D).

test(c9_halal_jasa_satu_per_skala,
     [forall((allowed(skala, Ss), member(S, Ss)))]) :-
    aggregate_all(count, jadwal_halal_jasa(S, _, _), 1),
    once(jadwal_halal_jasa(S, date(Y, M, D), _)),
    integer(Y), integer(M), integer(D).

test(c10_dokumen_terdaftar, [forall(distinct(D, dokumen_dipakai(D)))]) :-
    once(dokumen(D, _, _)).

test(c10_butuh_info, [forall(dokumen(D, _, _))]) :-
    aggregate_all(count, butuh_info(D, _), 1).

test(c11_kondisi_ada,
     [forall(distinct(K, pb_umku_bersyarat(_, _, _, K, _)))]) :-
    atribut_ada(K).

test(c12_sumber_ada_di_register, [forall(sumber(Id, _, _))]) :-
    register_ids(Ids),
    memberchk(Id, Ids).

test(c12_register_ada_di_sumber,
     [forall((register_ids(Ids), member(Id, Ids)))]) :-
    once(sumber(Id, _, _)).

test(c12_register_id_unik) :-
    register_ids(Ids),
    msort(Ids, Urut),
    sort(Ids, Unik),
    Urut == Unik.

test(c13_atribut_butuh_info_ada,
     [forall((butuh_info(_, As), member(A, As)))]) :-
    (   allowed(atribut_bawaan, Bawaan), memberchk(A, Bawaan)
    ->  true
    ;   atribut_ada(A)
    ).

% C14: every service group is used by at least one KBLI code.
test(c14_kelompok_jasa_dipakai, [forall(kelompok_jasa(G))]) :-
    once(kbli(_, _, _, G)).

:- end_tests(kb_integrity).
