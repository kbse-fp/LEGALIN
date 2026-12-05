import styles from "./Ornament.module.css";

/** A thin gold rule with a diamond in the middle, like the divider in a printed regulation. Decorative only. */
export function Ornament({ align = "start" }: { align?: "start" | "center" }) {
  return (
    <span
      className={`${styles.ornament} ${align === "center" ? styles.center : ""}`}
      aria-hidden="true"
    >
      <span className={styles.line} />
      <span className={styles.diamond} />
      <span className={styles.line} />
    </span>
  );
}
