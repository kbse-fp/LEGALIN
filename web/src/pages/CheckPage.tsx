import { GitCompareArrows, PencilLine, RotateCcw } from "lucide-react";
import { useRef, useState } from "react";
import { Button, ButtonLink, PageHeader, Stepper } from "../components";
import {
  LengkapiData,
  PRESET_PERIKSA,
  profilAwal,
  RingkasanProfil,
  Wizard,
  type PresetPeriksa,
  type ProfilAction,
  type Referensi,
} from "../features/profile";
import { kumpulkanInfoKurang, ResultsView } from "../features/results";
import { LANGKAH_HASIL, type Pemeriksaan } from "../hooks/usePemeriksaan";
import { hrefRute } from "../hooks/useRute";
import styles from "./CheckPage.module.css";

const ID_FORM = "profil";
const LABEL_LANGKAH = ["Kegiatan", "Skala usaha", "Pertanyaan", "Hasil"];

function gulirKe(el: HTMLElement | null) {
  const halus = !window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
  el?.scrollIntoView?.({ behavior: halus ? "smooth" : "auto", block: "start" });
}

export interface CheckPageProps {
  referensi: Referensi;
  pemeriksaan: Pemeriksaan;
}

/**
 * Pemeriksaan: step-by-step check with one-click demo presets so presenters
 * can jump between standard, incomplete-data, KBLI-2025, and unlisted cases.
 */
export function CheckPage({ referensi, pemeriksaan: p }: CheckPageProps) {
  const atasRef = useRef<HTMLDivElement>(null);
  const [presetAktifId, setPresetAktifId] = useState<string | null>(null);
  const diHasil = p.langkah >= LANGKAH_HASIL && p.hasil !== null;
  const presetAktif = PRESET_PERIKSA.find((x) => x.id === presetAktifId) ?? null;

  function dispatchDanLepasPreset(action: ProfilAction) {
    setPresetAktifId(null);
    p.dispatch(action);
  }

  function pindah(l: number) {
    p.setLangkah(l);
    gulirKe(atasRef.current);
  }

  async function periksa(gulir: boolean) {
    const ok = await p.periksa();
    if (ok && gulir) gulirKe(atasRef.current);
  }

  async function pakaiPreset(preset: PresetPeriksa) {
    setPresetAktifId(preset.id);
    p.muatProfil(preset.profil, 0);
    if (preset.langsungPeriksa) {
      const ok = await p.periksaDengan(preset.profil);
      if (ok) gulirKe(atasRef.current);
    } else {
      gulirKe(atasRef.current);
    }
  }

  function resetProfil() {
    setPresetAktifId(null);
    p.muatProfil(profilAwal(), 0);
  }

  return (
    <>
      <PageHeader
        remah={[{ label: "Beranda", href: hrefRute("beranda") }, { label: "Pemeriksaan" }]}
        title="Pemeriksaan kewajiban perizinan"
        lead="Empat langkah singkat. Data yang belum Anda ketahui boleh dikosongkan; hasilnya akan memberi tahu apa yang perlu dilengkapi."
      />

      <div ref={atasRef} className={styles.wadah}>
        {referensi.status === "siap" && (
          <div className={styles.demoBar} role="region" aria-label="Skenario demo">
            <div className={styles.demoBaris}>
              <span className={styles.demoLabel}>Skenario demo:</span>
              <div className={styles.demoDaftar}>
                {PRESET_PERIKSA.map((preset) => (
                  <button
                    key={preset.id}
                    type="button"
                    className={styles.demoChip}
                    aria-pressed={presetAktifId === preset.id}
                    disabled={p.sedangMemuat}
                    onClick={() => void pakaiPreset(preset)}
                  >
                    {preset.label}
                  </button>
                ))}
                {p.profil.kegiatan.length > 0 && (
                  <button
                    type="button"
                    className={styles.demoReset}
                    disabled={p.sedangMemuat}
                    onClick={resetProfil}
                  >
                    <RotateCcw size={14} aria-hidden="true" />
                    Reset
                  </button>
                )}
              </div>
            </div>
            {presetAktif && <p className={styles.demoInfo}>{presetAktif.ringkas}</p>}
          </div>
        )}

        <div className={styles.stepper}>
          <Stepper
            langkah={LABEL_LANGKAH}
            aktif={diHasil ? LANGKAH_HASIL : Math.min(p.langkah, LANGKAH_HASIL - 1)}
            onPilih={(i) => {
              if (i < p.langkah || (i < LANGKAH_HASIL && p.profil.kegiatan.length > 0)) {
                pindah(i);
              }
            }}
          />
        </div>

        {!diHasil ? (
          <div className={styles.dua}>
            <div className={styles.lembar}>
              <Wizard
                idPrefix={ID_FORM}
                langkah={Math.min(p.langkah, LANGKAH_HASIL - 1)}
                onLangkah={pindah}
                profil={p.profil}
                dispatch={dispatchDanLepasPreset}
                referensi={referensi}
                kesalahan={p.kesalahan}
                pesanError={p.apiError?.pesan}
                bolehLanjut={p.bolehLanjut}
                onPeriksa={() => void periksa(true)}
                sedangMemuat={p.sedangMemuat}
              />
            </div>
            {referensi.status === "siap" && (
              <div className={styles.samping}>
                <RingkasanProfil
                  profil={p.profil}
                  kbli={referensi.kbli}
                  pertanyaan={referensi.pertanyaan}
                  onUbah={pindah}
                />
              </div>
            )}
          </div>
        ) : (
          <div className={styles.hasil} aria-live="polite" aria-busy={p.sedangMemuat}>
            <ResultsView
              hasil={p.hasil!}
              aksi={
                <>
                  <Button variant="secondary" onClick={() => pindah(0)}>
                    <PencilLine size={18} aria-hidden="true" />
                    Ubah jawaban
                  </Button>
                  <ButtonLink variant="secondary" href={hrefRute("bandingkan")}>
                    <GitCompareArrows size={18} aria-hidden="true" />
                    Bandingkan
                  </ButtonLink>
                </>
              }
              lengkapi={
                referensi.status === "siap" && (
                  <LengkapiData
                    idPrefix={ID_FORM}
                    items={kumpulkanInfoKurang(p.hasil!)}
                    profil={p.profil}
                    dispatch={dispatchDanLepasPreset}
                    kbli={referensi.kbli}
                    pertanyaan={referensi.pertanyaan}
                    onPerbarui={() => void periksa(false)}
                    onUbahKegiatan={() => pindah(0)}
                    sedangMemuat={p.sedangMemuat}
                  />
                )
              }
            />
            <p className={styles.disclaimer}>
              LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau
              hubungi DPMPTSP setempat.
            </p>
          </div>
        )}
      </div>
    </>
  );
}
