import type { ReactNode } from "react";
import styles from "./BingkaiAplikasi.module.css";

export interface BingkaiAplikasiProps {
  /** Text in the address bar, such as "legalin · hasil pemeriksaan". */
  alamat: string;
  /** What the picture shows, for screen readers (the content itself is hidden). */
  keterangan: string;
  /** Crop the content at this height in pixels and fade it out. */
  tinggi?: number;
  /** light: cream window chrome (on light bands); dark: roast chrome (on espresso). */
  nada?: "light" | "dark";
  children: ReactNode;
}

/**
 * A window frame that shows real LEGALIN components as a picture of the app
 * (docs/DESIGN_SYSTEM.md, "App frame"). The content is inert and hidden from
 * assistive technology; the caption describes it instead.
 */
export function BingkaiAplikasi({
  alamat,
  keterangan,
  tinggi,
  nada = "dark",
  children,
}: BingkaiAplikasiProps) {
  return (
    <figure className={`${styles.bingkai} ${styles[nada]}`}>
      <div className={styles.bilah} aria-hidden="true">
        <span className={styles.titik} />
        <span className={styles.titik} />
        <span className={styles.titik} />
        <span className={styles.alamat}>{alamat}</span>
      </div>
      <div
        className={`${styles.isi} ${tinggi ? styles.terpotong : ""}`}
        style={tinggi ? { maxHeight: `${tinggi}px` } : undefined}
        aria-hidden="true"
        inert
      >
        {children}
      </div>
      <figcaption className="visually-hidden">{keterangan}</figcaption>
    </figure>
  );
}
