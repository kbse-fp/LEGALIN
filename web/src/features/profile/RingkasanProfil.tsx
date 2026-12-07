import { CalendarDays, CircleDashed, ClipboardList, Coins, Store } from "lucide-react";
import type { KbliItem, Pertanyaan } from "../../api/types";
import { formatRupiah } from "../../components";
import { formatTanggal } from "../results";
import { cariKbli, type ProfilForm } from "./profileState";
import { tampilkanPertanyaan } from "./pertanyaanSingkat";
import styles from "./RingkasanProfil.module.css";

export interface RingkasanProfilProps {
  profil: ProfilForm;
  kbli: KbliItem[];
  pertanyaan: Pertanyaan[];
  /** Goes to the step that edits a part of the profile. */
  onUbah: (langkah: number) => void;
}

const JAWABAN = { ya: "Ya", tidak: "Tidak" } as const;

/**
 * The answers so far, beside the steps: what has been filled, what is still
 * unknown, and a way back to each part. Everything left unknown is fine.
 */
export function RingkasanProfil({ profil, kbli, pertanyaan, onUbah }: RingkasanProfilProps) {
  const daftar = pertanyaan.filter((p) => p.atribut !== "pilih_kbli").map(tampilkanPertanyaan);
  const dijawab = daftar.filter((p) => profil.jawaban[p.atribut] != null).length;

  return (
    <aside className={styles.ringkasan} aria-labelledby="ringkasan-judul">
      <h2 id="ringkasan-judul" className={styles.judul}>
        Ringkasan jawaban
      </h2>

      <section className={styles.bagian}>
        <header className={styles.kepala}>
          <Store size={16} aria-hidden="true" />
          <h3>Kegiatan</h3>
          <button type="button" className={styles.ubah} onClick={() => onUbah(0)}>
            Ubah
          </button>
        </header>
        {profil.kegiatan.length === 0 ? (
          <p className={styles.kosong}>Belum dipilih</p>
        ) : (
          <ul className={styles.daftar}>
            {profil.kegiatan.map((k) => (
              <li key={`${k.versi}-${k.kode}`}>
                <strong>{k.kode}</strong> {cariKbli(kbli, k)?.judul ?? ""}
                {profil.pilihan_kbli[k.kode] && (
                  <span className={styles.sub}> → {profil.pilihan_kbli[k.kode]}</span>
                )}
              </li>
            ))}
          </ul>
        )}
      </section>

      <section className={styles.bagian}>
        <header className={styles.kepala}>
          <Coins size={16} aria-hidden="true" />
          <h3>Skala usaha</h3>
          <button type="button" className={styles.ubah} onClick={() => onUbah(1)}>
            Ubah
          </button>
        </header>
        <dl className={styles.nilai}>
          <div>
            <dt>Modal</dt>
            <dd>
              {profil.modal === null ? (
                <span className={styles.kosong}>Belum diisi</span>
              ) : (
                formatRupiah(profil.modal)
              )}
            </dd>
          </div>
          <div>
            <dt>Penjualan tahunan</dt>
            <dd>
              {profil.omzet === null ? (
                <span className={styles.kosong}>Belum diisi</span>
              ) : (
                formatRupiah(profil.omzet)
              )}
            </dd>
          </div>
        </dl>
      </section>

      <section className={styles.bagian}>
        <header className={styles.kepala}>
          <ClipboardList size={16} aria-hidden="true" />
          <h3>Pertanyaan</h3>
          <button type="button" className={styles.ubah} onClick={() => onUbah(2)}>
            Ubah
          </button>
        </header>
        <p className={styles.meter}>
          <span
            className={styles.meterIsi}
            style={{ width: `${daftar.length ? (dijawab / daftar.length) * 100 : 0}%` }}
          />
        </p>
        <p className={styles.sub}>
          {dijawab} dari {daftar.length} dijawab
        </p>
        <ul className={styles.jawaban}>
          {daftar.map((p) => {
            const j = profil.jawaban[p.atribut];
            return (
              <li key={p.atribut}>
                <span>{p.label}</span>
                {j ? (
                  <strong className={styles.tanda}>{JAWABAN[j]}</strong>
                ) : (
                  <span className={styles.belum}>
                    <CircleDashed size={14} aria-hidden="true" />
                    Belum tahu
                  </span>
                )}
              </li>
            );
          })}
        </ul>
      </section>

      <section className={styles.bagian}>
        <header className={styles.kepala}>
          <CalendarDays size={16} aria-hidden="true" />
          <h3>Tanggal pemeriksaan</h3>
        </header>
        <p>{formatTanggal(profil.tanggal_periksa)}</p>
      </section>
    </aside>
  );
}
