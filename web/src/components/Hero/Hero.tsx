import type { ReactNode } from "react";
import styles from "./Hero.module.css";

export interface HeroStat {
  nilai: string;
  label: string;
}

export interface HeroProps {
  /** Small line above the title. */
  eyebrow?: string;
  title: string;
  /** Second title line in the same heading. */
  subtitle?: string;
  lead: ReactNode;
  /** Buttons under the lead. */
  actions?: ReactNode;
  /** Figures shown in an inline metadata row. */
  stats?: HeroStat[];
  /** Optional right-hand preview card on desktop. */
  preview?: ReactNode;
}

/**
 * Clean editorial hero: white paper band, left-aligned heading and actions,
 * inline regulation metadata, and an optional live example preview on the right.
 */
export function Hero({ eyebrow, title, subtitle, lead, actions, stats, preview }: HeroProps) {
  return (
    <section className={styles.hero} aria-labelledby="hero-judul">
      <div className={styles.inner}>
        <div className={styles.utama}>
          {eyebrow && <p className={styles.eyebrow}>{eyebrow}</p>}
          <h1 id="hero-judul" className={styles.judul}>
            {title}
            {subtitle && <span className={styles.subjudul}>{subtitle}</span>}
          </h1>
          <p className={styles.lead}>{lead}</p>
          {actions && <div className={styles.aksi}>{actions}</div>}
          {stats && stats.length > 0 && (
            <dl className={styles.stats}>
              {stats.map((s) => (
                <div key={s.label} className={styles.stat}>
                  <dd>{s.nilai}</dd>
                  <dt>{s.label}</dt>
                </div>
              ))}
            </dl>
          )}
        </div>
        {preview && <div className={styles.pratinjau}>{preview}</div>}
      </div>
    </section>
  );
}
