import { LangkahKegiatan, LangkahPertanyaan, LangkahSkala } from "./steps";

/** The three input steps; the fourth step of the check is the result. */
export const LANGKAH_INPUT = [
  {
    judul: "Kegiatan usaha apa yang Anda jalankan?",
    intro: "Pilih kode KBLI dari daftar. Anda bisa menambahkan hingga lima kegiatan.",
    Isi: LangkahKegiatan,
  },
  {
    judul: "Seberapa besar usaha Anda?",
    intro: "Modal dan hasil penjualan menentukan skala usaha. Boleh dikosongkan jika belum tahu.",
    Isi: LangkahSkala,
  },
  {
    judul: "Beberapa pertanyaan singkat",
    intro:
      "Jawab yang Anda ketahui. Pilih “Belum tahu” jika ragu; hasilnya akan memberi tahu apa yang perlu dilengkapi.",
    Isi: LangkahPertanyaan,
  },
] as const;
