import type { ReactNode } from "react";
import styles from "./AppShell.module.css";

export interface AppShellProps {
  /** Right side of the header, for example the "Bandingkan profil" action. */
  headerAction?: ReactNode;
  /** Left column on desktop, first on mobile: the business profile form. Omit for a one-column page. */
  aside?: ReactNode;
  /** Right column on desktop, second on mobile: the results. */
  children: ReactNode;
}

/**
 * Page frame from docs/DESIGN_SYSTEM.md ("Layout"): a header, then a 400 px
 * form column next to the results from 960 px up, one column below that.
 */
export function AppShell({ headerAction, aside, children }: AppShellProps) {
  return (
    <div className={styles.page}>
      <header className={styles.header}>
        <span className={styles.brand}>LEGALIN</span>
        {headerAction}
      </header>
      <div className={styles.body}>
        {aside && <aside className={styles.aside}>{aside}</aside>}
        <main className={styles.main}>{children}</main>
      </div>
    </div>
  );
}
