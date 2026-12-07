import { Band } from "../components";
import {
  Cakupan,
  CaraKerja,
  DasarHukum,
  LangkahKartu,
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
 * Beranda: bands that alternate in tone (espresso, white, espresso, cream,
 * white) and close with a box to start the check right here.
 */
export function HomePage({ referensi, pemeriksaan: p, onPeriksa }: HomePageProps) {
  const link = { hrefPeriksa: hrefRute("periksa"), hrefBandingkan: hrefRute("bandingkan") };

  function lanjut() {
    // With an activity chosen here, the check continues at the scale step.
    p.setLangkah(p.profil.kegiatan.length > 0 ? 1 : 0);
    onPeriksa();
  }

  return (
    <>
      <Pembuka {...link} />
      <LangkahKartu hrefPeriksa={link.hrefPeriksa} />
      <CaraKerja hrefPeriksa={link.hrefPeriksa} />
      <TigaStatus />
      <Cakupan />
      <DasarHukum />
      <Band
        id="mulai"
        tone="dark"
        glow
        layout="center"
        eyebrow="Mulai sekarang"
        title="Mulai dari kegiatan usaha Anda."
        intro="Cukup beberapa menit. Data yang Anda isi tidak disimpan setelah pemeriksaan selesai."
      >
        <div className={styles.kotak}>
          <MulaiCepat
            profil={p.profil}
            dispatch={p.dispatch}
            referensi={referensi}
            onLanjut={lanjut}
          />
        </div>
      </Band>
    </>
  );
}
