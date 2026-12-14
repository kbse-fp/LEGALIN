/*  tests/cases.pl -- the 24 test cases (TC-01 to TC-24) and their expected outputs

    Owner: D (QA and report lead). Human-readable list: tests/cases.md.
    Used by: tests/test_cases.pl (plunit) and tests/evaluate.pl (metrics).

    kasus(Id, Judul, Profil, Wajib, Belum, Sitasi)

      Profil  the business profile, as a list of
                kbli(Versi, Kode)       one per activity
                pilih(Kode25, KodeLamp) answer to the split-code question
                modal(Rupiah), omzet(Rupiah)
                jawab(Atribut, ya|tidak)
                tanggal(Y, M, D)        check date
              A missing item means "unknown", as in the API.
      Wajib   documents whose expected status is wajib
      Belum   documents whose expected status is belum_dapat_ditentukan
              Every other document in dokumen/3 is expected tidak_wajib.
              The word `dasar` stands for the four basic requirements.
      Sitasi  Dokumen-Ref pairs: the explanation of Dokumen must cite Ref.

    The expected outputs were worked out by hand from the domain facts in
    kb/domain/ (each traced to its annex row or article in docs/sources.csv)
    and the team decisions D1 to D10 in docs/DECISION.md, not by running the
    rules. Where the team's design is more cautious than the regulation
    (an answer the law already settles, but the design still asks for),
    the expected output follows the design, and tests/cases.md says so.
*/

:- discontiguous kasus/6.

% ---------------------------------------------------------------- halal date (D1)

kasus('TC-01', 'Warung mikro, diperiksa 22 November 2026: halal belum berlaku',
      [kbli(kbli2020, '56102'), modal(200000000), omzet(600000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 11, 22)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, hsp],
      [],
      [nib-lamp_IL_14, nib-pp28_ps131_1, sertifikat_standar_pernyataan_mandiri-pp28_ps131_2,
       kkpr-pp28_ps13, hsp-lamp_IL_14, sertifikat_halal-pp42_ps160_perubahan_2026]).

kasus('TC-02', 'Warung mikro yang sama, diperiksa 18 Oktober 2028: halal wajib',
      [kbli(kbli2020, '56102'), modal(200000000), omzet(600000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2028, 10, 18)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, hsp, sertifikat_halal],
      [],
      [sertifikat_halal-pp42_ps160_perubahan_2026, sertifikat_halal-pp7_ps35_5]).

% ---------------------------------------------------- shared building (D2)

kasus('TC-03', 'Kedai minuman kecil di gedung bersama berizin: persyaratan dasar dikecualikan',
      [kbli(kbli2020, '56304'), modal(2000000000), omzet(3000000000),
       jawab(gedung_bersama_berizin, ya), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, hsp],
      [],
      [kkpr-pp28_ps13, slf-pp28_ps13, hsp-lamp_IL_23, nib-lamp_IL_23]).

kasus('TC-04', 'Makanan keliling mikro, gedung bersama belum dijawab, 17 Oktober 2028 (hari terakhir penahapan)',
      [kbli(kbli2020, '56104'), modal(150000000), omzet(400000000),
       jawab(produk_wajib_halal, ya), tanggal(2028, 10, 17)],
      [nib, sertifikat_standar_pernyataan_mandiri, hsp],
      [dasar],
      [hsp-lamp_IL_16, sertifikat_halal-pp42_ps160_perubahan_2026]).

% ---------------------------------------------------- restaurant (56101)

kasus('TC-05', 'Restoran kecil: risiko menengah tinggi, SLHS dan NKV',
      [kbli(kbli2020, '56101'), modal(2000000000), omzet(5000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(menjual_minuman_beralkohol, tidak),
       jawab(produk_wajib_halal, ya), tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_terverifikasi, dasar, slhs, nkv],
      [],
      [nib-lamp_IL_13, sertifikat_standar_terverifikasi-pp28_ps132,
       slhs-lamp_IL_13, nkv-lamp_IL_13]).

kasus('TC-06', 'Restoran menengah di mal, menjual minuman beralkohol: SKPL wajib, halal jasa 2028',
      [kbli(kbli2020, '56101'), modal(7000000000), omzet(20000000000),
       jawab(gedung_bersama_berizin, ya), jawab(menjual_minuman_beralkohol, ya),
       jawab(produk_wajib_halal, ya), tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_terverifikasi, slhs, nkv, skpl],
      [],
      [skpl-lamp_IL_13, kkpr-pp28_ps13, sertifikat_halal-pp42_ps160_1a_2026]).

kasus('TC-07', 'Restoran mikro, minuman beralkohol belum dijawab: SKPL tidak tercantum untuk mikro',
      [kbli(kbli2020, '56101'), modal(500000000), omzet(1000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, slhs, nkv],
      [],
      [nib-lamp_IL_13, sertifikat_standar_pernyataan_mandiri-pp28_ps131_2]).

% ------------------------------------------- capital boundary (PP 7/2021)

kasus('TC-08', 'Kedai makanan, modal tepat Rp1.000.000.000: masih mikro, HSP',
      [kbli(kbli2020, '56103'), modal(1000000000), omzet(1200000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, hsp],
      [],
      [hsp-lamp_IL_15, nib-pp7_ps35_3]).

% ---------------------------------------------------------- other services

kasus('TC-09', 'Kafe besar menjual minuman beralkohol: SKPL untuk semua skala',
      [kbli(kbli2020, '56303'), modal(12000000000), omzet(60000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(menjual_minuman_beralkohol, ya),
       jawab(produk_wajib_halal, ya), tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, slhs, skpl],
      [],
      [skpl-lamp_IL_22, slhs-lamp_IL_22, sertifikat_halal-pp42_ps160_1a_2026]).

kasus('TC-10', 'Rumah makan lainnya kecil, produk tidak wajib halal, diperiksa 2029',
      [kbli(kbli2020, '56109'), modal(2000000000), omzet(3000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, tidak),
       tanggal(2029, 1, 1)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, hsp],
      [],
      [hsp-lamp_IL_17, nib-lamp_IL_17]).

kasus('TC-11', 'Kedai makanan, modal Rp1.000.000.001: kecil, SLHS menggantikan HSP',
      [kbli(kbli2020, '56103'), modal(1000000001), omzet(3000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, slhs],
      [],
      [slhs-lamp_IL_15]).

kasus('TC-12', 'Minuman keliling menengah: kombinasi tidak tercantum di Lampiran I',
      [kbli(kbli2020, '56306'), modal(6000000000), omzet(20000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [dasar],
      [nib, sertifikat_standar_pernyataan_mandiri, sertifikat_standar_terverifikasi, izin,
       slhs, hsp, spp_irt, skpl, nkv, pb_umku_pangan_olahan],
      [kkpr-pp28_ps13]).

% ---------------------------------------------------- processed-food industry

kasus('TC-13', 'Industri roti mikro: tidak tercantum di Lampiran I.F (D6)',
      [kbli(kbli2020, '10710'), modal(300000000), omzet(800000000),
       jawab(diproduksi_industri_rumah_tangga, ya), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [dasar],
      [nib, sertifikat_standar_pernyataan_mandiri, sertifikat_standar_terverifikasi, izin,
       slhs, hsp, spp_irt, skpl, nkv, pb_umku_pangan_olahan],
      [kkpr-pp28_ps13, sertifikat_halal-pp42_ps160_perubahan_2026]).

kasus('TC-14', 'Industri roti kecil, produksi rumah tangga: risiko rendah, SPP-IRT',
      [kbli(kbli2020, '10710'), modal(2000000000), omzet(3000000000),
       jawab(diproduksi_industri_rumah_tangga, ya), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, dasar, spp_irt, pb_umku_pangan_olahan],
      [],
      [nib-lamp_IF_57, nib-pp28_ps130, spp_irt-lamp_IF_57, pb_umku_pangan_olahan-lamp_IF_57]).

kasus('TC-15', 'Industri roti menengah: halal wajib sejak 18 Oktober 2024',
      [kbli(kbli2020, '10710'), modal(7000000000), omzet(20000000000),
       jawab(diproduksi_industri_rumah_tangga, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, dasar, pb_umku_pangan_olahan, sertifikat_halal],
      [],
      [sertifikat_halal-pp42_ps160, nib-pp28_ps130]).

kasus('TC-16', 'Industri roti besar, produksi rumah tangga belum dijawab: risiko tinggi, izin',
      [kbli(kbli2020, '10710'), modal(15000000000), omzet(60000000000),
       jawab(produk_wajib_halal, ya), tanggal(2026, 12, 14)],
      [nib, izin, dasar, pb_umku_pangan_olahan, sertifikat_halal],
      [],
      [izin-pp28_ps133, izin-lamp_IF_57, sertifikat_halal-pp42_ps160]).

kasus('TC-17', 'Industri makanan olahan kecil, diperiksa 18 Oktober 2028: halal wajib',
      [kbli(kbli2020, '10750'), modal(3000000000), omzet(4000000000),
       jawab(produk_wajib_halal, ya), tanggal(2028, 10, 18)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, pb_umku_pangan_olahan, sertifikat_halal],
      [],
      [nib-lamp_IF_68, sertifikat_halal-pp42_ps160_perubahan_2026]).

kasus('TC-18', 'Industri kue basah besar, pertanyaan halal belum dijawab',
      [kbli(kbli2020, '10792'), modal(20000000000), omzet(55000000000),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, pb_umku_pangan_olahan],
      [sertifikat_halal],
      [pb_umku_pangan_olahan-lamp_IF_78, nib-lamp_IF_78]).

% ------------------------------------------------- several activities (CQ4)

kasus('TC-19', 'Warung dan kafe mikro, menjual minuman beralkohol: kewajiban digabung',
      [kbli(kbli2020, '56102'), kbli(kbli2020, '56303'), modal(800000000), omzet(1500000000),
       jawab(gedung_bersama_berizin, tidak), jawab(menjual_minuman_beralkohol, ya),
       jawab(produk_wajib_halal, ya), tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, hsp, skpl],
      [],
      [nib-lamp_IL_14, nib-lamp_IL_22, hsp-lamp_IL_14, hsp-lamp_IL_22, skpl-lamp_IL_22]).

kasus('TC-20', 'Kafe dan industri roti kecil di gedung bersama: industri tetap wajib persyaratan dasar',
      [kbli(kbli2020, '56303'), kbli(kbli2020, '10710'), modal(3000000000), omzet(10000000000),
       jawab(gedung_bersama_berizin, ya), jawab(menjual_minuman_beralkohol, tidak),
       jawab(diproduksi_industri_rumah_tangga, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, slhs, pb_umku_pangan_olahan],
      [],
      [nib-lamp_IL_22, nib-lamp_IF_57, kkpr-pp28_ps13, slhs-lamp_IL_22]).

% ------------------------------------------------------- KBLI 2025 (D4, CQ7)

kasus('TC-21', 'KBLI 2025 56102 (kode terbagi) tanpa pilihan: semua belum dapat ditentukan',
      [kbli(kbli2025, '56102'), modal(200000000), omzet(600000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [],
      [nib, sertifikat_standar_pernyataan_mandiri, sertifikat_standar_terverifikasi, izin,
       dasar, slhs, hsp, spp_irt, skpl, nkv, pb_umku_pangan_olahan, sertifikat_halal],
      []).

kasus('TC-22', 'KBLI 2025 56102 dengan pilihan 56103, skala kecil: SLHS',
      [kbli(kbli2025, '56102'), pilih('56102', '56103'), modal(2000000000), omzet(3000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_pernyataan_mandiri, dasar, slhs],
      [],
      [slhs-lamp_IL_15, nib-lamp_IL_15]).

kasus('TC-23', 'KBLI 2025 56290 (satu ke satu), jasa boga menengah',
      [kbli(kbli2025, '56290'), modal(7000000000), omzet(20000000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [nib, sertifikat_standar_terverifikasi, dasar, slhs],
      [],
      [nib-lamp_IL_19, slhs-lamp_IL_19, sertifikat_halal-pp42_ps160_1a_2026]).

% ----------------------------------------------------- missing capital (CQ8)

kasus('TC-24', 'Jasa boga event, modal belum diisi: dokumen berbasis skala belum dapat ditentukan',
      [kbli(kbli2020, '56210'), omzet(600000000),
       jawab(gedung_bersama_berizin, tidak), jawab(produk_wajib_halal, ya),
       tanggal(2026, 12, 14)],
      [dasar],
      [nib, sertifikat_standar_pernyataan_mandiri, sertifikat_standar_terverifikasi, izin,
       slhs, hsp, spp_irt, skpl, nkv, pb_umku_pangan_olahan],
      [kkpr-pp28_ps13, sertifikat_halal-pp42_ps160_perubahan_2026]).

% ================================================================ helpers

%!  harapan(+Id, -Pasangan:list) is det.
%   The expected status of every document for case Id, as Dokumen-Status
%   pairs in dokumen/3 order.
harapan(Id, Pasangan) :-
    kasus(Id, _, _, Wajib0, Belum0, _),
    perluas(Wajib0, Wajib),
    perluas(Belum0, Belum),
    findall(D-S,
            ( dokumen(D, _, _),
              (   memberchk(D, Wajib) -> S = wajib
              ;   memberchk(D, Belum) -> S = belum_dapat_ditentukan
              ;   S = tidak_wajib
              ) ),
            Pasangan).

perluas(Daftar, Hasil) :-
    foldl(perluas_satu, Daftar, [], Rev),
    reverse(Rev, Hasil).
perluas_satu(dasar, Acc0, Acc) :- !,
    reverse([kkpr, persetujuan_lingkungan, pbg, slf], R),
    append(R, Acc0, Acc).
perluas_satu(D, Acc, [D|Acc]).

%!  fakta_profil(+U, +Profil, -Facts) is det.
%   The working-memory facts (kb/case.pl) for a profile.
fakta_profil(U, Profil, Facts) :-
    maplist(fakta_item(U), Profil, Facts).

fakta_item(U, kbli(V, K),        kbli_pengguna(U, V, K)).
fakta_item(U, pilih(K25, KL),    jawaban(U, pilih_kbli(K25), KL)).
fakta_item(U, modal(N),          modal(U, N)).
fakta_item(U, omzet(N),          omzet(U, N)).
fakta_item(U, jawab(A, V),       jawaban(U, A, V)).
fakta_item(_, tanggal(Y, M, D),  tanggal_periksa(date(Y, M, D))).

%!  json_profil(+Profil, -Teks) is det.
%   The same profile as a POST /api/evaluasi request body (docs/API.md).
json_profil(Profil, Teks) :-
    findall(_{versi: V, kode: K}, member(kbli(V, K), Profil), Kegiatan),
    findall(K25-KL, member(pilih(K25, KL), Profil), PPairs),
    dict_pairs(Pilihan, _, PPairs),
    findall(A-V, member(jawab(A, V), Profil), JPairs),
    dict_pairs(Jawaban, _, JPairs),
    (   memberchk(modal(M), Profil) -> true ; M = null ),
    (   memberchk(omzet(O), Profil) -> true ; O = null ),
    memberchk(tanggal(Y, Mo, D), Profil),
    format(string(T), "~d-~|~`0t~d~2+-~|~`0t~d~2+", [Y, Mo, D]),
    atom_json_dict(Teks,
                   _{kegiatan: Kegiatan, pilihan_kbli: Pilihan, modal: M, omzet: O,
                     jawaban: Jawaban, tanggal_periksa: T},
                   [width(0)]).

%!  status_aturan(+U, +Profil, -Pasangan) is det.
%   The status of every document from status/4, with the profile loaded.
status_aturan(U, Profil, Pasangan) :-
    fakta_profil(U, Profil, Facts),
    setup_call_cleanup(
        load_case(U, Facts),
        findall(D-S, ( dokumen(D, _, _), status(U, D, S, _) ), Pasangan),
        clear_case(U)).

%!  langkah_ref(+Langkah, -Ref) is nondet.
%   Every source cited in an explanation from penjelasan/3.
langkah_ref(Langkah, Ref) :-
    member(X, Langkah),
    (   X = rantai(_, _, Steps) -> member(step(_, Ref, _, _), Steps)
    ;   X = step(_, Ref, _, _)
    ).
