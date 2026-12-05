import type { InfoKurang } from "../../api/types";
import { Button, Callout } from "../../components";
import { Citation } from "./Citation";
import styles from "./MissingInfo.module.css";

export interface MissingInfoProps {
  items: InfoKurang[];
  /** Called with the attribute and, for pilih_kbli, the KBLI 2025 code it concerns. */
  onIsi: (atribut: string, kode: string | null) => void;
  /** KBLI 2025 code from a perlu_pilihan_kbli reason, used for the pilih_kbli item. */
  kodePilihan: string | null;
}

/** "Belum dapat ditentukan" callout: each missing item with an "Isi sekarang" link. */
export function MissingInfo({ items, onIsi, kodePilihan }: MissingInfoProps) {
  if (items.length === 0) return null;
  return (
    <Callout tone="belum" title="Lengkapi data berikut agar status dapat ditentukan">
      <ul className={styles.daftar}>
        {items.map((item) => (
          <li key={item.atribut} className={styles.item}>
            <span>{item.teks}</span>
            {item.sumber && <Citation sumber={item.sumber} />}
            <Button
              variant="text"
              onClick={() =>
                onIsi(item.atribut, item.atribut === "pilih_kbli" ? kodePilihan : null)
              }
            >
              Isi sekarang
            </Button>
          </li>
        ))}
      </ul>
    </Callout>
  );
}
