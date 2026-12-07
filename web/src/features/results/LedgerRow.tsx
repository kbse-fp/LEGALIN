import { ChevronDown } from "lucide-react";
import { useId, useState } from "react";
import type { HasilDokumen } from "../../api/types";
import { StatusStamp } from "../../components";
import styles from "./LedgerRow.module.css";
import { MissingInfo } from "./MissingInfo";
import { ReasonChain } from "./ReasonChain";

export interface LedgerRowProps {
  dokumen: HasilDokumen;
  nomor: number;
  /** Optional controlled expansion state; falls back to internal state when omitted. */
  terbuka?: boolean;
  onToggle?: () => void;
}

/**
 * One document in the results ledger (docs/DESIGN_SYSTEM.md, "Ledger row"):
 * number, name, a one-line note, and the stamp; pressing it unfolds the
 * reasons and their articles.
 */
export function LedgerRow({ dokumen, nomor, terbuka: terbukaProp, onToggle }: LedgerRowProps) {
  const [terbukaLokal, setTerbukaLokal] = useState(false);
  const terbuka = terbukaProp ?? terbukaLokal;
  const panelId = useId();
  const catatan =
    dokumen.status === "belum_dapat_ditentukan" && dokumen.info_kurang.length > 0
      ? `Menunggu ${dokumen.info_kurang.length} data`
      : dokumen.status === "wajib"
        ? `${dokumen.alasan.length} dasar aturan`
        : (dokumen.catatan[0] ?? null);

  return (
    <li className={styles.row} data-status={dokumen.status}>
      <button
        type="button"
        className={styles.kepala}
        aria-expanded={terbuka}
        aria-controls={panelId}
        onClick={() => (onToggle ? onToggle() : setTerbukaLokal((t) => !t))}
      >
        <span className={styles.nomor} aria-hidden="true">
          {String(nomor).padStart(2, "0")}
        </span>
        <span className={styles.nama}>
          <span className={styles.judul}>{dokumen.nama}</span>
          {catatan && <span className={styles.catatanSingkat}>{catatan}</span>}
        </span>
        <span className={styles.kanan}>
          <StatusStamp status={dokumen.status} />
          <ChevronDown size={20} aria-hidden="true" className={styles.chevron} />
        </span>
      </button>
      <div id={panelId} className={styles.panel} hidden={!terbuka}>
        {dokumen.status === "belum_dapat_ditentukan" && <MissingInfo items={dokumen.info_kurang} />}
        {dokumen.alasan.length > 0 && (
          <>
            <p className={styles.panelJudul}>Dasar aturan</p>
            <ReasonChain alasan={dokumen.alasan} />
          </>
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
