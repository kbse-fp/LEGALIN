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
  /** Where the logo leads; the home page. */
  homeHref?: string;
  /** Full-width opening above the page content. */
  hero?: ReactNode;
  children: ReactNode;
}

/**
 * Letterhead frame: a wordmark and a double rule on top, the page between,
 * and a colophon with the disclaimer at the foot.
 */
export function AppShell({ nav = [], homeHref = "#/", hero, children }: AppShellProps) {
  return (
    <div className={styles.page}>
      <a className={styles.lewati} href="#konten">
        Langsung ke isi halaman
      </a>
      <header className={styles.header}>
        <div className={styles.headerInner}>
          <a href={homeHref} className={styles.brand} aria-label="LEGALIN, ke beranda">
            <span className={styles.brandName}>LEGALIN</span>
            <span className={styles.brandTag}>Perizinan usaha makanan &amp; minuman</span>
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

      {hero}

      <main id="konten" className={styles.main}>
        {children}
      </main>

      <footer className={styles.footer}>
        <div className={styles.footerInner}>
          <p className={styles.footerBrand}>LEGALIN</p>
          <p className={styles.footerText}>
            LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau
            hubungi DPMPTSP setempat.
          </p>
          <p className={styles.footerMeta}>
            Sistem Berbasis Pengetahuan · EF234505 Rekayasa Sistem Berbasis Pengetahuan, ITS
          </p>
        </div>
      </footer>
    </div>
  );
}
