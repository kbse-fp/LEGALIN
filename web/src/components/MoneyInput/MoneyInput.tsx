import styles from "./MoneyInput.module.css";
import { formatAngka, parseRupiah } from "./money";

export interface MoneyInputProps {
  id: string;
  /** Integer rupiah, or null when unknown. */
  value: number | null;
  onChange: (value: number | null) => void;
  describedBy?: string;
  invalid?: boolean;
}

/**
 * Money input from docs/DESIGN_SYSTEM.md: fixed "Rp" prefix, digits grouped
 * with dots as the user types, the integer value kept without separators.
 * Empty means unknown, not zero.
 */
export function MoneyInput({ id, value, onChange, describedBy, invalid }: MoneyInputProps) {
  return (
    <div className={styles.wrap} data-invalid={invalid || undefined}>
      <span className={styles.prefix} aria-hidden="true">
        Rp
      </span>
      <input
        id={id}
        className={styles.input}
        inputMode="numeric"
        autoComplete="off"
        value={value === null ? "" : formatAngka(value)}
        onChange={(e) => onChange(parseRupiah(e.target.value))}
        aria-describedby={describedBy}
        aria-invalid={invalid || undefined}
      />
    </div>
  );
}
