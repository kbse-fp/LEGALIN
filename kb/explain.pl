/*  kb/explain.pl -- ordered explanation chains with regulation citations

    Owner: B (reasoning engineer).

    Every step is step(Teks, Ref, DokSumber, Pasal). Teks is shown to the
    user as is, so it is plain Indonesian: dates as "17 Oktober 2028", risk
    levels and scales with spaces, documents by name. Every Ref must exist
    in sumber/3 (constraint C1); sumber_step/3 marks a missing one.
*/

%!  penjelasan(+U, +Dokumen, -Langkah:list) is det.
%   Builds the explanation of Dokumen's status for profile U. For wajib it
%   is a list of rantai(Jenis, Kode, Steps), one per reason; otherwise a
%   list of steps (possibly empty).
penjelasan(U, D, Langkah) :-
    status(U, D, Status, Detail),
    penjelasan_status(U, D, Status, Detail, Langkah).

penjelasan_status(U, D, wajib, AlasanList, Langkah) :-
    !,
    findall(Rantai,
            ( member(A, AlasanList),
              alasan_ke_langkah(U, D, A, Rantai)
            ),
            Langkah).

penjelasan_status(_U, _D, tidak_wajib, pengecualian(Ref, gedung_bersama_berizin), [Step]) :-
    !,
    sumber_step(Ref,
                'Dikecualikan karena seluruh kegiatan adalah usaha jasa di gedung bersama yang pengelolanya sudah memiliki persyaratan dasar',
                Step).

penjelasan_status(U, _D, tidak_wajib, belum_berlaku(Ref, Akhir), [S1, S2]) :-
    !,
    langkah_skala_omzet(U, S1),
    tanggal_teks(Akhir, TA),
    format(atom(T2), 'Masa penahapan kewajiban halal berakhir ~w, setelah tanggal pemeriksaan', [TA]),
    sumber_step(Ref, T2, S2).

penjelasan_status(_U, _D, tidak_wajib, tidak_ada_aturan_pemicu, []) :- !.

penjelasan_status(_U, _D, belum_dapat_ditentukan, _Kurang, []).

%!  alasan_ke_langkah(+U, +Dokumen, +Alasan, -Rantai) is semidet.
%   Turns one wajib_karena/3 reason into rantai(Jenis, Kode, Steps).
alasan_ke_langkah(U, D, aturan(Ref, via_risiko(Kode, Risiko)),
                  rantai(via_risiko, Kode, [S1, S2, S3])) :-
    skala_usaha(U, Skala),
    label(Skala, LS),
    label(Risiko, LR),
    format(atom(T1), 'Skala usaha ~w menurut modal', [LS]),
    sumber_step(pp7_ps35_3, T1, S1),
    format(atom(T2), 'Tingkat risiko KBLI ~w untuk skala ~w adalah ~w', [Kode, LS, LR]),
    sumber_step(Ref, T2, S2),
    risiko_ref(Risiko, D, RefPasal),
    nama_dokumen(D, Nama),
    format(atom(T3), 'Risiko ~w mewajibkan ~w', [LR, Nama]),
    sumber_step(RefPasal, T3, S3).

alasan_ke_langkah(_U, D, aturan(Ref, pb_umku(Kode, Skala)),
                  rantai(pb_umku, Kode, [S1])) :-
    label(Skala, LS),
    nama_dokumen(D, Nama),
    format(atom(T1), 'KBLI ~w skala ~w memerlukan ~w', [Kode, LS, Nama]),
    sumber_step(Ref, T1, S1).

alasan_ke_langkah(_U, D, aturan(Ref, pb_umku_bersyarat(Kode, _Skala, Kondisi)),
                  rantai(pb_umku_bersyarat, Kode, [S1])) :-
    nama_dokumen(D, Nama),
    (   pertanyaan(Kondisi, Tanya, _) -> true ; label(Kondisi, Tanya) ),
    format(atom(T1), 'KBLI ~w memerlukan ~w karena jawaban Anda "Ya" untuk: ~w',
           [Kode, Nama, Tanya]),
    sumber_step(Ref, T1, S1).

alasan_ke_langkah(_U, D, aturan(Ref, persyaratan_dasar(Kode)),
                  rantai(persyaratan_dasar, Kode, Langkah)) :-
    nama_dokumen(D, Nama),
    format(atom(T1), 'Kegiatan KBLI ~w wajib memenuhi persyaratan dasar, termasuk ~w', [Kode, Nama]),
    sumber_step(Ref, T1, S1),
    (   kode_jasa(Kode)
    ->  sumber_step(Ref,
                    'Usaha tidak berada di gedung bersama yang sudah berizin, sehingga pengecualian Pasal 13 tidak berlaku',
                    S2),
        Langkah = [S1, S2]
    ;   Langkah = [S1]
    ).

alasan_ke_langkah(U, _D, aturan(Ref, halal(Kode, _Skala, Akhir)),
                  rantai(halal, Kode, [S1, S2])) :-
    langkah_skala_omzet(U, S1),
    tanggal_teks(Akhir, TA),
    format(atom(T2), 'Masa penahapan kewajiban halal untuk KBLI ~w berakhir ~w, sebelum tanggal pemeriksaan',
           [Kode, TA]),
    sumber_step(Ref, T2, S2).

% The scale by annual sales, which sets the halal schedule (PP 7/2021 Pasal 35 ayat (5)).
langkah_skala_omzet(U, Step) :-
    (   skala_kemudahan(U, Skala) -> label(Skala, LS) ; LS = 'belum diketahui' ),
    format(atom(T), 'Skala usaha ~w menurut hasil penjualan tahunan', [LS]),
    sumber_step(pp7_ps35_5, T, Step).

sumber_step(Ref, Teks, step(Teks, Ref, Dok, Pasal)) :-
    (   sumber(Ref, Dok, Pasal) -> true
    ;   Dok = 'Sumber belum terdaftar', Pasal = '-'
    ).

%!  risiko_ref(+Risiko, +Dokumen, -Ref) is det.
%   The article that requires Dokumen at a risk level (PP 28/2025 Pasal 130
%   to 133). D8: the self-declared Sertifikat Standar cites Pasal 131 ayat (2);
%   the other documents at that level cite ayat (1).
risiko_ref(menengah_rendah, sertifikat_standar_pernyataan_mandiri, pp28_ps131_2) :- !.
risiko_ref(rendah,          _, pp28_ps130).
risiko_ref(menengah_rendah, _, pp28_ps131_1).
risiko_ref(menengah_tinggi, _, pp28_ps132).
risiko_ref(tinggi,          _, pp28_ps133).

% ------------------------------------------------------------- wording

%   'menengah_rendah' -> 'menengah rendah'
label(Atom, Label) :-
    atomic_list_concat(Kata, '_', Atom),
    atomic_list_concat(Kata, ' ', Label).

nama_dokumen(D, Nama) :-
    (   dokumen(D, Nama0, _) -> Nama = Nama0 ; label(D, Nama) ).

%   date(2028, 10, 17) -> '17 Oktober 2028'
tanggal_teks(date(Y, M, D), Teks) :-
    nth1(M, ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
             'Agustus', 'September', 'Oktober', 'November', 'Desember'], Bulan),
    format(atom(Teks), '~d ~w ~d', [D, Bulan, Y]).
