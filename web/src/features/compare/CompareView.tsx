import { GitCompareArrows } from "lucide-react";
import { useEffect, useReducer, useRef, useState } from "react";
import { api } from "../../api/client";
import { Button } from "../../components";
import { useRequest } from "../../hooks/useRequest";
import {
  keRequest,
  PRESET_BANDINGKAN,
  profilReducer,
  ProfileForm,
  validasiProfil,
  type KesalahanField,
  type PresetBandingkan,
  type ProfilAction,
  type ProfilForm,
  type Referensi,
} from "../profile";
import { ResultsView } from "../results";
import { ChangeList } from "./ChangeList";
import styles from "./CompareView.module.css";

export interface CompareViewProps {
  referensi: Referensi;
  /** The profile from the main page; both sides start as a copy of it. */
  profilAwal: ProfilForm;
}

type Sisi = "sebelum" | "sesudah";

/** Splits an API error field such as "sesudah.modal" into its side and field. */
function bagiField(field: string | null): [Sisi | null, string | null] {
  const m = field ? /^(sebelum|sesudah)\.(.+)$/.exec(field) : null;
  return m ? [m[1] as Sisi, m[2]!] : [null, field];
}

function gulirKeHasil(el: HTMLElement | null) {
  const halus = !window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
  el?.scrollIntoView?.({ behavior: halus ? "smooth" : "auto", block: "start" });
}

/**
 * What-if comparison (docs/DESIGN_SYSTEM.md, "Compare view"): two profiles side
 * by side, one-click demo presets, the documents whose status changed, then both results.
 */
export function CompareView({ referensi, profilAwal }: CompareViewProps) {
  const [sebelum, dispatchSebelum] = useReducer(profilReducer, profilAwal);
  const [sesudah, dispatchSesudah] = useReducer(profilReducer, profilAwal);
  const [presetAktifId, setPresetAktifId] = useState<string | null>(null);
  const [kesalahanLokal, setKesalahanLokal] = useState<Record<Sisi, KesalahanField>>({
    sebelum: {},
    sesudah: {},
  });
  const hasilRef = useRef<HTMLDivElement>(null);
  const harusGulirRef = useRef(false);
  const bandingkan = useRequest(api.bandingkan);
  const { state } = bandingkan;

  useEffect(() => {
    if (state.status === "siap" && harusGulirRef.current) {
      harusGulirRef.current = false;
      gulirKeHasil(hasilRef.current);
    }
  }, [state.status]);

  function dispatchSisi(sisi: Sisi) {
    return (action: ProfilAction) => {
      setPresetAktifId(null);
      if (sisi === "sebelum") dispatchSebelum(action);
      else dispatchSesudah(action);
    };
  }

  function jalankan() {
    const k = { sebelum: validasiProfil(sebelum), sesudah: validasiProfil(sesudah) };
    setKesalahanLokal(k);
    if (Object.keys(k.sebelum).length + Object.keys(k.sesudah).length > 0) return;
    harusGulirRef.current = true;
    void bandingkan.jalankan(keRequest(sebelum), keRequest(sesudah));
  }

  function pakaiPreset(preset: PresetBandingkan) {
    setPresetAktifId(preset.id);
    dispatchSebelum({ type: "ganti", profil: preset.sebelum });
    dispatchSesudah({ type: "ganti", profil: preset.sesudah });
    setKesalahanLokal({ sebelum: {}, sesudah: {} });
    harusGulirRef.current = true;
    void bandingkan.jalankan(keRequest(preset.sebelum), keRequest(preset.sesudah));
  }

  const apiError = state.status === "gagal" ? state.error : null;
  const [sisiError, fieldError] = bagiField(apiError?.field ?? null);
  const kesalahan = (sisi: Sisi): KesalahanField => ({
    ...kesalahanLokal[sisi],
    ...(sisiError === sisi && fieldError ? { [fieldError]: apiError!.pesan } : {}),
  });
  const hasil =
    state.status === "siap" ? state.data : state.status === "kosong" ? null : state.sebelumnya;
  const presetAktif = PRESET_BANDINGKAN.find((x) => x.id === presetAktifId) ?? null;

  return (
    <div className={styles.wadah}>
      {referensi.status === "siap" && (
        <div className={styles.demoBar} role="region" aria-label="Skenario perbandingan">
          <div className={styles.demoBaris}>
            <span className={styles.demoLabel}>Skenario perbandingan:</span>
            <div className={styles.demoDaftar}>
              {PRESET_BANDINGKAN.map((preset) => (
                <button
                  key={preset.id}
                  type="button"
                  className={styles.demoChip}
                  aria-pressed={presetAktifId === preset.id}
                  disabled={state.status === "memuat"}
                  onClick={() => pakaiPreset(preset)}
                >
                  {preset.label}
                </button>
              ))}
            </div>
          </div>
          {presetAktif && <p className={styles.demoInfo}>{presetAktif.ringkas}</p>}
        </div>
      )}

      <div className={styles.dua}>
        {(["sebelum", "sesudah"] as const).map((sisi) => (
          <div key={sisi} className={styles.panel}>
            <ProfileForm
              idPrefix={sisi}
              judul={sisi === "sebelum" ? "Sebelum" : "Sesudah"}
              profil={sisi === "sebelum" ? sebelum : sesudah}
              dispatch={dispatchSisi(sisi)}
              referensi={referensi}
              kesalahan={kesalahan(sisi)}
            />
          </div>
        ))}
      </div>

      <div className={styles.aksi}>
        {apiError && !sisiError && <p className={styles.error}>{apiError.pesan}</p>}
        {apiError && sisiError && (
          <p className={styles.error}>
            Periksa profil “{sisiError === "sebelum" ? "Sebelum" : "Sesudah"}”: {apiError.pesan}
          </p>
        )}
        <Button
          onClick={jalankan}
          disabled={state.status === "memuat" || referensi.status !== "siap"}
        >
          <GitCompareArrows size={18} aria-hidden="true" />
          {state.status === "memuat" ? "Membandingkan…" : "Bandingkan"}
        </Button>
        {!hasil && state.status !== "memuat" && (
          <p className={styles.kosongHasil}>
            Pilih skenario di atas atau ubah profil di sisi “Sesudah”, lalu tekan Bandingkan untuk
            melihat dokumen yang berubah status.
          </p>
        )}
      </div>

      {hasil && (
        <div ref={hasilRef} aria-live="polite" className={styles.hasil}>
          <section
            aria-labelledby="judul-perubahan"
            className={`${styles.bagian} ${styles.lembar}`}
          >
            <h2 id="judul-perubahan">Dokumen yang berubah status</h2>
            <ChangeList perubahan={hasil.perubahan} />
          </section>
          <div className={styles.dua}>
            <ResultsView hasil={hasil.sebelum} judul="Hasil sebelum" />
            <ResultsView hasil={hasil.sesudah} judul="Hasil sesudah" />
          </div>
        </div>
      )}
    </div>
  );
}
