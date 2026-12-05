import { Scale } from "lucide-react";
import type { ReactNode } from "react";
import styles from "./AppShell.module.css";

export interface NavItem {
  label: string;
  active: boolean;
  onSelect: () => void;
}

export interface AppShellProps {
  /** Views in the header, such as "Periksa kewajiban" and "Bandingkan profil". */
  nav?: NavItem[];
  /** Full-width introduction above the workspace. */
  hero?: ReactNode;
  /** Left column on desktop, first on mobile: the business profile form. Omit for one column. */
  aside?: ReactNode;
  /** Right column on desktop, second on mobile: the results. */
  children: ReactNode;
}

/**
 * Page frame from docs/DESIGN_SYSTEM.md ("Layout"): a navy header with the
 * views, an optional hero, the workspace (form sheet next to the results
 * from 960 px up, one column below), and a footer with the disclaimer.
 */
export function AppShell({ nav = [], hero, aside, children }: AppShellProps) {
  return (
    <div className={styles.page}>
      <header className={styles.header}>
        <div className={styles.headerInner}>
          <span className={styles.brand}>
            <span className={styles.mark} aria-hidden="true">
              <Scale size={20} strokeWidth={1.75} />
            </span>
            <span className={styles.brandText}>
              <span className={styles.brandName}>LEGALIN</span>
              <span className={styles.brandTag}>Perizinan usaha makanan dan minuman</span>
            </span>
          </span>
          {nav.length > 0 && (
            <nav aria-label="Tampilan" className={styles.nav}>
              {nav.map((item) => (
                <button
                  key={item.label}
                  type="button"
                  className={styles.navItem}
                  aria-current={item.active ? "page" : undefined}
                  onClick={item.onSelect}
                >
                  {item.label}
                </button>
              ))}
            </nav>
          )}
        </div>
      </header>

      {hero}

      <div className={`${styles.body} ${aside ? styles.dua : ""}`}>
        {aside && <aside className={styles.aside}>{aside}</aside>}
        <main className={styles.main}>{children}</main>
      </div>

      <footer className={styles.footer}>
        <div className={styles.footerInner}>
          <p className={styles.footerBrand}>LEGALIN</p>
          <p>
            LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi
            DPMPTSP setempat.
          </p>
          <p className={styles.footerMeta}>
            Sistem berbasis pengetahuan · Rekayasa Sistem Berbasis Pengetahuan, Institut Teknologi
            Sepuluh Nopember
          </p>
        </div>
      </footer>
    </div>
  );
}
