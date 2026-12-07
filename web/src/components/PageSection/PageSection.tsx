import type { ReactNode } from "react";
import styles from "./PageSection.module.css";

export interface PageSectionProps {
  id?: string;
  /** Margin label beside the title, such as "Cara kerja". */
  eyebrow?: string;
  /** Section mark in the margin, such as "§ 1", like an article number in a regulation. */
  nomor?: string;
  title: string;
  /** Heading level; the compare page uses 1 because it has no hero. */
  level?: 1 | 2;
  intro?: ReactNode;
  /** canvas: warm paper; paper: lighter band. */
  tone?: "canvas" | "paper";
  /** reading: about 820 px; wide: the full content width. */
  width?: "reading" | "wide";
  children: ReactNode;
}

/**
 * A page band laid out like a regulation: the section mark and label sit in a
 * margin column, the title and content in the main column.
 */
export function PageSection(props: PageSectionProps) {
  const { id, eyebrow, nomor, title, level = 2, intro, tone = "canvas", width = "wide" } = props;
  const { children } = props;
  const Judul = level === 1 ? "h1" : "h2";
  const judulId = id ? `${id}-judul` : undefined;
  const adaMargin = Boolean(eyebrow || nomor);
  return (
    <section id={id} aria-labelledby={judulId} className={`${styles.band} ${styles[tone]}`}>
      <div className={`${styles.inner} ${styles[width]} ${adaMargin ? styles.denganMargin : ""}`}>
        {adaMargin && (
          <p className={styles.margin}>
            {nomor && <span className={styles.nomor}>{nomor}</span>}
            {eyebrow && <span className={styles.eyebrow}>{eyebrow}</span>}
          </p>
        )}
        <div className={styles.isi}>
          <header className={styles.kepala}>
            <Judul id={judulId} className={styles.judul}>
              {title}
            </Judul>
            {intro && <div className={styles.intro}>{intro}</div>}
          </header>
          {children}
        </div>
      </div>
    </section>
  );
}
