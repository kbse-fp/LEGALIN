import { useId, useState, type ReactNode } from "react";
import type { HasilEvaluasi, Status } from "../../api/types";
import { STATUS_URUTAN } from "../../api/types";
import { statusLabel } from "../../components";
import { Citation } from "./Citation";
import {
  formatTanggal,
  kalimatRingkasan,
  LABEL_KATEGORI,
  labelNilai,
  ringkasKegiatan,
} from "./format";
import { kelompokkan } from "./grouping";
import { LedgerRow } from "./LedgerRow";
import styles from "./ResultsView.module.css";

export interface ResultsViewProps {
  hasil: HasilEvaluasi;
  /** Heading text; defaults to "Hasil pemeriksaan". */
  judul?: string;
  /** Shown between the summary and the documents, such as the missing-information panel. */
  lengkapi?: ReactNode;
  /** Buttons at the top right of the summary, such as "Ubah jawaban". */
  aksi?: ReactNode;
}

type Saring = "semua" | Status;

/**
 * Clean civic ledger: a crisp summary header (counts, scale, activities),
 * optional missing-data panel, and documents grouped by category with filter chips.
 */
export function ResultsView({
  hasil,
  judul = "Hasil pemeriksaan",
  lengkapi,
  aksi,
}: ResultsViewProps) {
  const { usaha, kemudahan } = hasil.skala;
  const idDasar = useId();
  const [saring, setSaring] = useState<Saring>("semua");
  const [bawaanTerbuka, setBawaanTerbuka] = useState(false);
  const [overrideBuka, setOverrideBuka] = useState<Record<string, boolean>>({});
  const tampil =
    saring === "semua" ? hasil.dokumen : hasil.dokumen.filter((d) => d.status === saring);
  const semuaTerbuka =
    tampil.length > 0 && tampil.every((d) => overrideBuka[d.id] ?? bawaanTerbuka);
  let nomor = 0;

  function toggleSemua() {
    setBawaanTerbuka(!semuaTerbuka);
    setOverrideBuka({});
  }

  function toggleBaris(id: string) {
    setOverrideBuka((prev) => ({ ...prev, [id]: !(prev[id] ?? bawaanTerbuka) }));
  }

  return (
    <div className={styles.hasil}>
      <header className={styles.berkas}>
        <div className={styles.berkasKepala}>
          <div className={styles.judulBlok}>
            <h2 className={styles.judul}>{judul}</h2>
            <p className={styles.tanggal}>Per {formatTanggal(hasil.tanggal_periksa)}</p>
          </div>
          {aksi && <div className={styles.aksi}>{aksi}</div>}
        </div>

        <p className="visually-hidden">{kalimatRingkasan(hasil.dokumen.length, hasil.ringkasan)}</p>
        <ul className={styles.angka} aria-hidden="true">
          {STATUS_URUTAN.map((s) => (
            <li key={s} className={styles[`angka_${s}`]}>
              <span className={styles.angkaNilai}>{hasil.ringkasan[s]}</span>
              <span className={styles.angkaLabel}>{statusLabel(s)}</span>
            </li>
          ))}
        </ul>

        <dl className={styles.fakta}>
          <div>
            <dt>Skala usaha (dari modal)</dt>
            <dd>
              {usaha ? (
                <>
                  <span className={styles.nilai}>{labelNilai(usaha.nilai)}</span>
                  <span className={styles.muted}>{usaha.teks}</span>
                  <Citation sumber={usaha.sumber} />
                </>
              ) : (
                <span className={styles.muted}>Belum diketahui</span>
              )}
            </dd>
          </div>
          <div>
            <dt>Skala untuk jadwal halal (dari penjualan)</dt>
            <dd>
              {kemudahan ? (
                <>
                  <span className={styles.nilai}>{labelNilai(kemudahan.nilai)}</span>
                  <span className={styles.muted}>{kemudahan.teks}</span>
                  <Citation sumber={kemudahan.sumber} />
                </>
              ) : (
                <span className={styles.muted}>Belum diketahui</span>
              )}
            </dd>
          </div>
          {hasil.kegiatan.map((k) => (
            <div key={`${k.versi_input}-${k.kode_input}`} className={styles.lebar}>
              <dt>Kegiatan usaha</dt>
              <dd>
                <span className={styles.nilaiKegiatan}>
                  <span className={styles.kode}>{k.kode_lampiran ?? k.kode_input}</span> {k.judul}
                </span>
                <span className={styles.muted}>{ringkasKegiatan(k)}</span>
                {k.mulai_operasi && (
                  <span className={styles.mulai}>Mulai beroperasi: {k.mulai_operasi}.</span>
                )}
                {k.sumber && <Citation sumber={k.sumber} />}
              </dd>
            </div>
          ))}
        </dl>
      </header>

      {lengkapi}

      <section aria-label="Daftar dokumen" className={styles.dokumen}>
        <div className={styles.alatBar}>
          <div className={styles.saring} role="group" aria-label="Saring menurut status">
            {(["semua", ...STATUS_URUTAN] as Saring[]).map((s) => (
              <button
                key={s}
                type="button"
                className={styles.chip}
                data-status={s}
                aria-pressed={saring === s}
                onClick={() => setSaring(s)}
              >
                {s === "semua" ? "Semua" : statusLabel(s)}
                <span className={styles.chipJumlah}>
                  {s === "semua" ? hasil.dokumen.length : hasil.ringkasan[s]}
                </span>
              </button>
            ))}
          </div>
          {tampil.length > 0 && (
            <button type="button" className={styles.toggleSemua} onClick={toggleSemua}>
              {semuaTerbuka ? "Tutup semua alasan" : "Buka semua alasan"}
            </button>
          )}
        </div>

        {kelompokkan(tampil).map(([kategori, isi]) => (
          <section
            key={kategori}
            aria-labelledby={`${idDasar}-kat-${kategori}`}
            className={styles.kelompok}
          >
            <h3 id={`${idDasar}-kat-${kategori}`} className={styles.kelompokJudul}>
              {LABEL_KATEGORI[kategori]}
              <span className={styles.kelompokJumlah}>{isi.length} dokumen</span>
            </h3>
            <ul className={styles.ledger}>
              {isi.map((d) => (
                <LedgerRow
                  key={d.id}
                  dokumen={d}
                  nomor={++nomor}
                  terbuka={overrideBuka[d.id] ?? bawaanTerbuka}
                  onToggle={() => toggleBaris(d.id)}
                />
              ))}
            </ul>
          </section>
        ))}
        {tampil.length === 0 && (
          <p className={styles.muted}>Tidak ada dokumen dengan status ini.</p>
        )}
      </section>
    </div>
  );
}
