import { GitCompareArrows, PencilLine } from "lucide-react";
import { useRef } from "react";
import { ButtonLink, Button, PageHeader, Stepper } from "../components";
import { LengkapiData, RingkasanProfil, Wizard, type Referensi } from "../features/profile";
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
 * Pemeriksaan: the step-by-step check. While answering, the current step sits
 * on a sheet with the answers summary beside it; the result takes the full width.
 */
export function CheckPage({ referensi, pemeriksaan: p }: CheckPageProps) {
  const atasRef = useRef<HTMLDivElement>(null);
  const diHasil = p.langkah >= LANGKAH_HASIL && p.hasil !== null;

  function pindah(l: number) {
    p.setLangkah(l);
    gulirKe(atasRef.current);
  }

  async function periksa(gulir: boolean) {
    const ok = await p.periksa();
    if (ok && gulir) gulirKe(atasRef.current);
  }

  return (
    <>
      <PageHeader
        remah={[{ label: "Beranda", href: hrefRute("beranda") }, { label: "Pemeriksaan" }]}
        title="Pemeriksaan kewajiban perizinan"
        lead="Empat langkah singkat. Data yang belum Anda ketahui boleh dikosongkan; hasilnya akan memberi tahu apa yang perlu dilengkapi."
      />

      <div ref={atasRef} className={styles.wadah}>
        <div className={styles.stepper}>
          <Stepper
            langkah={LABEL_LANGKAH}
            aktif={diHasil ? LANGKAH_HASIL : Math.min(p.langkah, LANGKAH_HASIL - 1)}
            onPilih={(i) => (i < p.langkah ? pindah(i) : undefined)}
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
                dispatch={p.dispatch}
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
                    dispatch={p.dispatch}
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
