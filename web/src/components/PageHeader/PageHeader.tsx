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
 * The top of an inner page (docs/DESIGN_SYSTEM.md, "Page header"): a short
 * espresso band continuing the header, with the breadcrumb, a large light
 * title, one line of lead, and a faint coffee glow.
 */
export function PageHeader({ remah, title, lead }: PageHeaderProps) {
  return (
    <div className={styles.header}>
      <div className={styles.inner}>
        <nav aria-label="Remah roti">
          <ol className={styles.remah}>
            {remah.map((r, i) => (
              <li key={r.label}>
                {i > 0 && <ChevronRight size={12} aria-hidden="true" />}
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
