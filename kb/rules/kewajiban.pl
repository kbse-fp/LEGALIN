/*  kb/rules/kewajiban.pl -- licensing, basic requirements, and PB UMKU rules

    Owner: B (reasoning engineer).
    Sources: PP 28/2025 Pasal 12, 13, 130-133, Lampiran I & II;
             Decisions D2 (shared-building exemption) and D7 (per-scale PB UMKU).
*/

:- multifile wajib_karena/3.
:- discontiguous wajib_karena/3.

% 1. Perizinan Berusaha Berbasis Risiko (PP 28/2025 Pasal 130-133)
wajib_karena(U, D, aturan(Ref, via_risiko(Kode, Risiko))) :-
    risiko_kegiatan(U, Kode, Risiko, Ref),
    izin_risiko(Risiko, D).

% 2. Persyaratan Dasar: KKPR, Persetujuan Lingkungan, PBG, SLF (Pasal 12),
%    one reason per activity. Pasal 13 (D2) exempts only service activities
%    (KBLI 56) in a licensed shared building, so:
%    - an industry activity always needs the basic requirements;
%    - a service activity needs them once the user answers 'tidak' to
%      gedung_bersama_berizin; while unknown, status/4 reports the question.
%    Source: pp28_ps13 ("Pasal 12 dan 13"), the register ID for both articles.
wajib_karena(U, D, aturan(pp28_ps13, persyaratan_dasar(Kode))) :-
    persyaratan_dasar(D),
    kegiatan(U, Kode),
    (   kode_jasa(Kode)
    ->  jawaban(U, gedung_bersama_berizin, tidak)
    ;   true
    ).

% 3. PB UMKU Tetap (Lampiran I)
wajib_karena(U, D, aturan(Ref, pb_umku(Kode, Skala))) :-
    kegiatan(U, Kode),
    skala_usaha(U, Skala),
    pb_umku(Kode, Skala, D, Ref).

% 4. PB UMKU Bersyarat (Lampiran I & II, per D7 Skala bisa spesifik atau _)
wajib_karena(U, D, aturan(Ref, pb_umku_bersyarat(Kode, Skala, Kondisi))) :-
    kegiatan(U, Kode),
    skala_usaha(U, Skala),
    pb_umku_bersyarat(Kode, Skala, D, Kondisi, Ref),
    jawaban(U, Kondisi, ya).

%!  dikecualikan(+U, +Dokumen, -Alasan) is semidet.
%   PP 28/2025 Pasal 13 (D2): a business whose activities are all services
%   (KBLI 56), in a licensed shared building, is exempt from all four basic
%   requirements. With an industry activity in the profile there is no
%   exemption, because that activity still needs them (rule 2 above).
dikecualikan(U, D, pengecualian(pp28_ps13, gedung_bersama_berizin)) :-
    persyaratan_dasar(D),
    semua_kegiatan_jasa(U),
    jawaban(U, gedung_bersama_berizin, ya).
