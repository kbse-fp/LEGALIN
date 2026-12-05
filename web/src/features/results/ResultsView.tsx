import { useId } from "react";
import type { HasilEvaluasi } from "../../api/types";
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
  /** Jump to the form field for a missing item. */
  onIsi: (atribut: string, kode: string | null) => void;
  /** Heading level-1 text; the compare page passes "Sebelum" / "Sesudah". */
  judul?: string;
}

/** The results ledger: summary of scale and risk, then every document with its status. */
export function ResultsView({ hasil, onIsi, judul }: ResultsViewProps) {
  const { usaha, kemudahan } = hasil.skala;
  const idDasar = useId();
  return (
    <div className={styles.hasil}>
      <header className={styles.ringkas}>
        <h2>{judul ?? `Per ${formatTanggal(hasil.tanggal_periksa)}`}</h2>
        <p className={styles.jumlah}>{kalimatRingkasan(hasil.dokumen.length, hasil.ringkasan)}</p>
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
                <span className={styles.muted}>Belum diketahui. Isi modal usaha.</span>
              )}
            </dd>
          </div>
          <div>
            <dt>Skala untuk jadwal halal (dari hasil penjualan)</dt>
            <dd>
              {kemudahan ? (
                <>
                  <span className={styles.nilai}>{labelNilai(kemudahan.nilai)}</span>
                  <span className={styles.muted}>{kemudahan.teks}</span>
                  <Citation sumber={kemudahan.sumber} />
                </>
              ) : (
                <span className={styles.muted}>Belum diketahui. Isi hasil penjualan tahunan.</span>
              )}
            </dd>
          </div>
        </dl>
        <ul className={styles.kegiatan} aria-label="Kegiatan usaha">
          {hasil.kegiatan.map((k) => (
            <li key={`${k.versi_input}-${k.kode_input}`}>
              <p>
                <span className={styles.kode}>{k.kode_lampiran ?? k.kode_input}</span> {k.judul}
              </p>
              <p className={styles.muted}>{ringkasKegiatan(k)}</p>
              {k.mulai_operasi && <p>Mulai beroperasi: {k.mulai_operasi}.</p>}
              {k.sumber && <Citation sumber={k.sumber} />}
            </li>
          ))}
        </ul>
      </header>

      {kelompokkan(hasil.dokumen).map(([kategori, isi]) => (
        <section
          key={kategori}
          aria-labelledby={`${idDasar}-kat-${kategori}`}
          className={styles.kelompok}
        >
          <h3 id={`${idDasar}-kat-${kategori}`}>{LABEL_KATEGORI[kategori]}</h3>
          <ul className={styles.ledger}>
            {isi.map((d) => (
              <LedgerRow key={d.id} dokumen={d} onIsi={onIsi} />
            ))}
          </ul>
        </section>
      ))}
    </div>
  );
}
