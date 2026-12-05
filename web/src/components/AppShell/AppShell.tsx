import { Scale } from "lucide-react";
import type { ReactNode } from "react";
import { Ornament } from "../Ornament";
import styles from "./AppShell.module.css";

export interface NavItem {
  label: string;
  active: boolean;
  onSelect: () => void;
}

export interface AppShellProps {
  /** Views in the header, such as "Pemeriksaan" and "Bandingkan profil". */
  nav?: NavItem[];
  /** Full-width opening above the page content. */
  hero?: ReactNode;
  children: ReactNode;
}

/**
 * Page frame from docs/DESIGN_SYSTEM.md ("Layout"): a deep maroon header with
 * the views, an optional full-width hero, the page content, and a footer with
 * the disclaimer.
 */
export function AppShell({ nav = [], hero, children }: AppShellProps) {
  return (
    <div className={styles.page}>
      <a className={styles.lewati} href="#konten">
        Langsung ke isi halaman
      </a>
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

      <main id="konten" className={styles.main}>
        {children}
      </main>

      <footer className={styles.footer}>
        <div className={styles.footerInner}>
          <span className={styles.footerMark} aria-hidden="true">
            <Scale size={22} strokeWidth={1.5} />
          </span>
          <p className={styles.footerBrand}>LEGALIN</p>
          <Ornament align="center" tone="onPrimary" />
          <p className={styles.footerText}>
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
