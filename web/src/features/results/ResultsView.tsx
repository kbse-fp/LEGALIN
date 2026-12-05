import { Scale } from "lucide-react";
import { useId, useState, type ReactNode } from "react";
import type { HasilEvaluasi, Status } from "../../api/types";
import { STATUS_URUTAN } from "../../api/types";
import { Ornament, statusLabel } from "../../components";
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
 * The result as a document: a certificate-style summary (counts, scale,
 * activities), then every document grouped by category, with a status filter.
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
  const tampil =
    saring === "semua" ? hasil.dokumen : hasil.dokumen.filter((d) => d.status === saring);
  let nomor = 0;

  return (
    <div className={styles.hasil}>
      <header className={styles.berkas}>
        <span className={`${styles.sudut} ${styles.kiriAtas}`} aria-hidden="true" />
        <span className={`${styles.sudut} ${styles.kananAtas}`} aria-hidden="true" />
        <span className={`${styles.sudut} ${styles.kiriBawah}`} aria-hidden="true" />
        <span className={`${styles.sudut} ${styles.kananBawah}`} aria-hidden="true" />
        <Scale className={styles.watermark} aria-hidden="true" strokeWidth={0.75} />

        <div className={styles.berkasKepala}>
          <span className={styles.segel} aria-hidden="true">
            <Scale size={22} strokeWidth={1.5} />
          </span>
          <div className={styles.judulBlok}>
            <h3 className={styles.judul}>{judul}</h3>
            <p className={styles.tanggal}>Per {formatTanggal(hasil.tanggal_periksa)}</p>
          </div>
          {aksi && <div className={styles.aksi}>{aksi}</div>}
        </div>
        <Ornament align="center" />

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

        {kelompokkan(tampil).map(([kategori, isi]) => (
          <section
            key={kategori}
            aria-labelledby={`${idDasar}-kat-${kategori}`}
            className={styles.kelompok}
          >
            <h4 id={`${idDasar}-kat-${kategori}`} className={styles.kelompokJudul}>
              {LABEL_KATEGORI[kategori]}
              <span className={styles.kelompokJumlah}>{isi.length} dokumen</span>
            </h4>
            <ul className={styles.ledger}>
              {isi.map((d) => (
                <LedgerRow key={d.id} dokumen={d} nomor={++nomor} />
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
