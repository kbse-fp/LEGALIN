import { ArrowRight } from "lucide-react";
import type { Dispatch } from "react";
import { Button } from "../../components";
import { KbliPicker } from "./KbliPicker";
import styles from "./MulaiCepat.module.css";
import type { ProfilAction, ProfilForm } from "./profileState";
import { ReferensiGate } from "./ReferensiGate";
import type { Referensi } from "./useReferensi";

export interface MulaiCepatProps {
  profil: ProfilForm;
  dispatch: Dispatch<ProfilAction>;
  referensi: Referensi;
  /** Opens the check, at the step after the activities when one is chosen. */
  onLanjut: () => void;
}

/**
 * The way in on the home page: choose the business activity right here, then
 * continue to the check. The choice goes into the same profile the check uses.
 */
export function MulaiCepat({ profil, dispatch, referensi, onLanjut }: MulaiCepatProps) {
  const ada = profil.kegiatan.length > 0;
  return (
    <section className={styles.kotak} aria-labelledby="mulai-judul">
      <p className={styles.langkah}>Langkah 1 dari 4</p>
      <h2 id="mulai-judul" className={styles.judul}>
        Mulai dari kegiatan usaha Anda
      </h2>
      <ReferensiGate referensi={referensi}>
        {(kbli) => (
          <KbliPicker
            idPrefix="mulai"
            daftar={kbli}
            kegiatan={profil.kegiatan}
            pilihan={profil.pilihan_kbli}
            onTambah={(kegiatan) => dispatch({ type: "tambahKegiatan", kegiatan })}
            onHapus={(k) => dispatch({ type: "hapusKegiatan", versi: k.versi, kode: k.kode })}
            onPilih={(kode2025, kodeLampiran) =>
              dispatch({ type: "pilihKbli", kode2025, kodeLampiran })
            }
          />
        )}
      </ReferensiGate>
      <Button onClick={onLanjut} className={styles.tombol}>
        {ada ? "Lanjut ke skala usaha" : "Mulai pemeriksaan"}
        <ArrowRight size={18} aria-hidden="true" />
      </Button>
    </section>
  );
}
