/*  kb/rules/kegiatan.pl -- activity mapping and unlisted combinations

    Owner: B (reasoning engineer).
    Sources: Peraturan BPS 7/2025, BPS conversion table 2026 (D4),
             PP 28/2025 Lampiran I (D6).
*/

%!  kegiatan(+U, -KodeLampiran) is nondet.
%   Maps each user KBLI input to a Lampiran I (kbli2020) code.
%   Split KBLI 2025 codes (pecah) map only after pilih_kbli(Kode25) is answered.
kegiatan(U, Kode) :-
    kbli_pengguna(U, kbli2020, Kode).
kegiatan(U, KodeLampiran) :-
    kbli_pengguna(U, kbli2025, Kode25),
    konversi_kbli(Kode25, KodeLampiran, satu_satu).
kegiatan(U, KodeLampiran) :-
    kbli_pengguna(U, kbli2025, Kode25),
    konversi_kbli(Kode25, _, pecah),
    jawaban(U, pilih_kbli(Kode25), KodeLampiran),
    konversi_kbli(Kode25, KodeLampiran, pecah).

%!  perlu_pilih_kbli(+U, -Kode25) is nondet.
%   True when U has a split KBLI 2025 code without a pilih_kbli answer yet.
perlu_pilih_kbli(U, Kode25) :-
    kbli_pengguna(U, kbli2025, Kode25),
    once(konversi_kbli(Kode25, _, pecah)),
    \+ jawaban(U, pilih_kbli(Kode25), _).

%!  kode_jasa(+Kode) is semidet.
%   True when the Lampiran I code is a service activity (KBLI 56, per D1 & D2).
%   D1 (halal schedule) and D2 (shared-building exemption) apply per
%   activity: in a profile with both a cafe and a bakery, only the cafe
%   follows the service rules.
kode_jasa(Kode) :-
    kbli(kbli2020, Kode, _, Kelompok),
    kelompok_jasa(Kelompok),
    !.

%!  kegiatan_jasa(+U) is semidet.
%   True when U has at least one service activity.
kegiatan_jasa(U) :-
    once(( kegiatan(U, Kode), kode_jasa(Kode) )).

%!  semua_kegiatan_jasa(+U) is semidet.
%   True when U has activities and every one of them is a service activity.
semua_kegiatan_jasa(U) :-
    kegiatan_jasa(U),
    \+ ( kegiatan(U, Kode), \+ kode_jasa(Kode) ).

%!  kombinasi_tidak_tercantum(+U, -Kode, -Skala) is nondet.
%   True when (Kode, Skala) has no row in risiko_kbli/4 (e.g. micro KBLI 10).
kombinasi_tidak_tercantum(U, Kode, Skala) :-
    kegiatan(U, Kode),
    skala_usaha(U, Skala),
    \+ risiko_kbli(Kode, Skala, _, _).
