/* Business profile form state. Plain functions with no React, so the rules
   are easy to test and the same reducer serves both forms on the compare page. */

import type { KbliItem, KegiatanInput, ProfilUsaha, VersiKbli, YaTidak } from "../../api/types";

/** API.md: `kegiatan` has 1 to 5 items. */
export const MAKS_KEGIATAN = 5;

export interface ProfilForm {
  kegiatan: KegiatanInput[];
  /** KBLI 2025 split code -> chosen Lampiran I code. */
  pilihan_kbli: Record<string, string>;
  modal: number | null;
  omzet: number | null;
  jawaban: Record<string, YaTidak>;
  /** YYYY-MM-DD */
  tanggal_periksa: string;
}

export type ProfilAction =
  | { type: "tambahKegiatan"; kegiatan: KegiatanInput }
  | { type: "hapusKegiatan"; versi: VersiKbli; kode: string }
  | { type: "pilihKbli"; kode2025: string; kodeLampiran: string }
  | { type: "setModal"; nilai: number | null }
  | { type: "setOmzet"; nilai: number | null }
  | { type: "setJawaban"; atribut: string; nilai: YaTidak }
  | { type: "setTanggal"; tanggal: string }
  | { type: "ganti"; profil: ProfilForm };

/** Today as YYYY-MM-DD in the user's own time zone. */
export function hariIni(sekarang: Date = new Date()): string {
  const y = sekarang.getFullYear();
  const m = String(sekarang.getMonth() + 1).padStart(2, "0");
  const d = String(sekarang.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

export function profilAwal(tanggal: string = hariIni()): ProfilForm {
  return {
    kegiatan: [],
    pilihan_kbli: {},
    modal: null,
    omzet: null,
    jawaban: {},
    tanggal_periksa: tanggal,
  };
}

const sama = (a: KegiatanInput, b: KegiatanInput) => a.versi === b.versi && a.kode === b.kode;

export function profilReducer(state: ProfilForm, action: ProfilAction): ProfilForm {
  switch (action.type) {
    case "tambahKegiatan":
      if (state.kegiatan.length >= MAKS_KEGIATAN) return state;
      if (state.kegiatan.some((k) => sama(k, action.kegiatan))) return state;
      return { ...state, kegiatan: [...state.kegiatan, action.kegiatan] };
    case "hapusKegiatan": {
      const kegiatan = state.kegiatan.filter((k) => !sama(k, action));
      const pilihan_kbli = { ...state.pilihan_kbli };
      if (action.versi === "kbli2025") delete pilihan_kbli[action.kode];
      return { ...state, kegiatan, pilihan_kbli };
    }
    case "pilihKbli":
      return {
        ...state,
        pilihan_kbli: { ...state.pilihan_kbli, [action.kode2025]: action.kodeLampiran },
      };
    case "setModal":
      return { ...state, modal: action.nilai };
    case "setOmzet":
      return { ...state, omzet: action.nilai };
    case "setJawaban":
      return { ...state, jawaban: { ...state.jawaban, [action.atribut]: action.nilai } };
    case "setTanggal":
      return { ...state, tanggal_periksa: action.tanggal };
    case "ganti":
      return action.profil;
  }
}

/** Builds the POST /api/evaluasi body. Unknown values stay null (API.md: null means unknown). */
export function keRequest(profil: ProfilForm): ProfilUsaha {
  const kode2025 = new Set(
    profil.kegiatan.filter((k) => k.versi === "kbli2025").map((k) => k.kode),
  );
  const pilihan_kbli = Object.fromEntries(
    Object.entries(profil.pilihan_kbli).filter(([kode]) => kode2025.has(kode)),
  );
  return {
    kegiatan: profil.kegiatan,
    pilihan_kbli,
    modal: profil.modal,
    omzet: profil.omzet,
    jawaban: profil.jawaban,
    tanggal_periksa: profil.tanggal_periksa,
  };
}

export type KesalahanProfil = Partial<Record<"kegiatan" | "tanggal_periksa", string>>;

/**
 * Client-side checks for fast feedback. The server checks everything again
 * (docs/ARCHITECTURE.md, "Validation"). Missing money values are not errors.
 */
export function validasiProfil(profil: ProfilForm): KesalahanProfil {
  const kesalahan: KesalahanProfil = {};
  if (profil.kegiatan.length === 0) {
    kesalahan.kegiatan = "Pilih minimal satu kegiatan usaha (KBLI).";
  }
  if (!/^\d{4}-\d{2}-\d{2}$/.test(profil.tanggal_periksa)) {
    kesalahan.tanggal_periksa = "Isi tanggal pemeriksaan.";
  }
  return kesalahan;
}

/** Looks up a code in the KBLI list from GET /api/kbli. */
export function cariKbli(daftar: KbliItem[], k: KegiatanInput): KbliItem | undefined {
  return daftar.find((item) => item.versi === k.versi && item.kode === k.kode);
}
