import { GitCompareArrows, PencilLine } from "lucide-react";
import { useReducer, useRef, useState } from "react";
import { api } from "./api/client";
import type { HasilEvaluasi } from "./api/types";
import { AppShell, Button, PageSection, Stepper, type NavItem } from "./components";
import { CompareView } from "./features/compare";
import { CaraKerja, DasarHukum, Intro } from "./features/intro";
import {
  keRequest,
  LANGKAH_INPUT,
  LengkapiData,
  profilAwal,
  profilReducer,
  useReferensi,
  validasiProfil,
  Wizard,
  type KesalahanField,
} from "./features/profile";
import { kumpulkanInfoKurang, ResultsView } from "./features/results";
import { useRequest } from "./hooks/useRequest";
import styles from "./App.module.css";

const ID_FORM = "profil";
const LABEL_LANGKAH = ["Kegiatan", "Skala usaha", "Pertanyaan", "Hasil"];
const LANGKAH_HASIL = LANGKAH_INPUT.length;

/** Which input step holds an API error field, so the wizard can return to it. */
function langkahUntukField(field: string | null): number {
  if (!field) return LANGKAH_HASIL - 1;
  if (field.startsWith("kegiatan") || field.startsWith("pilihan_kbli")) return 0;
  if (field === "modal" || field === "omzet") return 1;
  return 2;
}

function gulirKe(el: HTMLElement | null) {
  const halus = !window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
  el?.scrollIntoView?.({ behavior: halus ? "smooth" : "auto", block: "start" });
}

/**
 * Root component: holds the profile, the current step, and the result, and
 * lays out the page (docs/ARCHITECTURE.md, "Frontend modules").
 */
export function App() {
  const referensi = useReferensi();
  const [profil, dispatch] = useReducer(profilReducer, undefined, () => profilAwal());
  const [kesalahanLokal, setKesalahanLokal] = useState<KesalahanField>({});
  const [langkah, setLangkah] = useState(0);
  const [tampilan, setTampilan] = useState<"periksa" | "bandingkan">("periksa");
  const evaluasi = useRequest(api.evaluasi);
  const { state } = evaluasi;
  const pemeriksaanRef = useRef<HTMLDivElement>(null);

  const apiError = state.status === "gagal" ? state.error : null;
  const kesalahan: KesalahanField = {
    ...kesalahanLokal,
    ...(apiError?.field ? { [apiError.field]: apiError.pesan } : {}),
  };
  const hasil: HasilEvaluasi | null =
    state.status === "siap" ? state.data : state.status === "kosong" ? null : state.sebelumnya;

  function bolehLanjut(l: number): boolean {
    if (l !== 0) return true;
    const k = validasiProfil(profil);
    setKesalahanLokal(k);
    return !k.kegiatan;
  }

  async function periksa(gulir: boolean) {
    const akhir = await evaluasi.jalankan(keRequest(profil));
    if (akhir?.status === "siap") {
      setLangkah(LANGKAH_HASIL);
      if (gulir) gulirKe(pemeriksaanRef.current);
    } else if (akhir?.status === "gagal") {
      setLangkah(langkahUntukField(akhir.error.field));
    }
  }

  function pindahLangkah(l: number) {
    setLangkah(l);
    gulirKe(pemeriksaanRef.current);
  }

  const nav: NavItem[] = [
    {
      label: "Pemeriksaan",
      active: tampilan === "periksa",
      onSelect: () => setTampilan("periksa"),
    },
    {
      label: "Bandingkan profil",
      active: tampilan === "bandingkan",
      onSelect: () => setTampilan("bandingkan"),
    },
  ];

  if (tampilan === "bandingkan") {
    return (
      <AppShell nav={nav}>
        <CompareView referensi={referensi} profilAwal={profil} />
      </AppShell>
    );
  }

  return (
    <AppShell
      nav={nav}
      hero={
        <Intro
          onMulai={() => gulirKe(pemeriksaanRef.current)}
          onBandingkan={() => setTampilan("bandingkan")}
        />
      }
    >
      <PageSection
        id="cara-kerja"
        eyebrow="CARA KERJA"
        title="Tiga langkah menuju kepastian"
        tone="paper"
      >
        <CaraKerja />
      </PageSection>

      <div ref={pemeriksaanRef} className={styles.jangkar}>
        <PageSection
          id="pemeriksaan"
          eyebrow="PEMERIKSAAN"
          title="Periksa usaha Anda"
          intro="Isi sesuai yang Anda ketahui. Data yang belum lengkap tidak menghalangi pemeriksaan."
          width="reading"
        >
          <Stepper
            langkah={LABEL_LANGKAH}
            aktif={langkah}
            onPilih={(i) => (i < langkah ? pindahLangkah(i) : undefined)}
          />

          {langkah < LANGKAH_HASIL || !hasil ? (
            <div className={styles.lembar}>
              <Wizard
                idPrefix={ID_FORM}
                langkah={Math.min(langkah, LANGKAH_HASIL - 1)}
                onLangkah={pindahLangkah}
                profil={profil}
                dispatch={dispatch}
                referensi={referensi}
                kesalahan={kesalahan}
                pesanError={apiError?.pesan}
                bolehLanjut={bolehLanjut}
                onPeriksa={() => void periksa(true)}
                sedangMemuat={state.status === "memuat"}
              />
            </div>
          ) : (
            <div aria-live="polite" aria-busy={state.status === "memuat"}>
              <ResultsView
                hasil={hasil}
                aksi={
                  <>
                    <Button variant="secondary" onClick={() => pindahLangkah(0)}>
                      <PencilLine size={18} aria-hidden="true" />
                      Ubah jawaban
                    </Button>
                    <Button variant="secondary" onClick={() => setTampilan("bandingkan")}>
                      <GitCompareArrows size={18} aria-hidden="true" />
                      Bandingkan
                    </Button>
                  </>
                }
                lengkapi={
                  referensi.status === "siap" && (
                    <LengkapiData
                      idPrefix={ID_FORM}
                      items={kumpulkanInfoKurang(hasil)}
                      profil={profil}
                      dispatch={dispatch}
                      kbli={referensi.kbli}
                      pertanyaan={referensi.pertanyaan}
                      onPerbarui={() => void periksa(false)}
                      onUbahKegiatan={() => pindahLangkah(0)}
                      sedangMemuat={state.status === "memuat"}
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
        </PageSection>
      </div>

      <DasarHukum />
    </AppShell>
  );
}
