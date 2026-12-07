/*  tests/cq_queries.pl -- 8 Competency Question queries for console verification

    Owner: B (reasoning engineer).
    Run: swipl -s tests/cq_queries.pl -g run_all_cq -t halt
*/

:- ensure_loaded('../kb/legalin').

run_all_cq :-
    cq1, cq2, cq3, cq4, cq5, cq6, cq7, cq8,
    writeln('Semua 8 CQ berhasil dijalankan.').

% CQ1: Skala usaha dari modal dan omzet
cq1 :-
    skala_modal(200000000, S1), S1 == mikro,
    skala_omzet(3000000000, S2), S2 == kecil,
    writeln('CQ1 OK').

% CQ2: Tingkat risiko KBLI dan skala
cq2 :-
    load_case(cq2, [kbli_pengguna(cq2, kbli2020, '56102'), modal(cq2, 200000000)]),
    risiko_kegiatan(cq2, '56102', R, Ref),
    R == menengah_rendah, Ref == lamp_IL_14,
    clear_case(cq2),
    writeln('CQ2 OK').

% CQ3: Dokumen PB berbasis risiko dan syarat mulai operasi
cq3 :-
    load_case(cq3, [kbli_pengguna(cq3, kbli2020, '56102'), modal(cq3, 200000000)]),
    status(cq3, nib, wajib, _),
    status(cq3, sertifikat_standar_pernyataan_mandiri, wajib, _),
    mulai_operasi(menengah_rendah, _),
    clear_case(cq3),
    writeln('CQ3 OK').

% CQ4: Penggabungan kewajiban lintas kegiatan (multi-KBLI)
cq4 :-
    load_case(cq4, [
        kbli_pengguna(cq4, kbli2020, '56102'),
        kbli_pengguna(cq4, kbli2020, '56303'),
        modal(cq4, 200000000)
    ]),
    status(cq4, nib, wajib, Alasan),
    length(Alasan, 2),
    clear_case(cq4),
    writeln('CQ4 OK').

% CQ5: Persyaratan dasar (dengan pengecualian) & PB UMKU
cq5 :-
    load_case(cq5, [
        kbli_pengguna(cq5, kbli2020, '56102'),
        modal(cq5, 200000000),
        jawaban(cq5, gedung_bersama_berizin, ya)
    ]),
    status(cq5, kkpr, tidak_wajib, _),
    status(cq5, hsp, wajib, _),
    clear_case(cq5),
    writeln('CQ5 OK').

% CQ6: Kewajiban halal berdasarkan tanggal periksa
cq6 :-
    load_case(cq6, [
        kbli_pengguna(cq6, kbli2020, '56102'),
        omzet(cq6, 600000000),
        jawaban(cq6, produk_wajib_halal, ya),
        tanggal_periksa(date(2026, 11, 30))
    ]),
    status(cq6, sertifikat_halal, tidak_wajib, _),
    clear_case(cq6),
    writeln('CQ6 OK').

% CQ7: Pemetaan KBLI 2025 (satu_satu & pecah)
cq7 :-
    load_case(cq7, [kbli_pengguna(cq7, kbli2025, '56101')]),
    perlu_pilih_kbli(cq7, '56101'),
    clear_case(cq7),
    writeln('CQ7 OK').

% CQ8: Perbedaan tidak_wajib vs belum_dapat_ditentukan
cq8 :-
    load_case(cq8, [kbli_pengguna(cq8, kbli2020, '56102')]),
    status(cq8, nib, belum_dapat_ditentukan, _),
    clear_case(cq8),
    writeln('CQ8 OK').