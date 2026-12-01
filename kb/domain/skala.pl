/*  kb/domain/skala.pl -- ambang_skala(Kriteria, Skala, Batas)

    Source: PP 7/2021 Pasal 35. Kriteria: modal | omzet.
    Batas: inclusive upper bound in integer rupiah; tak_terbatas for besar.
    Exactly 8 rows; bounds increase mikro < kecil < menengah (C7).

    Template:
    % ambang_skala(modal, mikro, <rupiah>).
    % ambang_skala(modal, besar, tak_terbatas).
*/

:- dynamic ambang_skala/3.

% PP 7/2021 Pasal 35 ayat (3), checked 2026-11-30. The amounts in the
% copied text had scan errors; the spelled-out amounts (satu, lima,
% sepuluh miliar rupiah) were used. The ayat names mikro, kecil, menengah
% only; besar is everything above menengah.
ambang_skala(modal, mikro,    1000000000).
ambang_skala(modal, kecil,    5000000000).
ambang_skala(modal, menengah, 10000000000).
ambang_skala(modal, besar,    tak_terbatas).

% PP 7/2021 Pasal 35 ayat (5) (sumber pp7_ps35_5), checked 2026-11-30.
% Ayat (4) says annual sales are used for kemudahan; ayat (5) gives the
% amounts. As with modal, besar is everything above menengah.
ambang_skala(omzet, mikro,    2000000000).
ambang_skala(omzet, kecil,    15000000000).
ambang_skala(omzet, menengah, 50000000000).
ambang_skala(omzet, besar,    tak_terbatas).
