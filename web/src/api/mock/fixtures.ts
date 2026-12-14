/* Example data for mock mode (VITE_API_MOCK=1) and for component tests.

   - KBLI codes, titles, and question texts are copied from kb/domain/kbli.pl,
     kb/domain/konversi.pl, and kb/domain/ui.pl.
   - The evaluation result is the example in docs/API.md (a micro warung makan
     checked on 30 November 2026), completed to all fifteen documents with the
     counts that example states in `ringkasan` (3 wajib, 8 tidak wajib, 4 belum).
   This is example data for building the UI. It is not a legal answer. */

import type { HasilDokumen, HasilEvaluasi, KbliItem, Pertanyaan, Sumber } from "../types";

const s = (id: string, dokumen: string, pasal: string): Sumber => ({ id, dokumen, pasal });

const PP7_35_3 = s("pp7_ps35_3", "PP 7/2021", "Pasal 35 ayat (3)");
const PP7_35_5 = s("pp7_ps35_5", "PP 7/2021", "Pasal 35 ayat (5)");
const LAMP_IL_14 = s("lamp_IL_14", "PP 28/2025", "Lampiran I.L No. 14");
const PP28_131_1 = s("pp28_ps131_1", "PP 28/2025", "Pasal 131 ayat (1)");
const PP28_131_2 = s("pp28_ps131_2", "PP 28/2025", "Pasal 131 ayat (2)");
const PP28_13 = s("pp28_ps13", "PP 28/2025", "Pasal 12 dan 13");
const PP42_160 = s("pp42_ps160_perubahan_2026", "PP 42/2024 sebagaimana diubah", "Pasal 160");

export const KBLI_FIXTURE: KbliItem[] = [
  {
    versi: "kbli2025",
    kode: "56101",
    judul: "Aktivitas Penyediaan Makanan di Bangunan Tetap",
    kelompok: "penyediaan_makanan",
    pola: "pecah",
    padanan: [
      { kode: "56101", judul: "Restoran" },
      { kode: "56102", judul: "Warung/Rumah Makan" },
      { kode: "56109", judul: "Restoran dan Penyediaan Makanan Keliling lainnya" },
    ],
  },
  {
    versi: "kbli2025",
    kode: "56102",
    judul: "Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap",
    kelompok: "penyediaan_makanan",
    pola: "pecah",
    padanan: [
      { kode: "56103", judul: "Kedai Makanan" },
      { kode: "56104", judul: "Penyediaan Makanan Keliling/Tempat Tidak Tetap" },
      { kode: "56109", judul: "Restoran dan Penyediaan Makanan Keliling lainnya" },
    ],
  },
  {
    versi: "kbli2025",
    kode: "56303",
    judul: "Aktivitas Rumah Minum/Kafe",
    kelompok: "penyediaan_minuman",
    pola: "satu_satu",
    padanan: [{ kode: "56303", judul: "Rumah Minum/Kafe" }],
  },
  {
    versi: "kbli2025",
    kode: "10710",
    judul: "Industri Produk Bakeri",
    kelompok: "industri_pangan_olahan",
    pola: "satu_satu",
    padanan: [{ kode: "10710", judul: "Industri Produk Roti dan Kue" }],
  },
  {
    versi: "kbli2020",
    kode: "56102",
    judul: "Warung/Rumah Makan",
    kelompok: "penyediaan_makanan",
    pola: null,
    padanan: [],
  },
  {
    versi: "kbli2020",
    kode: "56303",
    judul: "Rumah Minum/Kafe",
    kelompok: "penyediaan_minuman",
    pola: null,
    padanan: [],
  },
  {
    versi: "kbli2020",
    kode: "10710",
    judul: "Industri Produk Roti dan Kue",
    kelompok: "industri_pangan_olahan",
    pola: null,
    padanan: [],
  },
];

export const PERTANYAAN_FIXTURE: Pertanyaan[] = [
  {
    atribut: "gedung_bersama_berizin",
    teks: "Apakah usaha berada di gedung atau kompleks perdagangan/jasa yang dipakai bersama (misalnya mal, food court, atau ruko dalam kompleks) dan pengelolanya sudah memiliki KKPR, persetujuan lingkungan, PBG, dan/atau SLF?",
    penjelasan:
      "Menurut Pasal 13 PP 28/2025, usaha perdagangan/jasa di gedung bersama yang pengelolanya sudah memiliki persyaratan dasar tidak perlu mengurus persyaratan dasar sendiri.",
  },
  {
    atribut: "menjual_minuman_beralkohol",
    teks: "Apakah usaha menjual minuman beralkohol?",
    penjelasan: "Penjualan langsung minuman beralkohol memerlukan izin tambahan.",
  },
  {
    atribut: "diproduksi_industri_rumah_tangga",
    teks: "Apakah produk pangan olahan dibuat oleh industri rumah tangga (tempat usaha di tempat tinggal) untuk dijual dalam kemasan eceran, dan bukan pangan siap saji atau pangan yang umur simpannya kurang dari 7 hari?",
    penjelasan:
      'Menurut Pasal 3 Peraturan BPOM 4/2024, pangan olahan tertentu produksi industri rumah tangga yang dijual dalam kemasan eceran wajib memiliki SPP-IRT. Pangan dengan umur simpan kurang dari 7 hari, pangan siap saji, dan pangan yang belum diolah dikecualikan, sehingga jawab "Tidak" untuk produk seperti itu.',
  },
  {
    atribut: "produk_wajib_halal",
    teks: "Apakah produk yang dijual termasuk produk yang wajib bersertifikat halal?",
    penjelasan:
      "Makanan, minuman, dan jasa penyajiannya wajib bersertifikat halal sesuai jadwal penahapan dalam PP 42/2024 sebagaimana diubah dengan PP 40/2026.",
  },
];

const tidakAdaPemicu = (
  id: string,
  nama: string,
  kategori: HasilDokumen["kategori"],
): HasilDokumen => ({
  id,
  nama,
  kategori,
  status: "tidak_wajib",
  alasan: [{ jenis: "tidak_ada_aturan_pemicu", kegiatan: null, langkah: [] }],
  info_kurang: [],
  catatan: [],
});

const persyaratanDasar = (id: string, nama: string): HasilDokumen => ({
  id,
  nama,
  kategori: "persyaratan_dasar",
  status: "belum_dapat_ditentukan",
  alasan: [],
  info_kurang: [
    {
      atribut: "gedung_bersama_berizin",
      teks: PERTANYAAN_FIXTURE[0]!.teks,
      sumber: PP28_13,
    },
  ],
  catatan: [],
});

const viaRisiko = (dokumen: string, penutup: Sumber) => ({
  jenis: "via_risiko",
  kegiatan: "56102",
  langkah: [
    { teks: "Skala usaha mikro", sumber: PP7_35_3 },
    {
      teks: "Tingkat risiko menengah rendah untuk KBLI 56102 skala mikro",
      sumber: LAMP_IL_14,
    },
    { teks: `Risiko menengah rendah mewajibkan ${dokumen}`, sumber: penutup },
  ],
});

export const EVALUASI_FIXTURE: HasilEvaluasi = {
  tanggal_periksa: "2026-11-30",
  skala: {
    usaha: {
      nilai: "mikro",
      dasar: "modal",
      teks: "Modal Rp200.000.000 tidak lebih dari Rp1.000.000.000",
      sumber: PP7_35_3,
    },
    kemudahan: {
      nilai: "mikro",
      dasar: "omzet",
      teks: "Hasil penjualan tahunan Rp600.000.000 tidak lebih dari Rp2.000.000.000",
      sumber: PP7_35_5,
    },
  },
  kegiatan: [
    {
      versi_input: "kbli2020",
      kode_input: "56102",
      kode_lampiran: "56102",
      judul: "Warung/Rumah Makan",
      status: "tercantum",
      risiko: "menengah_rendah",
      sumber: LAMP_IL_14,
      mulai_operasi: "Setelah NIB terbit dan pernyataan mandiri disampaikan melalui OSS",
    },
  ],
  dokumen: [
    {
      id: "nib",
      nama: "Nomor Induk Berusaha (NIB)",
      kategori: "pb_berbasis_risiko",
      status: "wajib",
      alasan: [viaRisiko("NIB", PP28_131_1)],
      info_kurang: [],
      catatan: [],
    },
    {
      id: "sertifikat_standar_pernyataan_mandiri",
      nama: "Sertifikat Standar (pernyataan mandiri)",
      kategori: "pb_berbasis_risiko",
      status: "wajib",
      alasan: [viaRisiko("Sertifikat Standar dengan pernyataan mandiri", PP28_131_2)],
      info_kurang: [],
      catatan: [],
    },
    tidakAdaPemicu(
      "sertifikat_standar_terverifikasi",
      "Sertifikat Standar (terverifikasi)",
      "pb_berbasis_risiko",
    ),
    tidakAdaPemicu("izin", "Izin", "pb_berbasis_risiko"),
    persyaratanDasar("kkpr", "Kesesuaian Kegiatan Pemanfaatan Ruang (KKPR)"),
    persyaratanDasar("persetujuan_lingkungan", "Persetujuan Lingkungan"),
    persyaratanDasar("pbg", "Persetujuan Bangunan Gedung (PBG)"),
    persyaratanDasar("slf", "Sertifikat Laik Fungsi (SLF)"),
    {
      id: "hsp",
      nama: "Label Higiene Sanitasi Pangan (HSP)",
      kategori: "pb_umku",
      status: "wajib",
      alasan: [
        {
          jenis: "pb_umku",
          kegiatan: "56102",
          langkah: [{ teks: "KBLI 56102 skala mikro memerlukan Label HSP", sumber: LAMP_IL_14 }],
        },
      ],
      info_kurang: [],
      catatan: [],
    },
    tidakAdaPemicu("slhs", "Sertifikat Laik Higiene Sanitasi (SLHS)", "pb_umku"),
    tidakAdaPemicu(
      "spp_irt",
      "Sertifikat Produksi Pangan Industri Rumah Tangga (SPP-IRT)",
      "pb_umku",
    ),
    tidakAdaPemicu(
      "skpl",
      "Surat Keterangan Penjualan Langsung Minuman Beralkohol (SKPL)",
      "pb_umku",
    ),
    tidakAdaPemicu("nkv", "Sertifikasi Nomor Kontrol Veteriner (NKV)", "pb_umku"),
    tidakAdaPemicu("pb_umku_pangan_olahan", "PB UMKU pangan olahan lainnya", "pb_umku"),
    {
      id: "sertifikat_halal",
      nama: "Sertifikat Halal",
      kategori: "halal",
      status: "tidak_wajib",
      alasan: [
        {
          jenis: "belum_berlaku",
          kegiatan: null,
          langkah: [
            { teks: "Skala mikro menurut hasil penjualan tahunan", sumber: PP7_35_5 },
            {
              teks: "Masa penahapan wajib halal untuk usaha mikro dan kecil berakhir 17 Oktober 2028",
              sumber: PP42_160,
            },
          ],
        },
      ],
      info_kurang: [],
      catatan: ["Kewajiban berlaku mulai 18 Oktober 2028."],
    },
  ],
  ringkasan: { wajib: 3, tidak_wajib: 8, belum_dapat_ditentukan: 4 },
};
