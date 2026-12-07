import { ChevronRight } from "lucide-react";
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
 * Clean inner-page header: white surface with hairline bottom border,
 * breadcrumb trail, crisp heading, and a one-line lead.
 */
export function PageHeader({ remah, title, lead }: PageHeaderProps) {
  return (
    <div className={styles.header}>
      <div className={styles.inner}>
        <nav aria-label="Remah roti">
          <ol className={styles.remah}>
            {remah.map((r, i) => (
              <li key={r.label}>
                {i > 0 && <ChevronRight size={14} aria-hidden="true" className={styles.pemisah} />}
                {r.href && i < remah.length - 1 ? (
                  <a href={r.href}>{r.label}</a>
                ) : (
                  <span aria-current="page">{r.label}</span>
                )}
              </li>
            ))}
          </ol>
        </nav>
        <h1 className={styles.judul}>{title}</h1>
        {lead && <p className={styles.lead}>{lead}</p>}
      </div>
    </div>
  );
}
