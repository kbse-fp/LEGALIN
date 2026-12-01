/*  kb/rules/halal.pl -- halal certification obligation by check date

    Owner: B (reasoning engineer).
    Sources: PP 42/2024 Pasal 155 & 160, PP 40/2026 Pasal 160 ayat (1a) (D1).
*/

:- multifile wajib_karena/3.
:- discontiguous wajib_karena/3.

% Wajib halal jika produk wajib halal, skala omzet diketahui, dan
% tanggal periksa sudah melewati akhir masa penahapan.
wajib_karena(U, sertifikat_halal, aturan(Ref, halal(Skala, Akhir))) :-
    kegiatan(U, _),
    skala_kemudahan(U, Skala),
    jawaban(U, produk_wajib_halal, ya),
    jadwal_halal_aktif(U, Skala, Akhir, Ref),
    tanggal_periksa(Tgl),
    Tgl @> Akhir.

%!  belum_berlaku(+U, -Akhir, -Ref) is semidet.
%   True when the halal phase-in has not yet ended on tanggal_periksa.
belum_berlaku(U, Akhir, Ref) :-
    kegiatan(U, _),
    skala_kemudahan(U, Skala),
    jawaban(U, produk_wajib_halal, ya),
    jadwal_halal_aktif(U, Skala, Akhir, Ref),
    tanggal_periksa(Tgl),
    \+ (Tgl @> Akhir).

% D1: KBLI 56 (jasa) memakai jadwal_halal_jasa/3; KBLI 10 memakai jadwal_halal/3.
jadwal_halal_aktif(U, Skala, Akhir, Ref) :-
    (   kegiatan_jasa(U)
    ->  jadwal_halal_jasa(Skala, Akhir, Ref)
    ;   jadwal_halal(Skala, Akhir, Ref)
    ).