/*  kb/domain/risiko.pl -- risiko_kbli(Kode, Skala, Risiko, Ref)

    Source: PP 28/2025 Lampiran I.L and I.F. One row per (Kode, Skala)
    that the annex lists. Do NOT add a row for an unlisted combination:
    a missing row means "not listed" and gives Belum Dapat Ditentukan.
    Risiko: rendah | menengah_rendah | menengah_tinggi | tinggi
    Ref: a sumber/3 ID such as lamp_IL_14.

    Template:
    % risiko_kbli('5xxxx', mikro, menengah_rendah, lamp_IL_14).
*/

:- dynamic risiko_kbli/4.

% 37 rows from proposal Table 3, all checked against the Lampiran I.L
% and I.F PDFs on 2026-11-30: no differences. I.F lists no mikro rows.
%
% Cross-check with OSS (oss.go.id/id/kbli, KBLI 2025 view) on 2026-11-30:
%   56101 Restoran: mikro MR, kecil/menengah/besar MT          -> same
%   56102 (2020) Rumah/Warung Makan: mikro, kecil MR           -> same
%   56303: mikro MR, besar MR                                  -> same
%   10710: kecil R, besar T                                    -> same
%   10750: kecil MR, besar T                                   -> same
% Mismatch: OSS also lists mikro for 10710 (rendah) and 10750
% (menengah_rendah); the PP 28/2025 annex has no mikro row. Kept as
% "not listed" (annex is the legal source); report both in the paper.

% Lampiran I.L (pariwisata)
risiko_kbli('56101', mikro,    menengah_rendah, lamp_IL_13).
risiko_kbli('56101', kecil,    menengah_tinggi, lamp_IL_13).
risiko_kbli('56101', menengah, menengah_tinggi, lamp_IL_13).
risiko_kbli('56101', besar,    menengah_tinggi, lamp_IL_13).
risiko_kbli('56102', mikro,    menengah_rendah, lamp_IL_14).
risiko_kbli('56102', kecil,    menengah_rendah, lamp_IL_14).
risiko_kbli('56103', mikro,    menengah_rendah, lamp_IL_15).
risiko_kbli('56103', kecil,    menengah_rendah, lamp_IL_15).
risiko_kbli('56104', mikro,    menengah_rendah, lamp_IL_16).
risiko_kbli('56104', kecil,    menengah_rendah, lamp_IL_16).
risiko_kbli('56109', mikro,    menengah_rendah, lamp_IL_17).
risiko_kbli('56109', kecil,    menengah_rendah, lamp_IL_17).
risiko_kbli('56210', mikro,    menengah_rendah, lamp_IL_18).
risiko_kbli('56210', kecil,    menengah_rendah, lamp_IL_18).
risiko_kbli('56210', menengah, menengah_tinggi, lamp_IL_18).
risiko_kbli('56210', besar,    menengah_tinggi, lamp_IL_18).
risiko_kbli('56290', mikro,    menengah_rendah, lamp_IL_19).
risiko_kbli('56290', kecil,    menengah_rendah, lamp_IL_19).
risiko_kbli('56290', menengah, menengah_tinggi, lamp_IL_19).
risiko_kbli('56290', besar,    menengah_tinggi, lamp_IL_19).
risiko_kbli('56303', mikro,    menengah_rendah, lamp_IL_22).
risiko_kbli('56303', kecil,    menengah_rendah, lamp_IL_22).
risiko_kbli('56303', menengah, menengah_rendah, lamp_IL_22).
risiko_kbli('56303', besar,    menengah_rendah, lamp_IL_22).
risiko_kbli('56304', mikro,    menengah_rendah, lamp_IL_23).
risiko_kbli('56304', kecil,    menengah_rendah, lamp_IL_23).
risiko_kbli('56306', mikro,    menengah_rendah, lamp_IL_24).
risiko_kbli('56306', kecil,    menengah_rendah, lamp_IL_24).

% Lampiran I.F (perindustrian): no mikro rows in the annex
risiko_kbli('10710', kecil,    rendah,          lamp_IF_57).
risiko_kbli('10710', menengah, rendah,          lamp_IF_57).
risiko_kbli('10710', besar,    tinggi,          lamp_IF_57).
risiko_kbli('10750', kecil,    menengah_rendah, lamp_IF_68).
risiko_kbli('10750', menengah, menengah_rendah, lamp_IF_68).
risiko_kbli('10750', besar,    tinggi,          lamp_IF_68).
risiko_kbli('10792', kecil,    rendah,          lamp_IF_78).
risiko_kbli('10792', menengah, rendah,          lamp_IF_78).
risiko_kbli('10792', besar,    menengah_rendah, lamp_IF_78).
