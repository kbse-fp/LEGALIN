import { useEffect, useReducer, useRef, useState } from "react";
import { api } from "./api/client";
import type { HasilEvaluasi } from "./api/types";
import { AppShell, Button } from "./components";
import {
  fieldUntukAtribut,
  fokusField,
  keRequest,
  profilAwal,
  profilReducer,
  ProfileForm,
  useReferensi,
  validasiProfil,
  type KesalahanField,
} from "./features/profile";
import { CompareView } from "./features/compare";
import { ResultsView } from "./features/results";
import { useRequest } from "./hooks/useRequest";
import styles from "./App.module.css";

const ID_FORM = "profil";

/**
 * Root component: holds the current profile and its result and passes them
 * to the features (docs/ARCHITECTURE.md, "Frontend modules").
 */
export function App() {
  const referensi = useReferensi();
  const [profil, dispatch] = useReducer(profilReducer, undefined, () => profilAwal());
  const [kesalahanLokal, setKesalahanLokal] = useState<KesalahanField>({});
  const evaluasi = useRequest(api.evaluasi);
  const { state } = evaluasi;
  const hasilRef = useRef<HTMLElement>(null);
  const [tampilan, setTampilan] = useState<"periksa" | "bandingkan">("periksa");

  function periksa() {
    const kesalahan = validasiProfil(profil);
    setKesalahanLokal(kesalahan);
    if (Object.keys(kesalahan).length > 0) return;
    void evaluasi.jalankan(keRequest(profil));
  }

  // After a check, bring the results into view (matters on mobile, where they sit below the form).
  useEffect(() => {
    if (state.status !== "siap") return;
    const halus = !window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
    hasilRef.current?.scrollIntoView?.({ behavior: halus ? "smooth" : "auto", block: "start" });
  }, [state]);

  const apiError = state.status === "gagal" ? state.error : null;
  const kesalahan: KesalahanField = {
    ...kesalahanLokal,
    ...(apiError?.field ? { [apiError.field]: apiError.pesan } : {}),
  };
  const hasil: HasilEvaluasi | null =
    state.status === "siap" ? state.data : state.status === "kosong" ? null : state.sebelumnya;

  const isi = (atribut: string, kode: string | null) =>
    fokusField(fieldUntukAtribut(ID_FORM, atribut, kode));

  const pindah = (
    <Button
      variant="secondary"
      onClick={() => setTampilan((t) => (t === "periksa" ? "bandingkan" : "periksa"))}
    >
      {tampilan === "periksa" ? "Bandingkan profil" : "Kembali ke pemeriksaan"}
    </Button>
  );

  if (tampilan === "bandingkan") {
    return (
      <AppShell headerAction={pindah}>
        <CompareView referensi={referensi} profilAwal={profil} />
      </AppShell>
    );
  }

  return (
    <AppShell
      headerAction={pindah}
      aside={
        <ProfileForm
          idPrefix={ID_FORM}
          judul="Profil usaha"
          profil={profil}
          dispatch={dispatch}
          referensi={referensi}
          kesalahan={kesalahan}
          pesanError={apiError?.pesan}
          onSubmit={periksa}
          sedangMemuat={state.status === "memuat"}
        />
      }
    >
      <section
        ref={hasilRef}
        aria-labelledby="judul-hasil"
        aria-busy={state.status === "memuat"}
        className={styles.stack}
      >
        <div className={styles.kepala}>
          <h1 id="judul-hasil">Hasil pemeriksaan</h1>
          {hasil && (
            <Button variant="text" className={styles.ubah} onClick={() => isi("kegiatan", null)}>
              Ubah profil
            </Button>
          )}
        </div>
        <div aria-live="polite">
          {state.status === "memuat" && <p className={styles.muted}>Memeriksa kewajiban…</p>}
          {hasil ? (
            <div className={state.status === "memuat" ? styles.usang : undefined}>
              <ResultsView hasil={hasil} onIsi={isi} />
            </div>
          ) : (
            state.status !== "memuat" && (
              <p className={styles.empty}>
                Isi profil usaha untuk melihat dokumen yang perlu Anda miliki.
              </p>
            )
          )}
        </div>
        <p className={styles.disclaimer}>
          LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi
          DPMPTSP setempat.
        </p>
      </section>
    </AppShell>
  );
}
