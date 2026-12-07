import type { ReactNode } from "react";
import styles from "./PageHeader.module.css";

export interface Remah {
  label: string;
  href?: string;
}

export interface PageHeaderProps {
  /** Breadcrumb, from the home page to this page; the last item is the current page. */
  remah: Remah[];
  title: string;
  lead?: ReactNode;
}

/**
 * The title block of an inner page (docs/DESIGN_SYSTEM.md, "Page header"):
 * breadcrumb in the margin column, then the title and one line of lead,
 * closed by a rule. Plain paper, no colour band.
 */
export function PageHeader({ remah, title, lead }: PageHeaderProps) {
  return (
    <div className={styles.header}>
      <div className={styles.inner}>
        <nav aria-label="Remah roti" className={styles.margin}>
          <ol className={styles.remah}>
            {remah.map((r, i) => (
              <li key={r.label}>
                {r.href && i < remah.length - 1 ? (
                  <a href={r.href}>{r.label}</a>
                ) : (
                  <span aria-current="page">{r.label}</span>
                )}
              </li>
            ))}
          </ol>
        </nav>
        <div className={styles.isi}>
          <h1 className={styles.judul}>{title}</h1>
          {lead && <p className={styles.lead}>{lead}</p>}
        </div>
      </div>
    </div>
  );
}
