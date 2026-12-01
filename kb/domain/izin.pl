/*  kb/domain/izin.pl -- izin_risiko(Risiko, Dokumen), mulai_operasi(Risiko, Syarat)

    Source: PP 28/2025 Pasal 130 to 133.
    izin_risiko: 7 rows; every risk level includes nib (C8).
    mulai_operasi: 4 rows, one per risk level; Syarat is an atom such as
    setelah_nib_dan_pernyataan_mandiri.
    Document IDs: nib, sertifikat_standar_pernyataan_mandiri,
    sertifikat_standar_terverifikasi, izin.

    Template:
    % izin_risiko(rendah, nib).
    % mulai_operasi(rendah, <syarat>).
*/

:- dynamic izin_risiko/2.
:- dynamic mulai_operasi/2.
% Rows are grouped per article (Pasal 130 to 133), so both predicates
% alternate in this file.
:- discontiguous izin_risiko/2.
:- discontiguous mulai_operasi/2.

% All rows checked against PP 28/2025 Pasal 130 to 133 on 2026-11-30.

% Pasal 130: rendah = NIB, which is also the legality to operate.
izin_risiko(rendah, nib).
mulai_operasi(rendah, setelah_nib).

% Pasal 131 ayat (1): NIB and Sertifikat Standar; ayat (2): the
% certificate is the business's own statement (pernyataan); ayat (4):
% together they allow persiapan, operasional and komersial.
izin_risiko(menengah_rendah, nib).
izin_risiko(menengah_rendah, sertifikat_standar_pernyataan_mandiri).
mulai_operasi(menengah_rendah, setelah_nib_dan_pernyataan_mandiri).

% Pasal 132 ayat (1): NIB and Sertifikat Standar; ayat (2): issued after
% verification; ayat (5): the unverified certificate allows persiapan
% only; ayat (6): operation needs the verified certificate.
izin_risiko(menengah_tinggi, nib).
izin_risiko(menengah_tinggi, sertifikat_standar_terverifikasi).
mulai_operasi(menengah_tinggi, setelah_sertifikat_standar_terverifikasi).

% Pasal 133 ayat (1): NIB and Izin; ayat (3): NIB alone allows persiapan;
% ayat (4): operation needs the Izin.
izin_risiko(tinggi, nib).
izin_risiko(tinggi, izin).
mulai_operasi(tinggi, setelah_izin_terbit).
