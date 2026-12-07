import {
  AjakanPeriksa,
  Cakupan,
  CaraKerja,
  DasarHukum,
  Pembuka,
  TigaStatus,
} from "../features/intro";
import { MulaiCepat, type Referensi } from "../features/profile";
import type { Pemeriksaan } from "../hooks/usePemeriksaan";
import { hrefRute } from "../hooks/useRute";
import styles from "./HomePage.module.css";

export interface HomePageProps {
  referensi: Referensi;
  pemeriksaan: Pemeriksaan;
  /** Opens the check page. */
  onPeriksa: () => void;
}

/**
 * Beranda: the question LEGALIN answers beside a box to start answering it,
 * then numbered sections on how it works, the statuses, the coverage, and
 * the legal basis.
 */
export function HomePage({ referensi, pemeriksaan: p, onPeriksa }: HomePageProps) {
  function lanjut() {
    // With an activity chosen here, the check continues at the scale step.
    p.setLangkah(p.profil.kegiatan.length > 0 ? 1 : 0);
    onPeriksa();
  }

  return (
    <>
      <div className={styles.atas}>
        <Pembuka />
        <MulaiCepat
          profil={p.profil}
          dispatch={p.dispatch}
          referensi={referensi}
          onLanjut={lanjut}
        />
      </div>
      <CaraKerja />
      <TigaStatus />
      <Cakupan />
      <DasarHukum />
      <AjakanPeriksa hrefPeriksa={hrefRute("periksa")} />
    </>
  );
}
