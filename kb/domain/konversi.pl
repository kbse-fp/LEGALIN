/*  kb/domain/konversi.pl -- konversi_kbli(Kode2025, KodeLampiran, Pola)

    Source: Peraturan BPS 7/2025 conversion table (check against the
    April 2026 BPS publication). Pola: satu_satu (exactly one row) or
    pecah (two or more rows; the user answers pilih_kbli).

    Template:
    % konversi_kbli('5xxxx', '5yyyy', satu_satu).
*/

:- dynamic konversi_kbli/3.

% From the BPS "Tabel Konversi KBLI 2020-2025" (2026), KBLI 2025 -> 2020
% direction, printed pages 326-327 and 392-393 (sumber bps_konversi_2026),
% checked 2026-11-30. Only target codes in scope (the 13 Lampiran codes)
% are listed. Every 56xxx code also maps to the new 56400 (Aktivitas
% Jasa Intermediasi Penyediaan Makanan dan Minuman), which is out of scope.
%
% Differs from proposal Table 4: 56101 also maps to 56109, and 56102
% maps to 56103, 56104 and 56109 (pecah), not only to 56104.

konversi_kbli('56101', '56101', pecah).
konversi_kbli('56101', '56102', pecah).
konversi_kbli('56101', '56109', pecah).
konversi_kbli('56102', '56103', pecah).
konversi_kbli('56102', '56104', pecah).
konversi_kbli('56102', '56109', pecah).
konversi_kbli('56210', '56210', satu_satu).
konversi_kbli('56290', '56290', satu_satu).
konversi_kbli('56303', '56303', satu_satu).
konversi_kbli('56304', '56304', satu_satu).
konversi_kbli('56306', '56306', satu_satu).
konversi_kbli('10710', '10710', satu_satu).
konversi_kbli('10750', '10750', satu_satu).
konversi_kbli('10792', '10792', satu_satu).
