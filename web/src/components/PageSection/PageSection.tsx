import type { ReactNode } from "react";
import { Ornament } from "../Ornament";
import styles from "./PageSection.module.css";

export interface PageSectionProps {
  id?: string;
  eyebrow?: string;
  title: string;
  /** Heading level; the compare page uses 1 because it has no hero. */
  level?: 1 | 2;
  intro?: ReactNode;
  /** canvas: cream page; paper: white band, used to alternate bands. */
  tone?: "canvas" | "paper";
  /** reading: about 820 px; wide: the full content width. */
  width?: "reading" | "wide";
  children: ReactNode;
}

/** A full-width band of the page with a centred serif title and a gold ornament. */
export function PageSection(props: PageSectionProps) {
  const { id, eyebrow, title, level = 2, intro, tone = "canvas", width = "wide", children } = props;
  const Judul = level === 1 ? "h1" : "h2";
  const judulId = id ? `${id}-judul` : undefined;
  return (
    <section id={id} aria-labelledby={judulId} className={`${styles.band} ${styles[tone]}`}>
      <div className={`${styles.inner} ${styles[width]}`}>
        <header className={styles.kepala}>
          {eyebrow && <p className={styles.eyebrow}>{eyebrow}</p>}
          <Judul id={judulId} className={styles.judul}>
            {title}
          </Judul>
          <Ornament align="center" />
          {intro && <div className={styles.intro}>{intro}</div>}
        </header>
        {children}
      </div>
    </section>
  );
}
