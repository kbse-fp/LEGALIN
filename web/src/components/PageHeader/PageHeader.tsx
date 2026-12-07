import { ChevronRight } from "lucide-react";
import type { ReactNode } from "react";
import { HeroIllustration } from "../Hero";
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
 * maroon band with a breadcrumb, the page title, and one line of lead,
 * over a faint crop of the hero illustration.
 */
export function PageHeader({ remah, title, lead }: PageHeaderProps) {
  return (
    <div className={styles.header}>
      <HeroIllustration className={styles.ilustrasi} ringkas />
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
