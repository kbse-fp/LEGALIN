/*  kb/domain/pb_umku.pl -- supporting permits (PB UMKU)

    pb_umku(Kode, Skala, Dokumen, Ref)
        Always required for that KBLI and scale. Source: Lampiran I and II.
    pb_umku_bersyarat(Kode, Skala, Dokumen, Kondisi, Ref)
        Required only when jawaban(U, Kondisi, ya). Skala may be _ (all
        scales). Kondisi must exist in pertanyaan/3 (C11).

    Document IDs: slhs, hsp, spp_irt, skpl, nkv, pb_umku_pangan_olahan.

    Templates:
    % pb_umku('5xxxx', mikro, hsp, lamp_IL_14).
    % pb_umku_bersyarat('5xxxx', _, spp_irt, diproduksi_industri_rumah_tangga, <ref>).
*/

:- dynamic pb_umku/4.
:- dynamic pb_umku_bersyarat/5.

% From proposal Table 3, checked against the Lampiran I.L and I.F PDFs on
% 2026-11-30: no differences; re-checked 2026-12-14 (final fact audit),
% including the scale cells of SKPL (56101 kecil/menengah/besar, 56303 all
% scales) and SPP-IRT (10710 kecil/menengah, not besar). In I.F the PB UMKU
% column is a long list per row (for example izin edar, SPP-IRT and NKV in
% row 57; NKV, HACCP and Sertifikat Pemenuhan Komitmen Pangan Olahan in
% row 68); it is summarised here as pb_umku_pangan_olahan. SKPL in the
% annex reads "SKPL A atau B dan C".

% Lampiran I.L: 32 rows
pb_umku('56101', mikro,    slhs, lamp_IL_13).
pb_umku('56101', mikro,    nkv,  lamp_IL_13).
pb_umku('56101', kecil,    slhs, lamp_IL_13).
pb_umku('56101', kecil,    nkv,  lamp_IL_13).
pb_umku('56101', menengah, slhs, lamp_IL_13).
pb_umku('56101', menengah, nkv,  lamp_IL_13).
pb_umku('56101', besar,    slhs, lamp_IL_13).
pb_umku('56101', besar,    nkv,  lamp_IL_13).
pb_umku('56102', mikro,    hsp,  lamp_IL_14).
pb_umku('56102', kecil,    hsp,  lamp_IL_14).
pb_umku('56103', mikro,    hsp,  lamp_IL_15).
pb_umku('56103', kecil,    slhs, lamp_IL_15).
pb_umku('56104', mikro,    hsp,  lamp_IL_16).
pb_umku('56104', kecil,    hsp,  lamp_IL_16).
pb_umku('56109', mikro,    hsp,  lamp_IL_17).
pb_umku('56109', kecil,    hsp,  lamp_IL_17).
pb_umku('56210', mikro,    hsp,  lamp_IL_18).
pb_umku('56210', kecil,    hsp,  lamp_IL_18).
pb_umku('56210', menengah, slhs, lamp_IL_18).
pb_umku('56210', besar,    slhs, lamp_IL_18).
pb_umku('56290', mikro,    hsp,  lamp_IL_19).
pb_umku('56290', kecil,    hsp,  lamp_IL_19).
pb_umku('56290', menengah, slhs, lamp_IL_19).
pb_umku('56290', besar,    slhs, lamp_IL_19).
pb_umku('56303', mikro,    hsp,  lamp_IL_22).
pb_umku('56303', kecil,    slhs, lamp_IL_22).
pb_umku('56303', menengah, slhs, lamp_IL_22).
pb_umku('56303', besar,    slhs, lamp_IL_22).
pb_umku('56304', mikro,    hsp,  lamp_IL_23).
pb_umku('56304', kecil,    hsp,  lamp_IL_23).
pb_umku('56306', mikro,    hsp,  lamp_IL_24).
pb_umku('56306', kecil,    hsp,  lamp_IL_24).

% Lampiran I.F: 9 rows. Not counted in proposal Table 6 (which lists 32
% from I.L only), but dokumen(pb_umku_pangan_olahan, ...) exists and the
% annex lists it for these rows.
pb_umku('10710', kecil,    pb_umku_pangan_olahan, lamp_IF_57).
pb_umku('10710', menengah, pb_umku_pangan_olahan, lamp_IF_57).
pb_umku('10710', besar,    pb_umku_pangan_olahan, lamp_IF_57).
pb_umku('10750', kecil,    pb_umku_pangan_olahan, lamp_IF_68).
pb_umku('10750', menengah, pb_umku_pangan_olahan, lamp_IF_68).
pb_umku('10750', besar,    pb_umku_pangan_olahan, lamp_IF_68).
pb_umku('10792', kecil,    pb_umku_pangan_olahan, lamp_IF_78).
pb_umku('10792', menengah, pb_umku_pangan_olahan, lamp_IF_78).
pb_umku('10792', besar,    pb_umku_pangan_olahan, lamp_IF_78).

% Conditional rows. Table 6 planned 3 rows with Skala = _, but SKPL on
% 56101 is listed for kecil, menengah, besar only, and SPP-IRT on 10710
% for kecil, menengah only, so those get one row per scale (6 rows).
% Key (Kode, Skala, Dokumen), decision D7. The trigger question is asked
% only when a row exists at the profile's scale (kondisi_relevan/3 in
% kb/rules/status.pl).
pb_umku_bersyarat('56101', kecil,    skpl,    menjual_minuman_beralkohol,       lamp_IL_13).
pb_umku_bersyarat('56101', menengah, skpl,    menjual_minuman_beralkohol,       lamp_IL_13).
pb_umku_bersyarat('56101', besar,    skpl,    menjual_minuman_beralkohol,       lamp_IL_13).
pb_umku_bersyarat('56303', _,        skpl,    menjual_minuman_beralkohol,       lamp_IL_22).
pb_umku_bersyarat('10710', kecil,    spp_irt, diproduksi_industri_rumah_tangga, lamp_IF_57).
pb_umku_bersyarat('10710', menengah, spp_irt, diproduksi_industri_rumah_tangga, lamp_IF_57).
