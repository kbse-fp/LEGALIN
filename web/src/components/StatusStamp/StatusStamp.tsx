import type { Status } from "../../api/types";
import styles from "./StatusStamp.module.css";
import { STATUS_LOOK } from "./statusLook";

export interface StatusStampProps {
  status: Status;
}

/** The status stamp: a double-bordered label with an icon and the status word. */
export function StatusStamp({ status }: StatusStampProps) {
  const { label, Icon, tone } = STATUS_LOOK[status];
  return (
    <span className={`${styles.stamp} ${styles[tone]}`} data-status={status}>
      <Icon size={16} aria-hidden="true" />
      {label}
    </span>
  );
}
