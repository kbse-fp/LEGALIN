import type { ProfilForm } from "./profileState";

export interface PresetPeriksa {
  id: string;
  label: string;
  ringkas: string;
  profil: ProfilForm;
  /** When true, runs evaluation right away; false opens Step 1 (e.g. split KBLI choice). */
  langsungPeriksa: boolean;
}

export interface PresetBandingkan {
  id: string;
  label: string;
  ringkas: string;
  sebelum: ProfilForm;
  sesudah: ProfilForm;
}

export const PRESET_PERIKSA: PresetPeriksa[] = [
  {
    id: "warung-lengkap",
    label: "Warung 56102 (Lengkap)",
    ringkas: "Modal Rp200 jt · omzet Rp600 jt · gedung sendiri",
    langsungPeriksa: true,
    profil: {
      kegiatan: [{ versi: "kbli2020", kode: "56102" }],
      pilihan_kbli: {},
      modal: 200_000_000,
      omzet: 600_000_000,
      jawaban: { gedung_bersama_berizin: "tidak", produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    },
  },
  {
    id: "warung-kurang",
    label: "Warung (Data Kurang)",
    ringkas: "Pertanyaan gedung bersama belum dijawab",
    langsungPeriksa: true,
    profil: {
      kegiatan: [{ versi: "kbli2020", kode: "56102" }],
      pilihan_kbli: {},
      modal: 200_000_000,
      omzet: 600_000_000,
      jawaban: { gedung_bersama_berizin: null, produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    },
  },
  {
    id: "kbli2025-pecah",
    label: "KBLI 2025 Pecah (56101)",
    ringkas: "Menampilkan pertanyaan padanan KBLI 2020",
    langsungPeriksa: false,
    profil: {
      kegiatan: [{ versi: "kbli2025", kode: "56101" }],
      pilihan_kbli: {},
      modal: 200_000_000,
      omzet: 600_000_000,
      jawaban: { gedung_bersama_berizin: "tidak", produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    },
  },
  {
    id: "industri-mikro",
    label: "Industri Mikro (10710)",
    ringkas: "Kombinasi tak tercantum di Lampiran I.F",
    langsungPeriksa: true,
    profil: {
      kegiatan: [{ versi: "kbli2020", kode: "10710" }],
      pilihan_kbli: {},
      modal: 500_000_000,
      omzet: 800_000_000,
      jawaban: { produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    },
  },
];

export const PRESET_BANDINGKAN: PresetBandingkan[] = [
  {
    id: "skala-restoran",
    label: "Restoran 56101: Mikro → Kecil",
    ringkas: "Modal Rp800 jt → Rp3 M: memicu Sertifikat Standar terverifikasi dan SLHS.",
    sebelum: {
      kegiatan: [{ versi: "kbli2020", kode: "56101" }],
      pilihan_kbli: {},
      modal: 800_000_000,
      omzet: 1_500_000_000,
      jawaban: { gedung_bersama_berizin: "tidak", produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    },
    sesudah: {
      kegiatan: [{ versi: "kbli2020", kode: "56101" }],
      pilihan_kbli: {},
      modal: 3_000_000_000,
      omzet: 1_500_000_000,
      jawaban: { gedung_bersama_berizin: "tidak", produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    },
  },
  {
    id: "halal-warung-2028",
    label: "Halal Warung 56102: Nov 2026 → Okt 2028",
    ringkas: "Perubahan tanggal pemeriksaan ke 18 Okt 2028 memicu kewajiban Sertifikat Halal UMK.",
    sebelum: {
      kegiatan: [{ versi: "kbli2020", kode: "56102" }],
      pilihan_kbli: {},
      modal: 200_000_000,
      omzet: 600_000_000,
      jawaban: { gedung_bersama_berizin: "tidak", produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    },
    sesudah: {
      kegiatan: [{ versi: "kbli2020", kode: "56102" }],
      pilihan_kbli: {},
      modal: 200_000_000,
      omzet: 600_000_000,
      jawaban: { gedung_bersama_berizin: "tidak", produk_wajib_halal: "ya" },
      tanggal_periksa: "2028-10-18",
    },
  },
];
