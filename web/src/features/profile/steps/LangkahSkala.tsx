import { Field, MoneyInput } from "../../../components";
import { fieldId } from "../fieldIds";
import styles from "./langkah.module.css";
import type { LangkahProps } from "./types";

/** Step 2: capital and annual sales, which decide the business scale. */
export function LangkahSkala({ idPrefix, profil, dispatch, kesalahan }: LangkahProps) {
  return (
    <div className={styles.tumpuk}>
      <Field
        id={fieldId.modal(idPrefix)}
        label="Modal usaha"
        hint="Di luar tanah dan bangunan. Menentukan skala usaha dan tingkat risiko. Kosongkan jika belum tahu."
        error={kesalahan.modal}
      >
        {({ id, describedBy, invalid }) => (
          <MoneyInput
            id={id}
            value={profil.modal}
            onChange={(nilai) => dispatch({ type: "setModal", nilai })}
            describedBy={describedBy}
            invalid={invalid}
          />
        )}
      </Field>
      <Field
        id={fieldId.omzet(idPrefix)}
        label="Hasil penjualan tahunan"
        hint="Menentukan jadwal kewajiban sertifikat halal. Kosongkan jika belum tahu."
        error={kesalahan.omzet}
      >
        {({ id, describedBy, invalid }) => (
          <MoneyInput
            id={id}
            value={profil.omzet}
            onChange={(nilai) => dispatch({ type: "setOmzet", nilai })}
            describedBy={describedBy}
            invalid={invalid}
          />
        )}
      </Field>
    </div>
  );
}
