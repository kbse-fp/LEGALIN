import type { Dispatch } from "react";
import { Callout } from "../../components";
import styles from "./ProfileForm.module.css";
import type { ProfilAction, ProfilForm } from "./profileState";
import { ReferensiGate } from "./ReferensiGate";
import { LangkahKegiatan, LangkahPertanyaan, LangkahSkala, type KesalahanField } from "./steps";
import type { Referensi } from "./useReferensi";

export interface ProfileFormProps {
  /** Prefix for element ids; must differ between forms on the same page. */
  idPrefix: string;
  judul: string;
  profil: ProfilForm;
  dispatch: Dispatch<ProfilAction>;
  referensi: Referensi;
  kesalahan?: KesalahanField;
  pesanError?: string | null;
}

/**
 * The whole profile on one sheet: the three wizard steps stacked. Used on the
 * compare page, where both profiles must be visible side by side.
 */
export function ProfileForm(props: ProfileFormProps) {
  const { idPrefix, judul, profil, dispatch, referensi, kesalahan = {}, pesanError } = props;
  const judulId = `${idPrefix}-judul`;
  return (
    <form
      className={styles.form}
      aria-labelledby={judulId}
      onSubmit={(e) => e.preventDefault()}
      noValidate
    >
      <h2 id={judulId}>{judul}</h2>
      {pesanError && <Callout tone="error">{pesanError}</Callout>}
      <ReferensiGate referensi={referensi}>
        {(kbli, pertanyaan) => {
          const p = { idPrefix, profil, dispatch, kbli, pertanyaan, kesalahan };
          return (
            <>
              <LangkahKegiatan {...p} />
              <LangkahSkala {...p} />
              <LangkahPertanyaan {...p} />
            </>
          );
        }}
      </ReferensiGate>
    </form>
  );
}
