import type { Alasan } from "../../api/types";
import { Citation } from "./Citation";
import { LABEL_JENIS_ALASAN } from "./format";
import styles from "./ReasonChain.module.css";

/**
 * The reasons behind one document: one short chain per activity or rule,
 * each an ordered list of steps with their citations.
 */
export function ReasonChain({ alasan }: { alasan: Alasan[] }) {
  if (alasan.length === 0) return null;
  return (
    <div className={styles.chains}>
      {alasan.map((a, i) => (
        <section key={`${a.jenis}-${a.kegiatan ?? ""}-${i}`} className={styles.chain}>
          <h4 className={styles.judul}>
            {LABEL_JENIS_ALASAN[a.jenis] ?? a.jenis}
            {a.kegiatan && <span className={styles.kegiatan}> · KBLI {a.kegiatan}</span>}
          </h4>
          {a.langkah.length > 0 ? (
            <ol className={styles.langkah}>
              {a.langkah.map((l, j) => (
                <li key={j}>
                  <span>{l.teks}</span>
                  <Citation sumber={l.sumber} />
                </li>
              ))}
            </ol>
          ) : (
            a.jenis === "tidak_ada_aturan_pemicu" && (
              <p className={styles.kosong}>
                Tidak ada aturan dalam basis pengetahuan yang mewajibkan dokumen ini untuk profil
                Anda.
              </p>
            )
          )}
        </section>
      ))}
    </div>
  );
}
