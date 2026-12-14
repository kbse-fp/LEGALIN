/* Short wording for the yes/no questions. The full question and its
   explanation come from kb/domain/ui.pl (GET /api/pertanyaan) and stay one
   tap away under "Selengkapnya". This is interface copy, not a regulation
   value; a question without an entry here shows the knowledge-base text. */

import type { Pertanyaan } from "../../api/types";

interface Singkat {
  label: string;
  hint: string;
}

const SINGKAT: Record<string, Singkat> = {
  gedung_bersama_berizin: {
    label: "Apakah usaha Anda berada di gedung bersama yang sudah berizin?",
    hint: "Misalnya kios di mal, food court, atau ruko dalam kompleks yang dikelola satu pengelola.",
  },
  menjual_minuman_beralkohol: {
    label: "Apakah usaha Anda menjual minuman beralkohol?",
    hint: "Termasuk bir atau minuman beralkohol lain yang diminum di tempat.",
  },
  diproduksi_industri_rumah_tangga: {
    label: "Apakah produk Anda dibuat di rumah lalu dijual dalam kemasan eceran?",
    hint: "Misalnya roti atau kue kering berlabel. Jawab Tidak untuk pangan siap saji atau yang tahan kurang dari 7 hari.",
  },
  produk_wajib_halal: {
    label: "Apakah produk Anda termasuk yang wajib bersertifikat halal?",
    hint: "Makanan dan minuman pada umumnya termasuk.",
  },
};

export interface PertanyaanTampil {
  atribut: string;
  label: string;
  hint: string;
  /** The knowledge-base question and explanation, for "Selengkapnya". */
  detail: string;
}

export function tampilkanPertanyaan(p: Pertanyaan): PertanyaanTampil {
  const s = SINGKAT[p.atribut];
  return s
    ? { atribut: p.atribut, label: s.label, hint: s.hint, detail: `${p.teks} ${p.penjelasan}` }
    : { atribut: p.atribut, label: p.teks, hint: p.penjelasan, detail: "" };
}

/** Short label for a missing-information attribute, for the results. */
export function labelAtribut(atribut: string, daftar: Pertanyaan[]): string {
  if (atribut === "skala") return "Modal usaha";
  if (atribut === "skala_kemudahan") return "Hasil penjualan tahunan";
  if (atribut === "kegiatan") return "Kegiatan usaha (KBLI)";
  if (atribut === "pilih_kbli") return "Kode KBLI yang paling sesuai";
  const p = daftar.find((x) => x.atribut === atribut);
  return p ? tampilkanPertanyaan(p).label : atribut;
}
