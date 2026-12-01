/*  kb/rules/bandingkan.pl -- what-if comparison between two profiles

    Owner: B (reasoning engineer).
    Contract: docs/API.md ("POST /api/bandingkan").
*/

%!  bandingkan(+U1, +U2, -Perubahan:list) is det.
%   Compares evaluated statuses of profile U1 (sebelum) and U2 (sesudah).
%   Returns a list of perubahan(Dokumen, Nama, Dari, Ke, Penyebab).
bandingkan(U1, U2, Perubahan) :-
    findall(
        perubahan(D, Nama, S1, S2, Penyebab),
        ( dokumen(D, Nama, _),
          status(U1, D, S1, _),
          status(U2, D, S2, _),
          S1 \== S2,
          penyebab_perubahan(U1, U2, D, S1, S2, Penyebab)
        ),
        Perubahan
    ).

penyebab_perubahan(U1, U2, _D, _S1, _S2, Penyebab) :-
    skala_usaha(U1, Sk1),
    skala_usaha(U2, Sk2),
    Sk1 \== Sk2,
    !,
    format(atom(Penyebab), 'Skala usaha berubah dari ~w ke ~w', [Sk1, Sk2]).

penyebab_perubahan(U1, U2, sertifikat_halal, _S1, _S2, Penyebab) :-
    skala_kemudahan(U1, Sk1),
    skala_kemudahan(U2, Sk2),
    Sk1 \== Sk2,
    !,
    format(atom(Penyebab), 'Skala omzet berubah dari ~w ke ~w', [Sk1, Sk2]).

penyebab_perubahan(_U1, _U2, _D, S1, S2, Penyebab) :-
    format(atom(Penyebab), 'Status berubah dari ~w menjadi ~w karena perubahan data profil', [S1, S2]).