import { RefreshCw } from "lucide-react";
import type { Dispatch } from "react";
import type { KbliItem, Pertanyaan } from "../../api/types";
import { Button, Field, MoneyInput, TriStateQuestion } from "../../components";
import type { ItemKurang } from "../results";
import styles from "./LengkapiData.module.css";
import { labelAtribut, tampilkanPertanyaan } from "./pertanyaanSingkat";
import type { ProfilAction, ProfilForm } from "./profileState";

export interface LengkapiDataProps {
  idPrefix: string;
  items: ItemKurang[];
  profil: ProfilForm;
  dispatch: Dispatch<ProfilAction>;
  kbli: KbliItem[];
  pertanyaan: Pertanyaan[];
  onPerbarui: () => void;
  /** Goes back to the activity step, for a missing activity. */
  onUbahKegiatan: () => void;
  sedangMemuat: boolean;
}

/**
 * Everything the result still needs, asked once, right above the documents.
 * The user answers here and presses "Perbarui hasil"; no trip back through
 * the steps.
 */
export function LengkapiData(props: LengkapiDataProps) {
  const { idPrefix, items, profil, dispatch, kbli, pertanyaan } = props;
  const { onPerbarui, onUbahKegiatan, sedangMemuat } = props;
  if (items.length === 0) return null;

  return (
    <section className={styles.panel} aria-labelledby={`${idPrefix}-lengkapi`}>
      <header className={styles.kepala}>
        <h3 id={`${idPrefix}-lengkapi`}>Lengkapi agar semua status dapat ditentukan</h3>
        <p className={styles.intro}>
          {items.length === 1 ? "Satu data lagi" : `${items.length} data lagi`} dibutuhkan. Isi di
          sini, lalu perbarui hasilnya.
        </p>
      </header>
      <ol className={styles.daftar}>
        {items.map((item) => (
          <li key={`${item.atribut}-${item.kode ?? ""}`} className={styles.item}>
            <span className={styles.dampak}>Menentukan {item.jumlah} dokumen</span>
            {isian(item)}
          </li>
        ))}
      </ol>
      <div className={styles.aksi}>
        <Button onClick={onPerbarui} disabled={sedangMemuat}>
          <RefreshCw size={18} aria-hidden="true" />
          {sedangMemuat ? "Memperbarui…" : "Perbarui hasil"}
        </Button>
      </div>
    </section>
  );

  // A render function, not a component: a component defined here would remount
  // on every render and the inputs would lose focus while typing.
  function isian(item: ItemKurang) {
    const id = `${idPrefix}-lengkapi-${item.atribut}${item.kode ? `-${item.kode}` : ""}`;
    switch (item.atribut) {
      case "skala":
        return (
          <Field id={id} label="Modal usaha" hint="Di luar tanah dan bangunan.">
            {({ id: fid, describedBy }) => (
              <MoneyInput
                id={fid}
                value={profil.modal}
                onChange={(nilai) => dispatch({ type: "setModal", nilai })}
                describedBy={describedBy}
              />
            )}
          </Field>
        );
      case "skala_kemudahan":
        return (
          <Field id={id} label="Hasil penjualan tahunan">
            {({ id: fid, describedBy }) => (
              <MoneyInput
                id={fid}
                value={profil.omzet}
                onChange={(nilai) => dispatch({ type: "setOmzet", nilai })}
                describedBy={describedBy}
              />
            )}
          </Field>
        );
      case "kegiatan":
        return (
          <div className={styles.baris}>
            <span className={styles.label}>{labelAtribut("kegiatan", pertanyaan)}</span>
            <Button variant="secondary" onClick={onUbahKegiatan}>
              Ubah kegiatan
            </Button>
          </div>
        );
      case "pilih_kbli": {
        const asal = kbli.find((k) => k.versi === "kbli2025" && k.kode === item.kode);
        if (!asal || !item.kode) return <span className={styles.label}>Pilih kode KBLI</span>;
        const kode = item.kode;
        return (
          <fieldset className={styles.pilihan}>
            <legend className={styles.label}>
              KBLI 2025 {kode}: usaha Anda lebih mirip yang mana?
            </legend>
            {asal.padanan.map((p) => (
              <label key={p.kode} className={styles.opsi}>
                <input
                  type="radio"
                  name={id}
                  checked={profil.pilihan_kbli[kode] === p.kode}
                  onChange={() =>
                    dispatch({ type: "pilihKbli", kode2025: kode, kodeLampiran: p.kode })
                  }
                />
                <span>
                  <strong>{p.kode}</strong> {p.judul}
                </span>
              </label>
            ))}
          </fieldset>
        );
      }
      default: {
        const p = pertanyaan.find((x) => x.atribut === item.atribut);
        const tampil = p ? tampilkanPertanyaan(p) : null;
        return (
          <TriStateQuestion
            id={id}
            label={tampil?.label ?? item.atribut}
            hint={tampil?.hint}
            detail={tampil?.detail}
            value={profil.jawaban[item.atribut] ?? null}
            onChange={(nilai) => dispatch({ type: "setJawaban", atribut: item.atribut, nilai })}
          />
        );
      }
    }
  }
}
