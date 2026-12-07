/*  kb/rules/status.pl -- three-status decision engine and relevance filter

    Owner: B (reasoning engineer).
    Sources: docs/DATABASE.md (butuh_info/2), docs/DECISION.md (D10).
*/

%!  status(+U, +Dokumen, -Status, -Detail) is det.
%   Status is one of: wajib, belum_dapat_ditentukan, tidak_wajib.
status(U, D, wajib, Alasan) :-
    findall(A, wajib_karena(U, D, A), Alasan0),
    Alasan0 \== [],
    !,
    sort(Alasan0, Alasan).

status(U, D, belum_dapat_ditentukan, Kurang) :-
    info_kurang(U, D, Kurang),
    Kurang \== [],
    !.

status(U, D, belum_dapat_ditentukan, [kombinasi_tidak_tercantum(Kode, Skala)]) :-
    kombinasi_tidak_tercantum(U, Kode, Skala),
    butuh_info(D, Atributs),
    memberchk(skala, Atributs),
    !.

status(U, D, tidak_wajib, Alasan) :-
    (   dikecualikan(U, D, Alasan) -> true
    ;   D == sertifikat_halal,
        belum_berlaku(U, Akhir, Ref) -> Alasan = belum_berlaku(Ref, Akhir)
    ;   Alasan = tidak_ada_aturan_pemicu
    ).

%!  info_kurang(+U, +Dokumen, -DaftarKurang) is det.
%   Lists only the attributes that are relevant to U and still unknown.
info_kurang(U, D, Kurang) :-
    butuh_info(D, DaftarAtribut),
    findall(Attr,
            ( member(Attr, DaftarAtribut),
              atribut_relevan(U, D, Attr),
              \+ diketahui(U, Attr)
            ),
            Kurang0),
    (   memberchk(kegiatan, DaftarAtribut),
        perlu_pilih_kbli(U, Kode25)
    ->  append(Kurang0, [pilih_kbli(Kode25)], Kurang1)
    ;   Kurang1 = Kurang0
    ),
    sort(Kurang1, Kurang).

%!  atribut_relevan(+U, +Dokumen, +Atribut) is semidet.
%   Filters out attributes that cannot affect Dokumen for profile U.
atribut_relevan(U, _, gedung_bersama_berizin) :-
    !,
    kegiatan_jasa(U).
atribut_relevan(U, D, diproduksi_industri_rumah_tangga) :-
    !,
    once(( kegiatan(U, Kode),
           pb_umku_bersyarat(Kode, _, D, diproduksi_industri_rumah_tangga, _) )).
atribut_relevan(U, D, menjual_minuman_beralkohol) :-
    !,
    once(( kegiatan(U, Kode),
           pb_umku_bersyarat(Kode, _, D, menjual_minuman_beralkohol, _) )).
atribut_relevan(_, _, _).

%!  diketahui(+U, +Atribut) is semidet.
diketahui(U, kegiatan)        :- !, once(kegiatan(U, _)).
diketahui(U, skala)           :- !, once(skala_usaha(U, _)).
diketahui(U, skala_kemudahan) :- !, once(skala_kemudahan(U, _)).
diketahui(U, Attr)            :- once(jawaban(U, Attr, _)).