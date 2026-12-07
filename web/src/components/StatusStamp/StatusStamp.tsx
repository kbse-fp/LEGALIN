import type { Status } from "../../api/types";
import styles from "./StatusStamp.module.css";
import { STATUS_LOOK, type StatusLook } from "./statusLook";

export interface StatusStampProps {
  status: Status;
}

/** The mark before the word: a small square, full, half, or empty. Decorative. */
function Tanda({ jenis }: { jenis: StatusLook["tanda"] }) {
  return (
    <svg className={styles.tanda} viewBox="0 0 10 10" aria-hidden="true" focusable="false">
      <rect x="0.6" y="0.6" width="8.8" height="8.8" className={styles.bingkai} />
      {jenis === "penuh" && <rect x="0" y="0" width="10" height="10" className={styles.isi} />}
      {jenis === "separuh" && <rect x="0" y="0" width="5" height="10" className={styles.isi} />}
    </svg>
  );
}

/**
 * The status stamp (docs/DESIGN_SYSTEM.md, "Status stamp"): a square-cornered
 * tag in the interface sans, with a square mark (full, half, empty). Wajib is solid coffee so it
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
