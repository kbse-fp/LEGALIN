import { BookOpenText, FileSearch, ListChecks } from "lucide-react";
import { Hero, StatusStamp } from "../../components";
import styles from "./Intro.module.css";

/* Regulation names as kb/sources.pl writes them; "dipakai untuk" from README.md ("Knowledge sources"). */
const DASAR_HUKUM: { dokumen: string; untuk: string }[] = [
  { dokumen: "PP 28/2025", untuk: "Tingkat risiko, dokumen perizinan, persyaratan dasar, PB UMKU" },
  { dokumen: "PP 7/2021", untuk: "Skala usaha dari modal dan hasil penjualan" },
  {
    dokumen: "PP 42/2024 sebagaimana diubah dengan PP 40/2026",
    untuk: "Jadwal kewajiban sertifikat halal",
  },
  { dokumen: "Peraturan BPOM 4/2024", untuk: "SPP-IRT untuk pangan industri rumah tangga" },
  { dokumen: "Tabel Konversi KBLI 2020-2025 (BPS 2026)", untuk: "Padanan kode KBLI 2025" },
];

const LANGKAH = [
  {
    Icon: ListChecks,
    judul: "Isi profil usaha",
    teks: "Kegiatan (KBLI), modal, dan beberapa pertanyaan.",
  },
  {
    Icon: FileSearch,
    judul: "Periksa kewajiban",
    teks: "Setiap dokumen diberi status yang jelas.",
  },
  {
    Icon: BookOpenText,
    judul: "Telusuri dasarnya",
    teks: "Setiap jawaban menunjuk pasal peraturannya.",
  },
];

/** Opening of the check page: what LEGALIN does, how to use it, and which regulations it reads. */
export function Intro() {
  return (
    <Hero
      eyebrow="Perizinan berusaha berbasis risiko"
      title="Izin apa yang wajib dimiliki usaha makanan dan minuman Anda?"
      lead="LEGALIN memeriksa profil usaha Anda terhadap peraturan perizinan, lalu menjelaskan setiap jawaban beserta pasal yang menjadi dasarnya."
      aside={<ContohHasil />}
    >
      <ol className={styles.langkah}>
        {LANGKAH.map(({ Icon, judul, teks }, i) => (
          <li key={judul} className={styles.langkahItem}>
            <span className={styles.nomor} aria-hidden="true">
              <Icon size={18} strokeWidth={1.75} />
            </span>
            <span>
              <span className={styles.langkahJudul}>
                <span className="visually-hidden">Langkah {i + 1}: </span>
                {judul}
              </span>
              <span className={styles.langkahTeks}>{teks}</span>
            </span>
          </li>
        ))}
      </ol>
    </Hero>
  );
}

/** A small example ledger that shows what a result looks like. Not a real answer. */
function ContohHasil() {
  return (
    <figure className={styles.contoh}>
      <figcaption className={styles.contohJudul}>
        <span>Contoh hasil pemeriksaan</span>
        <span className={styles.contohSub}>Warung makan skala mikro</span>
      </figcaption>
      <ul className={styles.contohDaftar}>
        <li>
          <span>Nomor Induk Berusaha (NIB)</span>
          <StatusStamp status="wajib" />
        </li>
        <li>
          <span>Persetujuan Bangunan Gedung (PBG)</span>
          <StatusStamp status="belum_dapat_ditentukan" />
        </li>
        <li>
          <span>Sertifikat Laik Higiene Sanitasi (SLHS)</span>
          <StatusStamp status="tidak_wajib" />
        </li>
      </ul>
      <p className={styles.contohKutipan}>
        “Risiko menengah rendah mewajibkan NIB.”
        <span>PP 28/2025, Pasal 131 ayat (1)</span>
      </p>
    </figure>
  );
}

/** The regulations LEGALIN reads, shown under the workspace. */
export function DasarHukum() {
  return (
    <section aria-labelledby="judul-dasar-hukum" className={styles.dasar}>
      <h2 id="judul-dasar-hukum">Dasar hukum yang digunakan</h2>
      <ul className={styles.dasarDaftar}>
        {DASAR_HUKUM.map((d) => (
          <li key={d.dokumen}>
            <span className={styles.dasarDokumen}>{d.dokumen}</span>
            <span className={styles.dasarUntuk}>{d.untuk}</span>
          </li>
        ))}
      </ul>
    </section>
  );
}
