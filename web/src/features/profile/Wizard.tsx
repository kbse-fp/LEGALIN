import { ArrowLeft, ArrowRight, Search } from "lucide-react";
import { useEffect, useRef, type Dispatch, type FormEvent } from "react";
import { Button, Callout } from "../../components";
import type { ProfilAction, ProfilForm } from "./profileState";
import { ReferensiGate } from "./ReferensiGate";
import { LANGKAH_INPUT } from "./langkah";
import type { KesalahanField } from "./steps";
import type { Referensi } from "./useReferensi";
import styles from "./Wizard.module.css";

export interface WizardProps {
  idPrefix: string;
  /** 0, 1, or 2: which input step is shown. */
  langkah: number;
  onLangkah: (langkah: number) => void;
  profil: ProfilForm;
  dispatch: Dispatch<ProfilAction>;
  referensi: Referensi;
  kesalahan: KesalahanField;
  pesanError?: string | null;
  /** Checks whether the current step may be left; returns false to stay. */
  bolehLanjut: (langkah: number) => boolean;
  onPeriksa: () => void;
  sedangMemuat: boolean;
}

/** The profile one step at a time, with back and next buttons. */
export function Wizard(props: WizardProps) {
  const { idPrefix, langkah, onLangkah, profil, dispatch, referensi, kesalahan, pesanError } =
    props;
  const { bolehLanjut, onPeriksa, sedangMemuat } = props;
  const judulRef = useRef<HTMLHeadingElement>(null);
  const pertama = useRef(true);
  const terakhir = langkah === LANGKAH_INPUT.length - 1;
  const step = LANGKAH_INPUT[langkah] ?? LANGKAH_INPUT[0];
  const judulId = `${idPrefix}-langkah-judul`;

  // Move focus to the new step's heading, so keyboard and screen-reader users follow along.
  useEffect(() => {
    if (pertama.current) {
      pertama.current = false;
      return;
    }
    judulRef.current?.focus();
  }, [langkah]);

  function kirim(e: FormEvent) {
    e.preventDefault();
    if (!bolehLanjut(langkah)) return;
    if (terakhir) onPeriksa();
    else onLangkah(langkah + 1);
  }

  return (
    <form className={styles.wizard} aria-labelledby={judulId} onSubmit={kirim} noValidate>
      <header className={styles.kepala}>
        <p className={styles.nomor}>
          Langkah {langkah + 1} dari {LANGKAH_INPUT.length + 1}
        </p>
        <h2 id={judulId} ref={judulRef} tabIndex={-1} className={styles.judul}>
          {step.judul}
        </h2>
        <p className={styles.intro}>{step.intro}</p>
      </header>

      {pesanError && <Callout tone="error">{pesanError}</Callout>}

      <ReferensiGate referensi={referensi}>
        {(kbli, pertanyaan) => (
          <step.Isi
            idPrefix={idPrefix}
            profil={profil}
            dispatch={dispatch}
            kbli={kbli}
            pertanyaan={pertanyaan}
            kesalahan={kesalahan}
          />
        )}
      </ReferensiGate>

      <div className={styles.aksi}>
        {langkah > 0 ? (
          <Button variant="secondary" onClick={() => onLangkah(langkah - 1)}>
            <ArrowLeft size={18} aria-hidden="true" />
            Kembali
          </Button>
        ) : (
          <span />
        )}
        <Button type="submit" disabled={sedangMemuat || referensi.status !== "siap"}>
          {terakhir ? (
            <>
              <Search size={18} aria-hidden="true" />
              {sedangMemuat ? "Memeriksa…" : "Periksa kewajiban"}
            </>
          ) : (
            <>
              Lanjut
              <ArrowRight size={18} aria-hidden="true" />
            </>
          )}
        </Button>
      </div>
    </form>
  );
}
