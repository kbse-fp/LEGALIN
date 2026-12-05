import type { ReactNode } from "react";
import { Ornament } from "../Ornament";
import styles from "./Hero.module.css";
import { HeroIllustration } from "./HeroIllustration";

export interface HeroStat {
  nilai: string;
  label: string;
}

export interface HeroProps {
  /** Small line above the title. */
  eyebrow?: string;
  title: string;
  /** Second title line in a smaller size, like "Universitas …" under "Fakultas …". */
  subtitle?: string;
  lead: ReactNode;
  /** Buttons under the lead. */
  actions?: ReactNode;
  /** Figures shown in a strip along the bottom of the hero. */
  stats?: HeroStat[];
}

/**
 * Full-width page opening from docs/DESIGN_SYSTEM.md ("Hero"): maroon gradient
 * with the gold line illustration, a centred serif title, a lead, actions,
 * and a strip of figures.
 */
export function Hero({ eyebrow, title, subtitle, lead, actions, stats }: HeroProps) {
  return (
    <section className={styles.hero} aria-labelledby="hero-judul">
      <HeroIllustration className={styles.ilustrasi} />
      <div className={styles.inner}>
        {eyebrow && <p className={styles.eyebrow}>{eyebrow}</p>}
        <h1 id="hero-judul" className={styles.judul}>
          {title}
          {subtitle && <span className={styles.subjudul}>{subtitle}</span>}
        </h1>
        <Ornament align="center" tone="onPrimary" />
        <p className={styles.lead}>{lead}</p>
        {actions && <div className={styles.aksi}>{actions}</div>}
      </div>
      {stats && stats.length > 0 && (
        <dl className={styles.stats}>
          {stats.map((s) => (
            <div key={s.label} className={styles.stat}>
              <dt>{s.label}</dt>
              <dd>{s.nilai}</dd>
            </div>
          ))}
        </dl>
      )}
    </section>
  );
}
