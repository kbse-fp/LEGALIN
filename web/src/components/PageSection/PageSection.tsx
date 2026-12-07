import type { ReactNode } from "react";
import styles from "./PageSection.module.css";

export interface PageSectionProps {
  id?: string;
  /** Section number shown in the margin, such as "1" (rendered as "§ 1"). */
  nomor?: string;
  /** Short label under the number, such as "Cara kerja". */
  label?: string;
  title: string;
  intro?: ReactNode;
  children: ReactNode;
}

/**
 * A numbered section of a page, set like an article in a printed regulation
 * (docs/DESIGN_SYSTEM.md, "Section"): a rule above, the number and label in
 * the margin column, the title and content in the text column.
 */
export function PageSection({ id, nomor, label, title, intro, children }: PageSectionProps) {
  const judulId = id ? `${id}-judul` : undefined;
  return (
    <section id={id} aria-labelledby={judulId} className={styles.bagian}>
      <div className={styles.inner}>
        <div className={styles.margin}>
          {nomor && <span className={styles.nomor}>§ {nomor}</span>}
          {label && <span className={styles.label}>{label}</span>}
        </div>
        <div className={styles.isi}>
          <h2 id={judulId} className={styles.judul}>
            {title}
          </h2>
          {intro && <div className={styles.intro}>{intro}</div>}
          {children}
        </div>
      </div>
    </section>
  );
}
