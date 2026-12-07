import { ArrowRight } from "lucide-react";
import type { Perubahan } from "../../api/types";
import { StatusStamp } from "../../components";
import styles from "./ChangeList.module.css";

/** Documents whose status changed: name, old stamp, new stamp, and the cause in one sentence. */
export function ChangeList({ perubahan }: { perubahan: Perubahan[] }) {
  if (perubahan.length === 0) {
    return <p className={styles.kosong}>Tidak ada dokumen yang berubah status.</p>;
  }
  return (
    <ul className={styles.daftar}>
      {perubahan.map((p) => (
        <li key={p.dokumen} className={styles.item}>
          <p className={styles.nama}>{p.nama}</p>
          <p className={styles.stempel}>
            <StatusStamp status={p.dari} />
            <ArrowRight size={18} aria-label="menjadi" />
            <StatusStamp status={p.ke} />
          </p>
          <p className={styles.sebab}>{p.penyebab}</p>
        </li>
      ))}
    </ul>
  );
}
