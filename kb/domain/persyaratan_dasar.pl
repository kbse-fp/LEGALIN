/*  kb/domain/persyaratan_dasar.pl -- persyaratan_dasar(Dokumen)

    Source: PP 28/2025 Pasal 12 (sumber pp28_ps13). Exactly 4 rows.
    Checked against Pasal 12 ayat (1) on 2026-11-30: a. KKPR; b. PL;
    c. PBG dan SLF (one letter in the text, two documents here).
*/

:- dynamic persyaratan_dasar/1.

persyaratan_dasar(kkpr).
persyaratan_dasar(persetujuan_lingkungan).
persyaratan_dasar(pbg).
persyaratan_dasar(slf).
