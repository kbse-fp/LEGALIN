import type { Status } from "../../api/types";
import styles from "./StatusStamp.module.css";
import { STATUS_LOOK, type StatusLook } from "./statusLook";

export interface StatusStampProps {
  status: Status;
}

/** The mark before the word: a seal, an empty ring, or a broken ring. Decorative. */
function Tanda({ jenis }: { jenis: StatusLook["tanda"] }) {
  return (
    <svg className={styles.tanda} viewBox="0 0 12 12" aria-hidden="true" focusable="false">
      {jenis === "penuh" && (
        <>
          <circle cx="6" cy="6" r="5.25" fill="none" stroke="currentColor" strokeWidth="1" />
          <circle cx="6" cy="6" r="3.5" fill="currentColor" />
        </>
      )}
      {jenis === "kosong" && (
        <circle cx="6" cy="6" r="4.5" fill="none" stroke="currentColor" strokeWidth="1.5" />
      )}
      {jenis === "putus" && (
        <circle
          cx="6"
          cy="6"
          r="4.5"
          fill="none"
          stroke="currentColor"
          strokeWidth="1.5"
          strokeDasharray="2.2 1.6"
        />
      )}
    </svg>
  );
}

/**
 * The status stamp (docs/DESIGN_SYSTEM.md, "Status stamp"): an ink impression
 * with a heavy frame and a hairline inside it, the word in serif small capitals,
 * and a shaped mark, on a faint wash of the ink colour.
 */
export function StatusStamp({ status }: StatusStampProps) {
  const { label, tanda, tone } = STATUS_LOOK[status];
  return (
    <span className={`${styles.stamp} ${styles[tone]}`} data-status={status}>
      <Tanda jenis={tanda} />
      <span className={styles.kata}>{label}</span>
    </span>
  );
}
