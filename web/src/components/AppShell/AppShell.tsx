import type { ReactNode } from "react";
import styles from "./AppShell.module.css";

export interface NavItem {
  label: string;
  /** Link target, such as "#/periksa". */
  href: string;
  active: boolean;
}

export interface FooterKolom {
  judul: string;
  item: { label: string; href?: string }[];
}

export interface AppShellProps {
  /** Pages in the header: Beranda, Pemeriksaan, Bandingkan. */
  nav?: NavItem[];
  /** Where the wordmark leads; the home page. */
  homeHref?: string;
  /** The action at the right of the header, such as "Mulai pemeriksaan". */
  aksi?: ReactNode;
  /** Link columns in the footer. */
  footer?: FooterKolom[];
  children: ReactNode;
}

/**
 * Page frame from docs/DESIGN_SYSTEM.md ("Layout"): an espresso header with
 * the wordmark, the pages, and one action; the page; and an espresso footer
 * with the identity, link columns, and the disclaimer.
 */
export function AppShell({
  nav = [],
  homeHref = "#/",
  aksi,
  footer = [],
  children,
}: AppShellProps) {
  return (
    <div className={styles.page}>
      <a className={styles.lewati} href="#konten">
        Langsung ke isi halaman
      </a>
      <header className={styles.header}>
        <div className={styles.headerInner}>
          <a href={homeHref} className={styles.wordmark} aria-label="LEGALIN, ke beranda">
            LEGALIN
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
          {aksi && <div className={styles.aksi}>{aksi}</div>}
        </div>
      </header>

      <main id="konten" className={styles.main}>
        {children}
      </main>

      <footer className={styles.footer}>
        <div className={styles.footerInner}>
          <div className={styles.identitas}>
            <p className={styles.footerWordmark}>LEGALIN</p>
            <p className={styles.tagline}>Kepastian izin untuk usaha makanan dan minuman.</p>
          </div>
          {footer.map((k) => (
            <div key={k.judul} className={styles.kolom}>
              <h2 className={styles.kolomJudul}>{k.judul}</h2>
              <ul className={styles.kolomDaftar}>
                {k.item.map((it) => (
                  <li key={it.label}>{it.href ? <a href={it.href}>{it.label}</a> : it.label}</li>
                ))}
              </ul>
            </div>
          ))}
        </div>
        <div className={styles.dasar}>
          <p>
            LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi
            DPMPTSP setempat.
          </p>
          <p>© 2026 LEGALIN</p>
        </div>
      </footer>
    </div>
  );
}
