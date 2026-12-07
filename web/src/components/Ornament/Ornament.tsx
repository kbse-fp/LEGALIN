import styles from "./Ornament.module.css";

export interface OrnamentProps {
  align?: "start" | "center";
  /** onPrimary: the lighter gold for use on maroon. */
  tone?: "default" | "onPrimary";
}

/** A thin gold rule with a diamond in the middle, like the divider in a printed regulation. Decorative only. */
export function Ornament({ align = "start", tone = "default" }: OrnamentProps) {
  const kelas = [
    styles.ornament,
    align === "center" && styles.center,
    tone === "onPrimary" && styles.onPrimary,
  ]
    .filter(Boolean)
    .join(" ");
  return (
    <span className={kelas} aria-hidden="true">
      <span className={styles.line} />
      <span className={styles.diamond} />
      <span className={styles.line} />
    </span>
  );
}
