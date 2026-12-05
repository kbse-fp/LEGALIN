import { Field, inputClass, TriStateQuestion } from "../../../components";
import { fieldId } from "../fieldIds";
import { tampilkanPertanyaan } from "../pertanyaanSingkat";
import styles from "./langkah.module.css";
import type { LangkahProps } from "./types";

/** Step 3: the yes/no questions and the check date. */
export function LangkahPertanyaan({
  idPrefix,
  profil,
  dispatch,
  pertanyaan,
  kesalahan,
}: LangkahProps) {
  return (
    <div className={styles.tumpuk}>
      {pertanyaan
        .filter((p) => p.atribut !== "pilih_kbli")
        .map(tampilkanPertanyaan)
        .map((p) => (
          <TriStateQuestion
            key={p.atribut}
            id={fieldId.jawaban(idPrefix, p.atribut)}
            label={p.label}
            hint={p.hint}
            detail={p.detail}
            value={profil.jawaban[p.atribut] ?? null}
            onChange={(nilai) => dispatch({ type: "setJawaban", atribut: p.atribut, nilai })}
          />
        ))}
      <Field
        id={fieldId.tanggal(idPrefix)}
        label="Tanggal pemeriksaan"
        hint="Kewajiban dihitung menurut aturan yang berlaku pada tanggal ini."
        error={kesalahan.tanggal_periksa}
      >
        {({ id, describedBy, invalid }) => (
          <input
            id={id}
            type="date"
            className={`${inputClass} ${styles.tanggal}`}
            value={profil.tanggal_periksa}
            onChange={(e) => dispatch({ type: "setTanggal", tanggal: e.target.value })}
            aria-describedby={describedBy}
            aria-invalid={invalid || undefined}
          />
        )}
      </Field>
    </div>
  );
}
