import type { ReactNode } from "react";
import styles from "./Field.module.css";

export interface FieldIds {
  /** id for the control; the label points at it. */
  id: string;
  /** Value for the control's aria-describedby (hint and error), or undefined. */
  describedBy: string | undefined;
  invalid: boolean;
}

export interface FieldProps {
  id: string;
  label: string;
  hint?: ReactNode;
  error?: string | null;
  /** Renders the control with the ids it needs for accessibility. */
  children: (ids: FieldIds) => ReactNode;
}

/** Label above, control, hint, and error, linked with aria-describedby. */
export function Field({ id, label, hint, error, children }: FieldProps) {
  const hintId = hint ? `${id}-hint` : undefined;
  const errorId = error ? `${id}-error` : undefined;
  const describedBy = [hintId, errorId].filter(Boolean).join(" ") || undefined;
  return (
    <div className={styles.field}>
      <label htmlFor={id} className={styles.label}>
        {label}
      </label>
      {children({ id, describedBy, invalid: Boolean(error) })}
      {hint && (
        <p id={hintId} className={styles.hint}>
          {hint}
        </p>
      )}
      {error && (
        <p id={errorId} className={styles.error}>
          {error}
        </p>
      )}
    </div>
  );
}
