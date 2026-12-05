import { Plus, X } from "lucide-react";
import { useId, useMemo, useState } from "react";
import type { KbliItem, KegiatanInput, VersiKbli } from "../../api/types";
import { Button, inputClass } from "../../components";
import { fieldId } from "./fieldIds";
import styles from "./KbliPicker.module.css";
import { cariKbli, MAKS_KEGIATAN } from "./profileState";

export interface KbliPickerProps {
  idPrefix: string;
  daftar: KbliItem[];
  kegiatan: KegiatanInput[];
  pilihan: Record<string, string>;
  error?: string | null;
  onTambah: (k: KegiatanInput) => void;
  onHapus: (k: KegiatanInput) => void;
  onPilih: (kode2025: string, kodeLampiran: string) => void;
}

const VERSI: { nilai: VersiKbli; label: string }[] = [
  { nilai: "kbli2025", label: "KBLI 2025" },
  { nilai: "kbli2020", label: "KBLI 2020" },
];

function cocok(item: KbliItem, kata: string): boolean {
  const q = kata.trim().toLowerCase();
  return q === "" || item.kode.startsWith(q) || item.judul.toLowerCase().includes(q);
}

/**
 * KBLI picker from docs/DESIGN_SYSTEM.md: a version switch, a search box with
 * matching codes, up to five chosen activities, and the follow-up question for
 * KBLI 2025 codes that map to several Lampiran I codes.
 */
export function KbliPicker(props: KbliPickerProps) {
  const { idPrefix, daftar, kegiatan, pilihan, error, onTambah, onHapus, onPilih } = props;
  const [versi, setVersi] = useState<VersiKbli>("kbli2025");
  const [kata, setKata] = useState("");
  const hasilId = useId();
  const errorId = `${fieldId.kegiatan(idPrefix)}-error`;
  const penuh = kegiatan.length >= MAKS_KEGIATAN;

  const hasil = useMemo(
    () =>
      daftar.filter(
        (item) =>
          item.versi === versi &&
          cocok(item, kata) &&
          !kegiatan.some((k) => k.versi === item.versi && k.kode === item.kode),
      ),
    [daftar, versi, kata, kegiatan],
  );

  return (
    <div className={styles.picker}>
      <fieldset className={styles.versi}>
        <legend className={styles.label}>Kegiatan usaha (KBLI)</legend>
        <div className={styles.versiPilihan}>
          {VERSI.map((v) => (
            <label key={v.nilai} className={styles.versiOpsi}>
              <input
                type="radio"
                name={`${idPrefix}-versi`}
                checked={versi === v.nilai}
                onChange={() => setVersi(v.nilai)}
              />
              {v.label}
            </label>
          ))}
        </div>
      </fieldset>

      {kegiatan.length > 0 && (
        <ul className={styles.terpilih} aria-label="Kegiatan yang dipilih">
          {kegiatan.map((k) => {
            const item = cariKbli(daftar, k);
            return (
              <li key={`${k.versi}-${k.kode}`} className={styles.baris}>
                <div className={styles.barisAtas}>
                  <div>
                    <span className={styles.kode}>{k.kode}</span>{" "}
                    <span>{item?.judul ?? "Kode tidak dikenal"}</span>
                    <span className={styles.versiTag}>
                      {k.versi === "kbli2025" ? "KBLI 2025" : "KBLI 2020"}
                    </span>
                  </div>
                  <Button
                    variant="text"
                    onClick={() => onHapus(k)}
                    aria-label={`Hapus kegiatan ${k.kode}`}
                    className={styles.hapus}
                  >
                    <X size={18} aria-hidden="true" />
                  </Button>
                </div>
                {item?.pola === "pecah" && (
                  <fieldset className={styles.pecah}>
                    <legend>Usaha Anda lebih mirip yang mana?</legend>
                    {item.padanan.map((p, i) => (
                      <label key={p.kode} className={styles.pecahOpsi}>
                        <input
                          type="radio"
                          id={i === 0 ? fieldId.pilihan(idPrefix, k.kode) : undefined}
                          name={`${idPrefix}-pilihan-${k.kode}`}
                          checked={pilihan[k.kode] === p.kode}
                          onChange={() => onPilih(k.kode, p.kode)}
                        />
                        <span>
                          <span className={styles.kode}>{p.kode}</span> {p.judul}
                        </span>
                      </label>
                    ))}
                  </fieldset>
                )}
              </li>
            );
          })}
        </ul>
      )}

      <label htmlFor={fieldId.kegiatan(idPrefix)} className={styles.cariLabel}>
        {penuh ? "Batas lima kegiatan sudah tercapai" : "Tambah kegiatan: cari kode atau nama"}
      </label>
      <input
        id={fieldId.kegiatan(idPrefix)}
        type="search"
        className={inputClass}
        value={kata}
        disabled={penuh}
        placeholder="Contoh: 56303 atau kafe"
        autoComplete="off"
        onChange={(e) => setKata(e.target.value)}
        aria-controls={hasilId}
        aria-describedby={error ? errorId : undefined}
        aria-invalid={error ? true : undefined}
      />
      {!penuh && (
        <ul id={hasilId} className={styles.hasil} aria-label="Kode KBLI yang cocok">
          {hasil.length === 0 && <li className={styles.kosong}>Tidak ada kode yang cocok.</li>}
          {hasil.map((item) => (
            <li key={item.kode}>
              <button
                type="button"
                className={styles.opsi}
                onClick={() => {
                  onTambah({ versi: item.versi, kode: item.kode });
                  setKata("");
                }}
              >
                <Plus size={16} aria-hidden="true" />
                <span className={styles.kode}>{item.kode}</span>
                <span>{item.judul}</span>
              </button>
            </li>
          ))}
        </ul>
      )}
      {error && (
        <p id={errorId} className={styles.error}>
          {error}
        </p>
      )}
    </div>
  );
}
