import type { Status } from "../../api/types";
import styles from "./StatusStamp.module.css";
import { STATUS_LOOK, type StatusLook } from "./statusLook";

export interface StatusStampProps {
  status: Status;
}

/** The mark before the word: a tick, three dots, or a dash in a small square. Decorative. */
function Tanda({ jenis }: { jenis: StatusLook["tanda"] }) {
  return (
    <svg className={styles.tanda} viewBox="0 0 16 16" aria-hidden="true" focusable="false">
      <rect x="0.75" y="0.75" width="14.5" height="14.5" rx="3" className={styles.kotak} />
      {jenis === "centang" && (
        <path
          d="M4.4 8.3 6.9 10.8 11.7 5.4"
          fill="none"
          strokeWidth="1.9"
          strokeLinecap="round"
          strokeLinejoin="round"
          className={styles.garis}
        />
      )}
      {jenis === "titik" && (
        <g className={styles.isi}>
          <circle cx="4.8" cy="8" r="1.15" />
          <circle cx="8" cy="8" r="1.15" />
          <circle cx="11.2" cy="8" r="1.15" />
        </g>
      )}
      {jenis === "strip" && (
        <path
          d="M4.6 8h6.8"
          fill="none"
          strokeWidth="1.9"
          strokeLinecap="round"
          className={styles.garis}
        />
      )}
    </svg>
  );
}

/**
 * The status stamp (docs/DESIGN_SYSTEM.md, "Status stamp"): a square-cornered
 * tag in the interface sans, with a drawn mark. Wajib is solid coffee so it
 * stands out; Belum dapat ditentukan is a warm tint; Tidak wajib is a quiet
 * outline, so the eye passes over it.
 */
export function StatusStamp({ status }: StatusStampProps) {
  const { label, tanda, tone } = STATUS_LOOK[status];
  return (
    <span className={`${styles.stamp} ${styles[tone]}`} data-status={status}>
      <Tanda jenis={tanda} />
      <span>{label}</span>
    </span>
  );
}
