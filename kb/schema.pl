/*  kb/schema.pl -- predicate signatures and allowed values

    Owner: A (knowledge engineer). Source of truth: docs/DATABASE.md.
    The integrity tests (tests/test_kb_integrity.pl, constraint C6) check
    every enumerated value in the knowledge base against allowed/2.

    Field types: atom, code (quoted 5-digit KBLI code such as '56102'),
    int (integer rupiah), date (date(Y,M,D)), text (quoted atom), list.

    Domain predicates (the files in kb/domain/, kb/sources.pl)
    -------------------------------------------------
    kbli(Versi, Kode, Judul, Kelompok)                      key (Versi, Kode)
    konversi_kbli(Kode2025, KodeLampiran, Pola)             key (Kode2025, KodeLampiran)
    ambang_skala(Kriteria, Skala, Batas)                    key (Kriteria, Skala), 8 rows
    risiko_kbli(Kode, Skala, Risiko, Ref)                   key (Kode, Skala)
    izin_risiko(Risiko, Dokumen)                            key (Risiko, Dokumen)
    mulai_operasi(Risiko, Syarat)                           key Risiko, 4 rows
    pb_umku(Kode, Skala, Dokumen, Ref)                      key (Kode, Skala, Dokumen)
    pb_umku_bersyarat(Kode, Skala, Dokumen, Kondisi, Ref)   key (Kode, Skala, Dokumen); Skala may be _
    persyaratan_dasar(Dokumen)                              4 rows
    jadwal_halal(Skala, AkhirPenahapan, Ref)                key Skala, 4 rows
    jadwal_halal_jasa(Skala, AkhirPenahapan, Ref)           key Skala, 4 rows (service products)
    kelompok_jasa(Kelompok)                                 3 rows; KBLI groups that are services
    dokumen(Id, Nama, Kategori)                             display data
    pertanyaan(Atribut, Teks, Penjelasan)                   display data
    butuh_info(Dokumen, DaftarAtribut)                      key Dokumen
    sumber(Id, Dokumen, Pasal)                              key Id; mirrors docs/sources.csv
*/

allowed(versi,            [kbli2020, kbli2025]).
allowed(kelompok,         [penyediaan_makanan, penyediaan_minuman,
                           jasa_boga, industri_pangan_olahan]).
allowed(pola,             [satu_satu, pecah]).
allowed(kriteria,         [modal, omzet]).
allowed(skala,            [mikro, kecil, menengah, besar]).
allowed(risiko,           [rendah, menengah_rendah, menengah_tinggi, tinggi]).
allowed(kategori_dokumen, [pb_berbasis_risiko, persyaratan_dasar, pb_umku, halal]).
allowed(nilai_jawaban,    [ya, tidak]).
allowed(atribut_bawaan,   [kegiatan, skala, skala_kemudahan]).

%!  nilai_sah(+Jenis, +Nilai) is semidet.
%   True when Nilai is an allowed value of kind Jenis.
nilai_sah(Jenis, Nilai) :-
    allowed(Jenis, Daftar),
    memberchk(Nilai, Daftar).
