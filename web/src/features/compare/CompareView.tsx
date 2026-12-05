import { useReducer, useState } from "react";
import { api } from "../../api/client";
import { Button, Ornament } from "../../components";
import { useRequest } from "../../hooks/useRequest";
import {
  fieldUntukAtribut,
  fokusField,
  keRequest,
  profilReducer,
  ProfileForm,
  validasiProfil,
  type KesalahanField,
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

/**
 * What-if comparison (docs/DESIGN_SYSTEM.md, "Compare view"): two profiles side
 * by side, the documents whose status changed, then both results.
 */
export function CompareView({ referensi, profilAwal }: CompareViewProps) {
  const [sebelum, dispatchSebelum] = useReducer(profilReducer, profilAwal);
  const [sesudah, dispatchSesudah] = useReducer(profilReducer, profilAwal);
  const [kesalahanLokal, setKesalahanLokal] = useState<Record<Sisi, KesalahanField>>({
    sebelum: {},
    sesudah: {},
  });
  const bandingkan = useRequest(api.bandingkan);
  const { state } = bandingkan;

  function jalankan() {
    const k = { sebelum: validasiProfil(sebelum), sesudah: validasiProfil(sesudah) };
    setKesalahanLokal(k);
    if (Object.keys(k.sebelum).length + Object.keys(k.sesudah).length > 0) return;
    void bandingkan.jalankan(keRequest(sebelum), keRequest(sesudah));
  }

  const apiError = state.status === "gagal" ? state.error : null;
  const [sisiError, fieldError] = bagiField(apiError?.field ?? null);
  const kesalahan = (sisi: Sisi): KesalahanField => ({
    ...kesalahanLokal[sisi],
    ...(sisiError === sisi && fieldError ? { [fieldError]: apiError!.pesan } : {}),
  });
  const hasil =
    state.status === "siap" ? state.data : state.status === "kosong" ? null : state.sebelumnya;

  return (
    <div className={styles.halaman}>
      <header className={styles.kepala}>
        <h1>Bandingkan profil</h1>
        <Ornament />
        <p className={styles.muted}>
          Ubah profil di sisi “Sesudah”, misalnya modal yang bertambah, untuk melihat dokumen mana
          yang berubah status.
        </p>
      </header>

      <div className={styles.dua}>
        {(["sebelum", "sesudah"] as const).map((sisi) => (
          <div key={sisi} className={styles.panel}>
            <ProfileForm
              idPrefix={sisi}
              judul={sisi === "sebelum" ? "Sebelum" : "Sesudah"}
              profil={sisi === "sebelum" ? sebelum : sesudah}
              dispatch={sisi === "sebelum" ? dispatchSebelum : dispatchSesudah}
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
          {state.status === "memuat" ? "Membandingkan…" : "Bandingkan"}
        </Button>
      </div>

      {hasil && (
        <div aria-live="polite" className={styles.hasil}>
          <section
            aria-labelledby="judul-perubahan"
            className={`${styles.bagian} ${styles.lembar}`}
          >
            <h2 id="judul-perubahan">Dokumen yang berubah status</h2>
            <ChangeList perubahan={hasil.perubahan} />
          </section>
          <div className={styles.dua}>
            <div className={styles.lembar}>
              <ResultsView
                hasil={hasil.sebelum}
                judul="Hasil sebelum"
                onIsi={(a, kode) => fokusField(fieldUntukAtribut("sebelum", a, kode))}
              />
            </div>
            <div className={styles.lembar}>
              <ResultsView
                hasil={hasil.sesudah}
                judul="Hasil sesudah"
                onIsi={(a, kode) => fokusField(fieldUntukAtribut("sesudah", a, kode))}
              />
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
