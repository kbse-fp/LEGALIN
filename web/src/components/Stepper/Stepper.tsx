import { Check } from "lucide-react";
import styles from "./Stepper.module.css";

export interface StepperProps {
  langkah: string[];
  /** Index of the current step, from 0. */
  aktif: number;
  /** When given, earlier steps can be pressed to go back to them. */
  onPilih?: (index: number) => void;
}

/** Progress through the check, from docs/DESIGN_SYSTEM.md ("Stepper"). */
export function Stepper({ langkah, aktif, onPilih }: StepperProps) {
  return (
    <ol className={styles.stepper} aria-label="Langkah pemeriksaan">
      {langkah.map((label, i) => {
        const status = i < aktif ? "selesai" : i === aktif ? "aktif" : "nanti";
        const isi = (
          <>
            <span className={styles.bulat} aria-hidden="true">
              {i + 1}
              {status === "selesai" && <Check size={14} strokeWidth={2.5} />}
            </span>
            <span className={styles.label}>
              <span className="visually-hidden">
                Langkah {i + 1}
                {status === "selesai" ? " (selesai)" : ""}:{" "}
              </span>
              {label}
            </span>
          </>
        );
        return (
          <li
            key={label}
            className={`${styles.item} ${styles[status]}`}
            aria-current={status === "aktif" ? "step" : undefined}
          >
            {status === "selesai" && onPilih ? (
              <button type="button" className={styles.tombol} onClick={() => onPilih(i)}>
                {isi}
              </button>
            ) : (
              <span className={styles.tombol}>{isi}</span>
            )}
          </li>
        );
      })}
    </ol>
  );
}
