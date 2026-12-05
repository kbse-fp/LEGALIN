/* Types that mirror docs/API.md. When the API contract changes, change
   API.md, server/, and this file together (CLAUDE.md, section 4).
   Field names follow the API exactly (Indonesian snake_case). */

// ---------------------------------------------------------------- values

/** Status of one document (API.md: `dokumen[].status`). */
export type Status = "wajib" | "tidak_wajib" | "belum_dapat_ditentukan";
export type Skala = "mikro" | "kecil" | "menengah" | "besar";
export type Risiko = "rendah" | "menengah_rendah" | "menengah_tinggi" | "tinggi";
export type VersiKbli = "kbli2020" | "kbli2025";
export type Kategori = "pb_berbasis_risiko" | "persyaratan_dasar" | "pb_umku" | "halal";
/** Answer to a yes/no question; `null` means "Belum tahu". */
export type YaTidak = "ya" | "tidak" | null;

export const STATUS_URUTAN: readonly Status[] = ["wajib", "belum_dapat_ditentukan", "tidak_wajib"];
export const KATEGORI_URUTAN: readonly Kategori[] = [
  "pb_berbasis_risiko",
  "persyaratan_dasar",
  "pb_umku",
  "halal",
];

// ------------------------------------------------------- reference data

export interface Sumber {
  id: string;
  dokumen: string;
  pasal: string;
}

/** GET /api/sumber/{id}: a reference with its register details. */
export interface SumberDetail extends Sumber {
  url: string | null;
  diakses: string | null;
}

export interface Padanan {
  kode: string;
  judul: string;
}

/** One row of GET /api/kbli. */
export interface KbliItem {
  versi: VersiKbli;
  kode: string;
  judul: string;
  kelompok: string;
  /** `null` for KBLI 2020 codes, which are used in Lampiran I as is. */
  pola: "satu_satu" | "pecah" | null;
  padanan: Padanan[];
}

/** One row of GET /api/pertanyaan. */
export interface Pertanyaan {
  atribut: string;
  teks: string;
  penjelasan: string;
}

export interface Health {
  status: "ok";
  versi_kb: string | null;
  jumlah_fakta: number;
  /** "aktif" when the rules are loaded, "stub" when the server returns example data. */
  mode_aturan: "aktif" | "stub";
}

// --------------------------------------------------------------- request

export interface KegiatanInput {
  versi: VersiKbli;
  kode: string;
}

/** Body of POST /api/evaluasi, and each side of POST /api/bandingkan. */
export interface ProfilUsaha {
  kegiatan: KegiatanInput[];
  pilihan_kbli?: Record<string, string>;
  modal?: number | null;
  omzet?: number | null;
  jawaban?: Record<string, YaTidak>;
  tanggal_periksa?: string;
}

// -------------------------------------------------------------- response

export interface Langkah {
  teks: string;
  sumber: Sumber;
}

export interface Alasan {
  jenis: string;
  kegiatan: string | null;
  langkah: Langkah[];
}

export interface InfoKurang {
  atribut: string;
  teks: string;
  /** The article that makes this information matter, when there is one. */
  sumber: Sumber | null;
}

export interface HasilDokumen {
  id: string;
  nama: string;
  kategori: Kategori;
  status: Status;
  alasan: Alasan[];
  info_kurang: InfoKurang[];
  catatan: string[];
}

export interface SkalaInfo {
  nilai: Skala;
  dasar: "modal" | "omzet";
  teks: string;
  sumber: Sumber;
}

export interface HasilKegiatan {
  versi_input: VersiKbli;
  kode_input: string;
  kode_lampiran: string | null;
  judul: string;
  status: "tercantum" | "tidak_tercantum" | "perlu_pilihan" | "skala_belum_diketahui";
  risiko: Risiko | null;
  sumber: Sumber | null;
  mulai_operasi: string | null;
}

/** Response of POST /api/evaluasi. */
export interface HasilEvaluasi {
  tanggal_periksa: string;
  skala: { usaha: SkalaInfo | null; kemudahan: SkalaInfo | null };
  kegiatan: HasilKegiatan[];
  dokumen: HasilDokumen[];
  ringkasan: Record<Status, number>;
}

export interface Perubahan {
  dokumen: string;
  nama: string;
  dari: Status;
  ke: Status;
  penyebab: string;
}

/** Response of POST /api/bandingkan. */
export interface HasilBandingkan {
  sebelum: HasilEvaluasi;
  sesudah: HasilEvaluasi;
  perubahan: Perubahan[];
}

// ----------------------------------------------------------------- error

export interface ApiErrorBody {
  error: { kode: string; pesan: string; field: string | null };
}
