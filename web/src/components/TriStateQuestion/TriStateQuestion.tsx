import type { YaTidak } from "../../api/types";
import styles from "./TriStateQuestion.module.css";

const PILIHAN: { nilai: YaTidak; label: string; kunci: string }[] = [
  { nilai: "ya", label: "Ya", kunci: "ya" },
  { nilai: "tidak", label: "Tidak", kunci: "tidak" },
  { nilai: null, label: "Belum tahu", kunci: "belum" },
];

export interface TriStateQuestionProps {
  /** id of the first option, so other parts of the page can focus the question. */
  id: string;
  /** Short question, shown as the legend. */
  label: string;
  /** One plain sentence under the question. */
  hint?: string;
  /** Longer text (the full question and its legal basis), folded under "Selengkapnya". */
  detail?: string;
  value: YaTidak;
  onChange: (value: YaTidak) => void;
}

/**
 * Yes / no / unknown question from docs/DESIGN_SYSTEM.md ("Tri-state question").
 * A radio group styled as a segmented control; "Belum tahu" sends null.
 */
export function TriStateQuestion({
  id,
  label,
  hint,
  detail,
  value,
  onChange,
}: TriStateQuestionProps) {
  const hintId = hint ? `${id}-hint` : undefined;
  return (
    <fieldset className={styles.fieldset} aria-describedby={hintId}>
      <legend className={styles.legend}>{label}</legend>
      {hint && (
        <p id={hintId} className={styles.hint}>
          {hint}
        </p>
      )}
      <div className={styles.segments}>
        {PILIHAN.map((p, i) => (
          <label key={p.kunci} className={styles.segment}>
            <input
              type="radio"
              id={i === 0 ? id : `${id}-${p.kunci}`}
              name={id}
              className={styles.radio}
              checked={value === p.nilai}
              onChange={() => onChange(p.nilai)}
            />
            <span>{p.label}</span>
          </label>
        ))}
      </div>
      {detail && (
        <details className={styles.detail}>
          <summary>Selengkapnya</summary>
          <p>{detail}</p>
        </details>
      )}
    </fieldset>
  );
}
