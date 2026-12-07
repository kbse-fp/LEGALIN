import type { CSSProperties, ReactNode } from "react";
import styles from "./Band.module.css";

export type BandTone = "light" | "cream" | "dark" | "black";

export interface BandProps {
  id?: string;
  /** Background. Sections are told apart by tone, never by rules or boxes. */
  tone?: BandTone;
  /** split: title on the left, intro and action on the right. center: all centred. */
  layout?: "split" | "center";
  eyebrow?: string;
  title: ReactNode;
  intro?: ReactNode;
  /** A button or link beside (split) or under (center) the intro. */
  aksi?: ReactNode;
  /** Adds the warm coffee glow rising from below (dark tones only). */
  glow?: boolean;
  /** Heading level; the home page hero uses 1. */
  level?: 1 | 2;
  /** A photo behind the band (a path under /images), darkened so text stays legible. Dark tones only. */
  gambar?: string;
  /** Set the title in the serif; words in <em> become italic caramel accents. */
  serif?: boolean;
  children?: ReactNode;
}

/**
 * A full-width band of a page (docs/DESIGN_SYSTEM.md, "Band"): one tone (or a
 * darkened photo), generous space, a large headline, and the content beneath.
 */
export function Band(props: BandProps) {
  const { id, tone = "light", layout = "split", eyebrow, title, intro, aksi } = props;
  const { glow, level = 2, gambar, serif } = props;
  const Judul = level === 1 ? "h1" : "h2";
  const judulId = id ? `${id}-judul` : undefined;
  const kelas = [
    styles.band,
    styles[tone],
    glow && styles.glow,
    gambar && styles.bergambar,
    serif && styles.serif,
  ]
    .filter(Boolean)
    .join(" ");
  const gaya = gambar ? ({ "--gambar": `url("${gambar}")` } as CSSProperties) : undefined;
  return (
    <section id={id} aria-labelledby={judulId} className={kelas} style={gaya}>
      <div className={styles.inner}>
        <header className={`${styles.kepala} ${styles[layout]}`}>
          <div className={styles.judulBlok}>
            {eyebrow && <p className={styles.eyebrow}>{eyebrow}</p>}
            <Judul id={judulId} className={level === 1 ? styles.display : styles.judul}>
              {title}
            </Judul>
          </div>
          {(intro || aksi) && (
            <div className={styles.samping}>
              {intro && <div className={styles.intro}>{intro}</div>}
              {aksi && <div className={styles.aksi}>{aksi}</div>}
            </div>
          )}
        </header>
        {props.children}
      </div>
    </section>
  );
}
