import type { ReactNode } from "react";
import styles from "./AppShell.module.css";

export interface NavItem {
  label: string;
  /** Link target, such as "#/periksa". */
  href: string;
  active: boolean;
}

export interface AppShellProps {
  /** Pages in the header: Beranda, Pemeriksaan, Bandingkan. */
  nav?: NavItem[];
  /** Where the wordmark leads; the home page. */
  homeHref?: string;
  children: ReactNode;
}

/**
 * Page frame from docs/DESIGN_SYSTEM.md ("Layout"): a masthead like the head
 * of a printed gazette (wordmark, pages, a double rule), the page, and a
 * footer with the disclaimer.
 */
export function AppShell({ nav = [], homeHref = "#/", children }: AppShellProps) {
  return (
    <div className={styles.page}>
      <a className={styles.lewati} href="#konten">
        Langsung ke isi halaman
      </a>
      <header className={styles.header}>
        <div className={styles.headerInner}>
          <a href={homeHref} className={styles.brand} aria-label="LEGALIN, ke beranda">
            <span className={styles.wordmark}>
              <span className={styles.pasal} aria-hidden="true">
                §
              </span>
              LEGALIN
            </span>
            <span className={styles.tagline}>Perizinan usaha makanan dan minuman</span>
          </a>
          {nav.length > 0 && (
            <nav aria-label="Halaman" className={styles.nav}>
              {nav.map((item) => (
                <a
                  key={item.label}
                  href={item.href}
                  className={styles.navItem}
                  aria-current={item.active ? "page" : undefined}
                >
                  {item.label}
                </a>
              ))}
            </nav>
          )}
        </div>
      </header>

      <main id="konten" className={styles.main}>
        {children}
      </main>

      <footer className={styles.footer}>
        <div className={styles.footerInner}>
          <p className={styles.footerBrand}>LEGALIN</p>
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
