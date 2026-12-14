/*  kb/rules/status.pl -- three-status decision engine and relevance filter

    Owner: B (reasoning engineer).
    Sources: docs/DATABASE.md (butuh_info/2), docs/DECISION.md (D10).
*/

%!  status(+U, +Dokumen, ?Status, ?Detail) is semidet.
%   Status is one of: wajib, belum_dapat_ditentukan, tidak_wajib.
%   Steadfast: the status is computed first and compared afterwards, so a
%   call with Status already bound, such as status(U, nib, tidak_wajib, _),
%   succeeds only when that really is the status.
status(U, D, Status, Detail) :-
    status_(U, D, Status0, Detail0),
    !,
    Status = Status0,
    Detail = Detail0.

% The three statuses in priority order; the first clause that holds wins.
status_(U, D, wajib, Alasan) :-
    findall(A, wajib_karena(U, D, A), Alasan0),
    Alasan0 \== [],
    !,
    sort(Alasan0, Alasan).

status_(U, D, belum_dapat_ditentukan, Kurang) :-
    info_kurang(U, D, Kurang),
    Kurang \== [],
    !.

status_(U, D, belum_dapat_ditentukan, [kombinasi_tidak_tercantum(Kode, Skala)]) :-
    kombinasi_tidak_tercantum(U, Kode, Skala),
    butuh_info(D, Atributs),
    memberchk(skala, Atributs),
    !.

status_(U, D, tidak_wajib, Alasan) :-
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
    kondisi_relevan(U, D, diproduksi_industri_rumah_tangga).
atribut_relevan(U, D, menjual_minuman_beralkohol) :-
    !,
    kondisi_relevan(U, D, menjual_minuman_beralkohol).
atribut_relevan(_, _, _).

%!  kondisi_relevan(+U, +Dokumen, +Kondisi) is semidet.
%   The trigger question of a conditional PB UMKU matters only when some
%   activity of U has a pb_umku_bersyarat/5 row for Dokumen at U's scale
%   (D7: SKPL on 56101 and SPP-IRT on 10710 are listed for some scales
%   only). While the scale is unknown, any row of the activity counts;
%   the scale itself is then reported as missing as well.
kondisi_relevan(U, D, Kondisi) :-
    once(( kegiatan(U, Kode),
           (   skala_usaha(U, Skala) -> true ; true ),
           pb_umku_bersyarat(Kode, Skala, D, Kondisi, _) )).

%!  diketahui(+U, +Atribut) is semidet.
diketahui(U, kegiatan)        :- !, once(kegiatan(U, _)).
diketahui(U, skala)           :- !, once(skala_usaha(U, _)).
diketahui(U, skala_kemudahan) :- !, once(skala_kemudahan(U, _)).
diketahui(U, Attr)            :- once(jawaban(U, Attr, _)).
