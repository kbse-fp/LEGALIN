import { useReducer, useState } from "react";
import { api } from "../api/client";
import type { ApiError } from "../api/errors";
import type { HasilEvaluasi } from "../api/types";
import {
  keRequest,
  LANGKAH_INPUT,
  profilAwal,
  profilReducer,
  validasiProfil,
  type KesalahanField,
  type ProfilForm,
} from "../features/profile";
import { useRequest } from "./useRequest";

/** Index of the result step: one past the last input step. */
export const LANGKAH_HASIL = LANGKAH_INPUT.length;

/** Which input step holds an API error field, so the check can return to it. */
export function langkahUntukField(field: string | null): number {
  if (!field) return LANGKAH_HASIL - 1;
  if (field.startsWith("kegiatan") || field.startsWith("pilihan_kbli")) return 0;
  if (field === "modal" || field === "omzet") return 1;
  return 2;
}

/**
 * State of the check: the profile, the current step, and the result. Held by
 * App so it survives moving between pages.
 */
export function usePemeriksaan() {
  const [profil, dispatch] = useReducer(profilReducer, undefined, () => profilAwal());
  const [kesalahanLokal, setKesalahanLokal] = useState<KesalahanField>({});
  const [langkah, setLangkah] = useState(0);
  const evaluasi = useRequest(api.evaluasi);
  const { state } = evaluasi;

  const apiError: ApiError | null = state.status === "gagal" ? state.error : null;
  const kesalahan: KesalahanField = {
    ...kesalahanLokal,
    ...(apiError?.field ? { [apiError.field]: apiError.pesan } : {}),
  };
  const hasil: HasilEvaluasi | null =
    state.status === "siap" ? state.data : state.status === "kosong" ? null : state.sebelumnya;

  /** Step 1 needs at least one activity; the other steps may be left unknown. */
  function bolehLanjut(l: number): boolean {
    if (l !== 0) return true;
    const k = validasiProfil(profil);
    setKesalahanLokal(k);
    return !k.kegiatan;
  }

  /** Runs the check for a specific profile (used by current form and one-click demo presets). */
  async function periksaDengan(profilTarget: ProfilForm): Promise<boolean> {
    setKesalahanLokal({});
    const akhir = await evaluasi.jalankan(keRequest(profilTarget));
    if (akhir?.status === "siap") {
      setLangkah(LANGKAH_HASIL);
      return true;
    }
    if (akhir?.status === "gagal") setLangkah(langkahUntukField(akhir.error.field));
    return false;
  }

  /** Runs the check for the current profile. Resolves to true when the result is in. */
  async function periksa(): Promise<boolean> {
    return periksaDengan(profil);
  }

  /** Replaces the current profile and jumps to a specific step (e.g. demo preset or reset). */
  function muatProfil(profilBaru: ProfilForm, keLangkah = 0) {
    dispatch({ type: "ganti", profil: profilBaru });
    setKesalahanLokal({});
    setLangkah(keLangkah);
  }

  return {
    profil,
    dispatch,
    langkah,
    setLangkah,
    kesalahan,
    apiError,
    hasil,
    sedangMemuat: state.status === "memuat",
    bolehLanjut,
    periksa,
    periksaDengan,
    muatProfil,
  };
}

export type Pemeriksaan = ReturnType<typeof usePemeriksaan>;
