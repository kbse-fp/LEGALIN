/*  kb/rules/skala.pl -- business scale from capital and annual sales

    Owner: B (reasoning engineer).
    Source: PP 7/2021 Pasal 35 (facts in kb/domain/skala.pl).
*/

%!  skala_usaha(+U, -Skala) is semidet.
%   Determines business scale from capital (modal/2) for risk lookup.
%   Fails when modal(U, _) is absent (unknown).
skala_usaha(U, Skala) :-
    modal(U, Nilai),
    skala_modal(Nilai, Skala).

%!  skala_kemudahan(+U, -Skala) is semidet.
%   Determines business scale from annual sales (omzet/2) for halal timing.
%   Fails when omzet(U, _) is absent (unknown).
skala_kemudahan(U, Skala) :-
    omzet(U, Nilai),
    skala_omzet(Nilai, Skala).

%!  skala_modal(+Nilai:int, -Skala) is det.
skala_modal(Nilai, Skala) :-
    skala_kriteria(modal, Nilai, Skala).

%!  skala_omzet(+Nilai:int, -Skala) is det.
skala_omzet(Nilai, Skala) :-
    skala_kriteria(omzet, Nilai, Skala).

skala_kriteria(Kriteria, Nilai, Skala) :-
    integer(Nilai),
    Nilai >= 0,
    (   ambang_skala(Kriteria, mikro, B1), Nilai =< B1 -> Skala = mikro
    ;   ambang_skala(Kriteria, kecil, B2), Nilai =< B2 -> Skala = kecil
    ;   ambang_skala(Kriteria, menengah, B3), Nilai =< B3 -> Skala = menengah
    ;   Skala = besar
    ).