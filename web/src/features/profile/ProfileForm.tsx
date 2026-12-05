import type { Dispatch, FormEvent } from "react";
import { Button, Callout, Field, inputClass, MoneyInput, TriStateQuestion } from "../../components";
import { fieldId } from "./fieldIds";
import { KbliPicker } from "./KbliPicker";
import styles from "./ProfileForm.module.css";
import type { ProfilAction, ProfilForm } from "./profileState";
import type { Referensi } from "./useReferensi";

/** Field errors keyed by API field path: "kegiatan", "modal", "omzet", "tanggal_periksa", "jawaban.x". */
export type KesalahanField = Record<string, string | undefined>;

export interface ProfileFormProps {
  /** Prefix for element ids; must differ between forms on the same page. */
  idPrefix: string;
  judul: string;
  profil: ProfilForm;
  dispatch: Dispatch<ProfilAction>;
  referensi: Referensi;
  kesalahan?: KesalahanField;
  /** Message for the error banner at the top of the form (API errors). */
  pesanError?: string | null;
  /** When given, the form shows its own submit button. */
  onSubmit?: () => void;
  submitLabel?: string;
  sedangMemuat?: boolean;
}

/** The business profile form (docs/DESIGN_SYSTEM.md, "Layout" and "Components"). */
export function ProfileForm(props: ProfileFormProps) {
  const { idPrefix, judul, profil, dispatch, referensi, kesalahan = {}, pesanError } = props;
  const { onSubmit, submitLabel = "Periksa kewajiban", sedangMemuat = false } = props;
  const judulId = `${idPrefix}-judul`;

  function kirim(e: FormEvent) {
    e.preventDefault();
    onSubmit?.();
  }

  return (
    <form className={styles.form} aria-labelledby={judulId} onSubmit={kirim} noValidate>
      <h2 id={judulId}>{judul}</h2>

      {pesanError && <Callout tone="error">{pesanError}</Callout>}

      {referensi.status === "memuat" && <p className={styles.muted}>Memuat daftar KBLI…</p>}
      {referensi.status === "gagal" && (
        <Callout tone="error" title="Daftar KBLI belum dapat dimuat">
          <p>{referensi.pesan}</p>
          <div>
            <Button variant="secondary" onClick={referensi.muatUlang}>
              Coba lagi
            </Button>
          </div>
        </Callout>
      )}
      {referensi.status === "siap" && (
        <>
          <KbliPicker
            idPrefix={idPrefix}
            daftar={referensi.kbli}
            kegiatan={profil.kegiatan}
            pilihan={profil.pilihan_kbli}
            error={kesalahan.kegiatan}
            onTambah={(kegiatan) => dispatch({ type: "tambahKegiatan", kegiatan })}
            onHapus={(k) => dispatch({ type: "hapusKegiatan", versi: k.versi, kode: k.kode })}
            onPilih={(kode2025, kodeLampiran) =>
              dispatch({ type: "pilihKbli", kode2025, kodeLampiran })
            }
          />

          <Field
            id={fieldId.modal(idPrefix)}
            label="Modal usaha"
            hint="Tidak termasuk tanah dan bangunan. Kosongkan jika belum tahu."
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
            hint="Dipakai untuk jadwal sertifikat halal. Kosongkan jika belum tahu."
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

          {referensi.pertanyaan
            .filter((p) => p.atribut !== "pilih_kbli")
            .map((p) => (
              <TriStateQuestion
                key={p.atribut}
                id={fieldId.jawaban(idPrefix, p.atribut)}
                label={p.teks}
                hint={p.penjelasan}
                value={profil.jawaban[p.atribut] ?? null}
                onChange={(nilai) => dispatch({ type: "setJawaban", atribut: p.atribut, nilai })}
              />
            ))}

          <Field
            id={fieldId.tanggal(idPrefix)}
            label="Tanggal pemeriksaan"
            hint="Kewajiban dihitung sesuai aturan yang berlaku pada tanggal ini."
            error={kesalahan.tanggal_periksa}
          >
            {({ id, describedBy, invalid }) => (
              <input
                id={id}
                type="date"
                className={inputClass}
                value={profil.tanggal_periksa}
                onChange={(e) => dispatch({ type: "setTanggal", tanggal: e.target.value })}
                aria-describedby={describedBy}
                aria-invalid={invalid || undefined}
              />
            )}
          </Field>
        </>
      )}

      {onSubmit && (
        <div className={styles.aksi}>
          <Button type="submit" disabled={sedangMemuat || referensi.status !== "siap"}>
            {sedangMemuat ? "Memeriksa…" : submitLabel}
          </Button>
        </div>
      )}
    </form>
  );
}
