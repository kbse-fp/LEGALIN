import type { YaTidak } from "../../api/types";
import styles from "./TriStateQuestion.module.css";

const PILIHAN: { nilai: YaTidak; label: string; kunci: string }[] = [
  { nilai: "ya", label: "Ya", kunci: "ya" },
  { nilai: "tidak", label: "Tidak", kunci: "tidak" },
  { nilai: null, label: "Belum tahu", kunci: "belum" },
];

export interface TriStateQuestionProps {
  /** id of the first option, so "Isi sekarang" can focus the question. */
  id: string;
  label: string;
  hint?: string;
  value: YaTidak;
  onChange: (value: YaTidak) => void;
}

/**
 * Yes / no / unknown question from docs/DESIGN_SYSTEM.md ("Tri-state question").
 * A radio group styled as a segmented control; "Belum tahu" sends null.
 */
export function TriStateQuestion({ id, label, hint, value, onChange }: TriStateQuestionProps) {
  const hintId = hint ? `${id}-hint` : undefined;
  return (
    <fieldset className={styles.fieldset} aria-describedby={hintId}>
      <legend className={styles.legend}>{label}</legend>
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
      {hint && (
        <p id={hintId} className={styles.hint}>
          {hint}
        </p>
      )}
    </fieldset>
  );
}
