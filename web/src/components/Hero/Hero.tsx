import type { ReactNode } from "react";
import { Ornament } from "../Ornament";
import styles from "./Hero.module.css";

export interface HeroProps {
  /** Small line above the title. */
  eyebrow?: string;
  title: string;
  lead: ReactNode;
  /** Content under the lead, such as the legal basis list. */
  children?: ReactNode;
  /** Right column on wide screens, such as a sample result. */
  aside?: ReactNode;
}

/** Page introduction from docs/DESIGN_SYSTEM.md ("Hero"): serif title, gold ornament, lead text. */
export function Hero({ eyebrow, title, lead, children, aside }: HeroProps) {
  return (
    <section className={styles.hero} aria-labelledby="hero-judul">
      <div className={styles.inner}>
        <div className={styles.teks}>
          {eyebrow && <p className={styles.eyebrow}>{eyebrow}</p>}
          <h1 id="hero-judul" className={styles.judul}>
            {title}
          </h1>
          <Ornament />
          <p className={styles.lead}>{lead}</p>
          {children}
        </div>
        {aside && <div className={styles.aside}>{aside}</div>}
      </div>
    </section>
  );
}
