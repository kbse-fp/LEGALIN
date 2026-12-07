import { CircleAlert, CircleHelp } from "lucide-react";
import type { ReactNode } from "react";
import styles from "./Callout.module.css";

export interface CalloutProps {
  /** error: API and input errors (red); belum: missing information (amber). */
  tone: "error" | "belum";
  title?: string;
  children: ReactNode;
}

/** Banner with a 3 px left rule, from docs/DESIGN_SYSTEM.md ("Notices", "Missing information callout"). */
export function Callout({ tone, title, children }: CalloutProps) {
  const Icon = tone === "error" ? CircleAlert : CircleHelp;
  return (
    <div
      className={`${styles.callout} ${styles[tone]}`}
      role={tone === "error" ? "alert" : undefined}
    >
      <Icon size={18} aria-hidden="true" className={styles.icon} />
      <div className={styles.body}>
        {title && <p className={styles.title}>{title}</p>}
        {children}
      </div>
    </div>
  );
}
