/*  kb/rules/halal.pl -- halal certification obligation by check date

    Owner: B (reasoning engineer).
    Sources: PP 42/2024 Pasal 155 & 160, PP 40/2026 Pasal 160 ayat (1a) (D1).
*/

:- multifile wajib_karena/3.
:- discontiguous wajib_karena/3.

%!  jadwal_kegiatan(+U, -Kode, -Skala, -Akhir, -Ref) is nondet.
%   The end of the halal phase-in for each activity of U (D1): a service
%   activity (KBLI 56) follows jadwal_halal_jasa/3, an industry activity
%   (KBLI 10) follows jadwal_halal/3. The scale is the one by annual sales.
jadwal_kegiatan(U, Kode, Skala, Akhir, Ref) :-
    kegiatan(U, Kode),
    skala_kemudahan(U, Skala),
    (   kode_jasa(Kode)
    ->  jadwal_halal_jasa(Skala, Akhir, Ref)
    ;   jadwal_halal(Skala, Akhir, Ref)
    ).

% Wajib halal for every activity whose phase-in ended before the check date,
% when the products must be halal-certified.
wajib_karena(U, sertifikat_halal, aturan(Ref, halal(Kode, Skala, Akhir))) :-
    jawaban(U, produk_wajib_halal, ya),
    tanggal_periksa(Tgl),
    jadwal_kegiatan(U, Kode, Skala, Akhir, Ref),
    Tgl @> Akhir.

%!  belum_berlaku(+U, -Akhir, -Ref) is semidet.
%   True when no activity's phase-in has ended on tanggal_periksa. Akhir is
%   the earliest end among the activities: the day after it, the obligation
%   starts.
belum_berlaku(U, Akhir, Ref) :-
    jawaban(U, produk_wajib_halal, ya),
    tanggal_periksa(Tgl),
    findall(A-R, jadwal_kegiatan(U, _, _, A, R), Jadwal),
    Jadwal \== [],
    \+ ( member(A-_, Jadwal), Tgl @> A ),
    msort(Jadwal, [Akhir-Ref|_]).
