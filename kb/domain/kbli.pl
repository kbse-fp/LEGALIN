/*  kb/domain/kbli.pl -- kbli(Versi, Kode, Judul, Kelompok)

    Source: PP 28/2025 Lampiran I (kbli2020 codes) and Peraturan BPS 7/2025
    (kbli2025 codes). Proposal Table 3 lists the 13 codes in scope.
    Codes are quoted atoms. Titles are copied exactly from the source.
    Kelompok: penyediaan_makanan | penyediaan_minuman | jasa_boga |
              industri_pangan_olahan

    Template (remove the % and fill in from the regulation text):
    % kbli(kbli2020, '5xxxx', 'Judul resmi', penyediaan_makanan).
*/

:- dynamic kbli/4.

% KBLI 2020 codes as used in Lampiran I. Titles checked against the
% Lampiran I.L / I.F PDFs on 2026-11-30 (text layer of the scanned PDF,
% so capitalisation may still need a glance).
kbli(kbli2020, '56101', 'Restoran', penyediaan_makanan).
kbli(kbli2020, '56102', 'Warung/Rumah Makan', penyediaan_makanan).
kbli(kbli2020, '56103', 'Kedai Makanan', penyediaan_makanan).
kbli(kbli2020, '56104', 'Penyediaan Makanan Keliling/Tempat Tidak Tetap', penyediaan_makanan).
kbli(kbli2020, '56109', 'Restoran dan Penyediaan Makanan Keliling lainnya', penyediaan_makanan).
kbli(kbli2020, '56210', 'Jasa Boga untuk suatu event tertentu', jasa_boga).
kbli(kbli2020, '56290', 'Penyediaan Jasa Boga Periode Tertentu', jasa_boga).
kbli(kbli2020, '56303', 'Rumah Minum/Kafe', penyediaan_minuman).
kbli(kbli2020, '56304', 'Kedai Minuman', penyediaan_minuman).
kbli(kbli2020, '56306', 'Penyediaan minuman Keliling/Tempat Tidak Tetap', penyediaan_minuman).
kbli(kbli2020, '10710', 'Industri Produk Roti dan Kue', industri_pangan_olahan).
kbli(kbli2020, '10750', 'Industri Makanan dan Masakan Olahan', industri_pangan_olahan).
kbli(kbli2020, '10792', 'Industri Kue Basah', industri_pangan_olahan).

% KBLI 2025 codes, titles from the BPS conversion table (2026), checked
% 2026-11-30. Only the codes that map to the Lampiran codes above.
kbli(kbli2025, '56101', 'Aktivitas Penyediaan Makanan di Bangunan Tetap', penyediaan_makanan).
kbli(kbli2025, '56102', 'Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap', penyediaan_makanan).
kbli(kbli2025, '56210', 'Aktivitas Jasa Boga untuk Acara Tertentu (Event Catering)', jasa_boga).
kbli(kbli2025, '56290', 'Aktivitas Penyediaan Jasa Boga Lainnya', jasa_boga).
kbli(kbli2025, '56303', 'Aktivitas Rumah Minum/Kafe', penyediaan_minuman).
kbli(kbli2025, '56304', 'Aktivitas Kedai Minuman', penyediaan_minuman).
kbli(kbli2025, '56306', 'Aktivitas Penyediaan Minuman Keliling/Tempat Tidak Tetap', penyediaan_minuman).
kbli(kbli2025, '10710', 'Industri Produk Bakeri', industri_pangan_olahan).
kbli(kbli2025, '10750', 'Industri Makanan dan Masakan Olahan', industri_pangan_olahan).
kbli(kbli2025, '10792', 'Industri Kue Basah', industri_pangan_olahan).

% kelompok_jasa(Kelompok): KBLI groups that are services (jasa), not goods.
% Used by two rules (team decision, 2026-11-30):
%  - PP 28/2025 Pasal 13: the shared-building exemption applies to
%    "Pelaku Usaha perdagangan/jasa"; KBLI 56 food and drink service is
%    jasa, KBLI 10 industry is not.
%  - PP 42/2024 Pasal 160 ayat (1a) as amended by PP 40/2026: halal for
%    "produk jasa" for food and drink starts 18 Oct 2028 (jadwal_halal_jasa).
:- dynamic kelompok_jasa/1.
kelompok_jasa(penyediaan_makanan).
kelompok_jasa(penyediaan_minuman).
kelompok_jasa(jasa_boga).
