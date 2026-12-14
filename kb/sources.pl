/*  kb/sources.pl -- sumber(Id, Dokumen, Pasal)

    Every ID here must also be a row in docs/sources.csv, and the reverse
    (constraint C12). Add the CSV row first, then the fact.

    Articles were checked against the regulation text on 2026-11-30.
    Lampiran rows were checked against the annex PDFs on 2026-11-30.
*/

:- dynamic sumber/3.

% PP 7/2021
sumber(pp7_ps35_3,                'PP 7/2021',                     'Pasal 35 ayat (3)').
sumber(pp7_ps35_4,                'PP 7/2021',                     'Pasal 35 ayat (4)').
sumber(pp7_ps35_5,                'PP 7/2021',                     'Pasal 35 ayat (5)').

% PP 28/2025 articles
sumber(pp28_ps13,                 'PP 28/2025',                    'Pasal 12 dan 13').
sumber(pp28_ps130,                'PP 28/2025',                    'Pasal 130').
sumber(pp28_ps131_1,              'PP 28/2025',                    'Pasal 131 ayat (1)').
sumber(pp28_ps131_2,              'PP 28/2025',                    'Pasal 131 ayat (2)').
sumber(pp28_ps132,                'PP 28/2025',                    'Pasal 132').
sumber(pp28_ps133,                'PP 28/2025',                    'Pasal 133').

% PP 28/2025 Lampiran I.L (pariwisata)
sumber(lamp_IL_13,                'PP 28/2025',                    'Lampiran I.L No. 13').
sumber(lamp_IL_14,                'PP 28/2025',                    'Lampiran I.L No. 14').
sumber(lamp_IL_15,                'PP 28/2025',                    'Lampiran I.L No. 15').
sumber(lamp_IL_16,                'PP 28/2025',                    'Lampiran I.L No. 16').
sumber(lamp_IL_17,                'PP 28/2025',                    'Lampiran I.L No. 17').
sumber(lamp_IL_18,                'PP 28/2025',                    'Lampiran I.L No. 18').
sumber(lamp_IL_19,                'PP 28/2025',                    'Lampiran I.L No. 19').
sumber(lamp_IL_22,                'PP 28/2025',                    'Lampiran I.L No. 22').
sumber(lamp_IL_23,                'PP 28/2025',                    'Lampiran I.L No. 23').
sumber(lamp_IL_24,                'PP 28/2025',                    'Lampiran I.L No. 24').

% PP 28/2025 Lampiran I.F (perindustrian)
sumber(lamp_IF_57,                'PP 28/2025',                    'Lampiran I.F No. 57').
sumber(lamp_IF_68,                'PP 28/2025',                    'Lampiran I.F No. 68').
sumber(lamp_IF_78,                'PP 28/2025',                    'Lampiran I.F No. 78').

% PP 42/2024 and its amendment PP 40/2026 (confirmed on JDIH BPJPH)
sumber(pp42_ps160,                'PP 42/2024',                    'Pasal 160 ayat (1)').
sumber(pp42_ps160_perubahan_2026, 'PP 42/2024 sebagaimana diubah dengan PP 40/2026', 'Pasal 160 ayat (2)').
sumber(pp42_ps160_1a_2026,        'PP 42/2024 sebagaimana diubah dengan PP 40/2026', 'Pasal 160 ayat (1a)').

% BPS conversion table, source of konversi_kbli and the kbli2025 titles
sumber(bps_konversi_2026,         'Tabel Konversi KBLI 2020-2025 (BPS 2026)', 'hlm. 196-197, 326-327, 392-393').

% SPP-IRT guideline. Team decision 2026-11-30: cite BPOM 4/2024, which
% revoked BPOM 22/2018 (the regulation named in the proposal draft).
% Article checked against the regulation text 2026-12-07: Pasal 3 sets the
% SPP-IRT duty and its exemptions (including pangan siap saji), Pasal 4
% ayat (1) names the issuer (Bupati/Wali Kota).
sumber(bpom4_2024,                'Peraturan BPOM 4/2024',         'Pasal 3 ayat (1) sampai (3), Pasal 4 ayat (1)').
