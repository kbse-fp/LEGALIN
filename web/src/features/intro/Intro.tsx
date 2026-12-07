import { ArrowRight } from "lucide-react";
import { useEffect, useState } from "react";
import { api } from "../../api/client";
import type { Status } from "../../api/types";
import { ButtonLink, PageSection, StatusStamp } from "../../components";
import { DASAR_HUKUM } from "./dasarHukum";
import styles from "./Intro.module.css";

/** Number of regulation facts in the knowledge base, from GET /api/health. */
function useJumlahFakta(): number | null {
  const [jumlah, setJumlah] = useState<number | null>(null);
  useEffect(() => {
    let aktif = true;
    api
      .health()
      .then((h) => aktif && setJumlah(h.jumlah_fakta))
      .catch(() => {});
    return () => {
      aktif = false;
    };
  }, []);
  return jumlah;
}

/** The opening of the home page: what LEGALIN answers, in one sentence, and on what basis. */
export function Pembuka() {
  const fakta = useJumlahFakta();
  return (
    <div className={styles.pembuka}>
      <p className={styles.kicker}>Sistem pakar perizinan berusaha berbasis risiko</p>
      <h1 className={styles.judul}>
        Izin apa yang <mark>wajib</mark> dimiliki usaha makanan dan minuman Anda?
      </h1>
      <p className={styles.lead}>
        LEGALIN memeriksa profil usaha warung, kafe, katering, atau usaha roti terhadap peraturan
        perizinan, lalu menunjukkan pasal yang menjadi dasar setiap jawabannya.
      </p>
      <p className={styles.dasar}>
        {fakta !== null && <>Disusun dari {fakta} fakta peraturan · </>}
        {DASAR_HUKUM.length} sumber hukum · tanpa menebak
      </p>
    </div>
  );
}

const CARA = [
  {
    judul: "Isi profil usaha",
    teks: "Pilih kegiatan (KBLI), isi modal dan hasil penjualan, lalu jawab beberapa pertanyaan singkat. Yang belum Anda ketahui boleh dikosongkan.",
  },
  {
    judul: "Periksa kewajiban",
    teks: "Mesin penalaran mencocokkan profil dengan aturan, dokumen demi dokumen, dan memberi setiap dokumen satu status.",
  },
  {
    judul: "Telusuri dasarnya",
    teks: "Setiap status menunjuk pasal peraturannya. Data yang kurang diminta sekali, lalu hasilnya diperbarui.",
  },
];

/** § 1: how it works, three numbered steps separated by rules. */
export function CaraKerja() {
  return (
    <PageSection id="cara-kerja" nomor="1" label="Cara kerja" title="Tiga langkah, satu jawaban">
      <ol className={styles.cara}>
        {CARA.map(({ judul, teks }, i) => (
          <li key={judul} className={styles.caraItem}>
            <span className={styles.angka} aria-hidden="true">
              {i + 1}
            </span>
            <h3 className={styles.caraJudul}>{judul}</h3>
            <p className={styles.teks}>{teks}</p>
          </li>
        ))}
      </ol>
    </PageSection>
  );
}

/* Definitions from README.md ("What it does"). */
const STATUS: { status: Status; teks: string }[] = [
  {
    status: "wajib",
    teks: "Ada aturan yang mewajibkan dokumen ini untuk usaha Anda. Pasal yang mewajibkannya ditampilkan.",
  },
  {
    status: "belum_dapat_ditentukan",
    teks: "Masih ada data yang belum diketahui. LEGALIN menyebutkan apa yang perlu dilengkapi, tanpa menebak.",
  },
  {
    status: "tidak_wajib",
    teks: "Semua data yang dibutuhkan sudah diketahui, dan tidak ada aturan yang mewajibkan dokumen ini.",
  },
];

/** § 2: the three statuses, each stamp beside its meaning. */
export function TigaStatus() {
  return (
    <PageSection
      id="tiga-status"
      nomor="2"
      label="Jawaban"
      title="Tiga status, tanpa tebakan"
      intro="Setiap dokumen mendapat satu dari tiga status. Jika data belum cukup, LEGALIN mengatakannya terus terang."
    >
      <dl className={styles.tabel}>
        {STATUS.map(({ status, teks }) => (
          <div key={status} className={styles.baris}>
            <dt className={styles.kolomKiri}>
              <StatusStamp status={status} />
            </dt>
            <dd className={styles.teks}>{teks}</dd>
          </div>
        ))}
      </dl>
    </PageSection>
  );
}

/* Groups and document names from docs/DATABASE.md ("Document IDs in scope"). */
const CAKUPAN = [
  {
    judul: "Perizinan berusaha",
    dokumen: "NIB, Sertifikat Standar, Izin",
    dasar: "Tingkat risiko kegiatan dan skala usaha",
  },
  {
    judul: "Persyaratan dasar",
    dokumen: "KKPR, Persetujuan Lingkungan, PBG, SLF",
    dasar: "Tempat usaha; dikecualikan di gedung bersama yang sudah berizin",
  },
  {
    judul: "Perizinan pendukung",
    dokumen: "SLHS, Label HSP, SPP-IRT, SKPL, NKV",
    dasar: "PB UMKU yang melekat pada kegiatan tertentu",
  },
  {
    judul: "Sertifikat halal",
    dokumen: "Sertifikat Halal",
    dasar: "Jadwal penahapan pada tanggal pemeriksaan",
  },
];

/** § 3: what the check covers, as a ruled table. */
export function Cakupan() {
  return (
    <PageSection id="cakupan" nomor="3" label="Cakupan" title="Empat kelompok dokumen">
      <div className={styles.gulir}>
        <table className={styles.tabelDok}>
          <thead>
            <tr>
              <th scope="col">Kelompok</th>
              <th scope="col">Dokumen</th>
              <th scope="col">Ditentukan oleh</th>
            </tr>
          </thead>
          <tbody>
            {CAKUPAN.map((c) => (
              <tr key={c.judul}>
                <th scope="row">{c.judul}</th>
                <td>{c.dokumen}</td>
                <td className={styles.redup}>{c.dasar}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </PageSection>
  );
}

/** § 4: the regulations LEGALIN reads, listed like a table of contents with leaders. */
export function DasarHukum() {
  return (
    <PageSection
      id="dasar-hukum"
      nomor="4"
      label="Rujukan"
      title="Dasar hukum yang digunakan"
      intro="Setiap fakta dalam basis pengetahuan diambil dari teks peraturan berikut dan dicatat sumbernya."
    >
      <ul className={styles.daftarIsi}>
        {DASAR_HUKUM.map((d) => (
          <li key={d.dokumen} className={styles.entri}>
            <span className={styles.entriDok}>{d.dokumen}</span>
            <span className={styles.titik} aria-hidden="true" />
            <span className={styles.entriUntuk}>{d.untuk}</span>
          </li>
        ))}
      </ul>
    </PageSection>
  );
}

/** Closing line of the home page that leads to the check. */
export function AjakanPeriksa({ hrefPeriksa }: { hrefPeriksa: string }) {
  return (
    <section className={styles.ajakan} aria-labelledby="ajakan-judul">
      <div className={styles.ajakanInner}>
        <h2 id="ajakan-judul" className={styles.ajakanJudul}>
          Siap memeriksa usaha Anda?
        </h2>
        <p className={styles.teks}>
          Cukup beberapa menit. Data yang Anda isi tidak disimpan setelah pemeriksaan selesai.
        </p>
        <ButtonLink href={hrefPeriksa}>
          Mulai pemeriksaan
          <ArrowRight size={18} aria-hidden="true" />
        </ButtonLink>
      </div>
    </section>
  );
}
