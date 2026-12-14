/*  kb/domain/ui.pl -- display data for the frontend

    dokumen(Id, Nama, Kategori)         15 rows, from docs/DATABASE.md
    pertanyaan(Atribut, Teks, Penjelasan)
    butuh_info(Dokumen, DaftarAtribut)  exactly one row per dokumen/3 row

    pertanyaan/3 texts were reviewed for the team on 2026-11-30 (UI copy,
    not regulation values). The SPP-IRT question was reworded on 2026-12-14
    (decision D11) to carry the exemptions of Peraturan BPOM 4/2024 Pasal 3
    ayat (3), read in the regulation text that day. butuh_info/2 has one row per dokumen/3 row
    (C10), filled on 2026-11-30 on behalf of B; B checks them against the
    status rules when those are written.
*/

:- dynamic dokumen/3.
:- dynamic pertanyaan/3.
:- dynamic butuh_info/2.

dokumen(nib, 'Nomor Induk Berusaha (NIB)', pb_berbasis_risiko).
dokumen(sertifikat_standar_pernyataan_mandiri, 'Sertifikat Standar (pernyataan mandiri)', pb_berbasis_risiko).
dokumen(sertifikat_standar_terverifikasi, 'Sertifikat Standar (terverifikasi)', pb_berbasis_risiko).
dokumen(izin, 'Izin', pb_berbasis_risiko).
dokumen(kkpr, 'Kesesuaian Kegiatan Pemanfaatan Ruang (KKPR)', persyaratan_dasar).
dokumen(persetujuan_lingkungan, 'Persetujuan Lingkungan', persyaratan_dasar).
dokumen(pbg, 'Persetujuan Bangunan Gedung (PBG)', persyaratan_dasar).
dokumen(slf, 'Sertifikat Laik Fungsi (SLF)', persyaratan_dasar).
dokumen(slhs, 'Sertifikat Laik Higiene Sanitasi (SLHS)', pb_umku).
dokumen(hsp, 'Label Higiene Sanitasi Pangan (HSP)', pb_umku).
dokumen(spp_irt, 'Sertifikat Produksi Pangan Industri Rumah Tangga (SPP-IRT)', pb_umku).
dokumen(skpl, 'Surat Keterangan Penjualan Langsung Minuman Beralkohol (SKPL)', pb_umku).
dokumen(nkv, 'Sertifikasi Nomor Kontrol Veteriner (NKV)', pb_umku).
dokumen(pb_umku_pangan_olahan, 'PB UMKU pangan olahan lainnya', pb_umku).
dokumen(sertifikat_halal, 'Sertifikat Halal', halal).

pertanyaan(gedung_bersama_berizin,
    'Apakah usaha berada di gedung atau kompleks perdagangan/jasa yang dipakai bersama (misalnya mal, food court, atau ruko dalam kompleks) dan pengelolanya sudah memiliki KKPR, persetujuan lingkungan, PBG, dan/atau SLF?',
    'Menurut Pasal 13 PP 28/2025, usaha perdagangan/jasa di gedung bersama yang pengelolanya sudah memiliki persyaratan dasar tidak perlu mengurus persyaratan dasar sendiri.').
pertanyaan(menjual_minuman_beralkohol,
    'Apakah usaha menjual minuman beralkohol?',
    'Penjualan langsung minuman beralkohol memerlukan izin tambahan.').
pertanyaan(diproduksi_industri_rumah_tangga,
    'Apakah produk pangan olahan dibuat oleh industri rumah tangga (tempat usaha di tempat tinggal) untuk dijual dalam kemasan eceran, dan bukan pangan siap saji atau pangan yang umur simpannya kurang dari 7 hari?',
    'Menurut Pasal 3 Peraturan BPOM 4/2024, pangan olahan tertentu produksi industri rumah tangga yang dijual dalam kemasan eceran wajib memiliki SPP-IRT. Pangan dengan umur simpan kurang dari 7 hari, pangan siap saji, dan pangan yang belum diolah dikecualikan, sehingga jawab "Tidak" untuk produk seperti itu.').
pertanyaan(produk_wajib_halal,
    'Apakah produk yang dijual termasuk produk yang wajib bersertifikat halal?',
    'Makanan, minuman, dan jasa penyajiannya wajib bersertifikat halal sesuai jadwal penahapan dalam PP 42/2024 sebagaimana diubah dengan PP 40/2026.').
pertanyaan(pilih_kbli,
    'Kode KBLI 2025 Anda terbagi ke beberapa kode di lampiran. Mana yang paling sesuai dengan kegiatan Anda?',
    'Pilih satu kode agar tingkat risikonya bisa ditentukan.').

% PB by risk level: the risk needs the activity and the capital scale.
butuh_info(nib,                                   [kegiatan, skala]).
butuh_info(sertifikat_standar_pernyataan_mandiri, [kegiatan, skala]).
butuh_info(sertifikat_standar_terverifikasi,      [kegiatan, skala]).
butuh_info(izin,                                  [kegiatan, skala]).
% Basic requirements (Pasal 12), with the Pasal 13 exemption question.
butuh_info(kkpr,                                  [kegiatan, gedung_bersama_berizin]).
butuh_info(persetujuan_lingkungan,                [kegiatan, gedung_bersama_berizin]).
butuh_info(pbg,                                   [kegiatan, gedung_bersama_berizin]).
butuh_info(slf,                                   [kegiatan, gedung_bersama_berizin]).
% PB UMKU attached to (KBLI, scale) in Lampiran I.
butuh_info(slhs,                                  [kegiatan, skala]).
butuh_info(hsp,                                   [kegiatan, skala]).
butuh_info(nkv,                                   [kegiatan, skala]).
butuh_info(pb_umku_pangan_olahan,                 [kegiatan, skala]).
% Conditional PB UMKU: listed per scale, plus the trigger question.
butuh_info(skpl,                                  [kegiatan, skala, menjual_minuman_beralkohol]).
butuh_info(spp_irt,                               [kegiatan, skala, diproduksi_industri_rumah_tangga]).
% Halal: scale by annual sales (PP 42/2024 Pasal 98 ayat (2)).
butuh_info(sertifikat_halal,                      [kegiatan, skala_kemudahan, produk_wajib_halal]).
