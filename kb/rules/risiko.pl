/*  kb/rules/risiko.pl -- risk level per mapped activity and scale

    Owner: B (reasoning engineer).
    Source: PP 28/2025 Lampiran I (facts in kb/domain/risiko.pl).
*/

%!  risiko_kegiatan(+U, -Kode, -Risiko, -Ref) is nondet.
%   Looks up the risk level and source ID for each mapped activity of U.
risiko_kegiatan(U, Kode, Risiko, Ref) :-
    kegiatan(U, Kode),
    skala_usaha(U, Skala),
    risiko_kbli(Kode, Skala, Risiko, Ref).