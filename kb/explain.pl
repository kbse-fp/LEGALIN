/*  kb/explain.pl -- ordered explanation chains with regulation citations

    Owner: B (reasoning engineer).
*/

%!  penjelasan(+U, +Dokumen, -Langkah:list) is det.
%   Builds an ordered list of step(Teks, Ref, DokSumber, Pasal) for Dokumen.
penjelasan(U, D, Langkah) :-
    status(U, D, Status, Detail),
    penjelasan_status(U, D, Status, Detail, Langkah).

penjelasan_status(U, _D, wajib, AlasanList, Langkah) :-
    findall(Step,
            ( member(A, AlasanList),
              alasan_ke_langkah(U, A, Step)
            ),
            Langkah).

penjelasan_status(_U, _D, tidak_wajib, pengecualian(Ref, gedung_bersama_berizin), [Step]) :-
    !,
    sumber_step(Ref, 'Dikecualikan karena usaha jasa berada di gedung bersama yang sudah berizin', Step).

penjelasan_status(U, _D, tidak_wajib, belum_berlaku(Ref, Akhir), Langkah) :-
    !,
    (   skala_kemudahan(U, Skala) -> true ; Skala = tidak_diketahui ),
    format(atom(T1), 'Skala usaha berdasarkan omzet adalah ~w', [Skala]),
    sumber_step(pp7_ps35_5, T1, S1),
    format(atom(T2), 'Masa penahapan wajib halal berakhir pada ~w', [Akhir]),
    sumber_step(Ref, T2, S2),
    Langkah = [S1, S2].

penjelasan_status(_U, _D, tidak_wajib, tidak_ada_aturan_pemicu, []) :- !.

penjelasan_status(_U, _D, belum_dapat_ditentukan, _Kurang, []).

% Mengubah satu term wajib_karena/3 menjadi langkah-langkah terurut
alasan_ke_langkah(U, aturan(Ref, via_risiko(Kode, Risiko)),
                  rantai(via_risiko, Kode, [S1, S2, S3])) :-
    skala_usaha(U, Skala),
    format(atom(T1), 'Skala usaha berdasarkan modal adalah ~w', [Skala]),
    sumber_step(pp7_ps35_3, T1, S1),
    format(atom(T2), 'Tingkat risiko KBLI ~w skala ~w adalah ~w', [Kode, Skala, Risiko]),
    sumber_step(Ref, T2, S2),
    risiko_ref(Risiko, RefPasal),
    format(atom(T3), 'Risiko ~w mewajibkan dokumen ini', [Risiko]),
    sumber_step(RefPasal, T3, S3).

alasan_ke_langkah(_U, aturan(Ref, pb_umku(Kode, Skala)),
                  rantai(pb_umku, Kode, [S1])) :-
    format(atom(T1), 'KBLI ~w skala ~w memerlukan PB UMKU ini', [Kode, Skala]),
    sumber_step(Ref, T1, S1).

alasan_ke_langkah(_U, aturan(Ref, pb_umku_bersyarat(Kode, _Skala, Kondisi)),
                  rantai(pb_umku_bersyarat, Kode, [S1])) :-
    format(atom(T1), 'KBLI ~w memerlukan PB UMKU ini karena kondisi ~w terpenuhi', [Kode, Kondisi]),
    sumber_step(Ref, T1, S1).

alasan_ke_langkah(_U, aturan(Ref, persyaratan_dasar),
                  rantai(persyaratan_dasar, null, [S1])) :-
    sumber_step(Ref, 'Setiap pelaku usaha wajib memenuhi persyaratan dasar', S1).

alasan_ke_langkah(_U, aturan(Ref, halal(Skala, Akhir)),
                  rantai(halal, null, [S1, S2])) :-
    format(atom(T1), 'Skala usaha berdasarkan omzet adalah ~w', [Skala]),
    sumber_step(pp7_ps35_5, T1, S1),
    format(atom(T2), 'Tanggal periksa melewati batas penahapan ~w', [Akhir]),
    sumber_step(Ref, T2, S2).

sumber_step(Ref, Teks, step(Teks, Ref, Dok, Pasal)) :-
    (   sumber(Ref, Dok, Pasal) -> true
    ;   Dok = 'Sumber belum terdaftar', Pasal = '-'
    ).

risiko_ref(rendah,          pp28_ps130).
risiko_ref(menengah_rendah, pp28_ps131_1).
risiko_ref(menengah_tinggi, pp28_ps132).
risiko_ref(tinggi,          pp28_ps133).