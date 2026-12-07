import { KbliPicker } from "../KbliPicker";
import type { LangkahProps } from "./types";

/** Step 1: the business activities (KBLI). */
export function LangkahKegiatan({ idPrefix, profil, dispatch, kbli, kesalahan }: LangkahProps) {
  return (
    <KbliPicker
      idPrefix={idPrefix}
      daftar={kbli}
      kegiatan={profil.kegiatan}
      pilihan={profil.pilihan_kbli}
      error={kesalahan.kegiatan}
      onTambah={(kegiatan) => dispatch({ type: "tambahKegiatan", kegiatan })}
      onHapus={(k) => dispatch({ type: "hapusKegiatan", versi: k.versi, kode: k.kode })}
      onPilih={(kode2025, kodeLampiran) => dispatch({ type: "pilihKbli", kode2025, kodeLampiran })}
    />
  );
}
