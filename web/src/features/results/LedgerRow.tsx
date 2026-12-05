import { ChevronDown } from "lucide-react";
import { useId, useState } from "react";
import type { HasilDokumen } from "../../api/types";
import { StatusStamp } from "../../components";
import { LABEL_KATEGORI } from "./format";
import styles from "./LedgerRow.module.css";
import { MissingInfo } from "./MissingInfo";
import { ReasonChain } from "./ReasonChain";

export interface LedgerRowProps {
  dokumen: HasilDokumen;
  onIsi: (atribut: string, kode: string | null) => void;
}

/**
 * One document in the results ledger (docs/DESIGN_SYSTEM.md, "Ledger row"):
 * name, category, and stamp; pressing it expands the reasons ("Lihat dasar aturan").
 */
export function LedgerRow({ dokumen, onIsi }: LedgerRowProps) {
  const [terbuka, setTerbuka] = useState(false);
  const panelId = useId();
  const kodePilihan =
    dokumen.alasan.find((a) => a.jenis === "perlu_pilihan_kbli")?.kegiatan ?? null;

  return (
    <li className={styles.row} data-status={dokumen.status}>
      <button
        type="button"
        className={styles.kepala}
        aria-expanded={terbuka}
        aria-controls={panelId}
        onClick={() => setTerbuka((t) => !t)}
      >
        <span className={styles.nama}>
          <span className={styles.judul}>{dokumen.nama}</span>
          <span className={styles.kategori}>{LABEL_KATEGORI[dokumen.kategori]}</span>
        </span>
        <span className={styles.kanan}>
          <StatusStamp status={dokumen.status} />
          <ChevronDown size={20} aria-hidden="true" className={styles.chevron} />
        </span>
      </button>
      {dokumen.status === "belum_dapat_ditentukan" && (
        <div className={styles.kurang}>
          <MissingInfo items={dokumen.info_kurang} onIsi={onIsi} kodePilihan={kodePilihan} />
        </div>
      )}
      <div id={panelId} className={styles.panel} hidden={!terbuka}>
        <p className={styles.panelJudul}>Dasar aturan</p>
        <ReasonChain alasan={dokumen.alasan} />
        {dokumen.alasan.length === 0 && dokumen.info_kurang.length > 0 && (
          <p className={styles.muted}>Status ditentukan setelah data di atas dilengkapi.</p>
        )}
        {dokumen.catatan.length > 0 && (
          <ul className={styles.catatan}>
            {dokumen.catatan.map((c) => (
              <li key={c}>{c}</li>
            ))}
          </ul>
        )}
      </div>
    </li>
  );
}
