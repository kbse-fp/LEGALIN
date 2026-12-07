import type { InfoKurang } from "../../api/types";
import { Citation } from "./Citation";
import styles from "./MissingInfo.module.css";

/** Inside an undetermined row: what is still unknown, with the article that makes it matter. */
export function MissingInfo({ items }: { items: InfoKurang[] }) {
  if (items.length === 0) return null;
  return (
    <div className={styles.kotak}>
      <p className={styles.judul}>Menunggu data berikut</p>
      <ul className={styles.daftar}>
        {items.map((item) => (
          <li key={item.atribut} className={styles.item}>
            <span>{item.teks}</span>
            {item.sumber && <Citation sumber={item.sumber} />}
          </li>
        ))}
      </ul>
    </div>
  );
}
