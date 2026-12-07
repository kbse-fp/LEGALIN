import { ArrowRight, GitCompareArrows } from "lucide-react";
import { useEffect, useState } from "react";
import { api } from "../../api/client";
import type { Status } from "../../api/types";
import { ButtonLink, Hero, PageSection, StatusStamp, type HeroStat } from "../../components";
import { DASAR_HUKUM } from "./dasarHukum";
import styles from "./Intro.module.css";

export interface IntroProps {
  hrefPeriksa: string;
  hrefBandingkan: string;
}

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

const CONTOH_HASIL: { nama: string; status: Status; catatan: string }[] = [
  {
    nama: "Nomor Induk Berusaha (NIB)",
    status: "wajib",
    catatan: "PP 28/2025, Lampiran I.L No. 14 · Ps. 131 ayat (1)",
  },
  {
    nama: "KKPR, PL, PBG, dan SLF",
    status: "belum_dapat_ditentukan",
    catatan: "Lengkapi: apakah berada di gedung bersama berizin?",
  },
  {
    nama: "Sertifikat Halal",
    status: "tidak_wajib",
    catatan: "PP 42/2024 jo. PP 40/2026 · Berlaku 18 Oktober 2028",
  },
];

/** The home page hero: what LEGALIN is, and a worked example of the output. */
export function Intro({ hrefPeriksa, hrefBandingkan }: IntroProps) {
  const fakta = useJumlahFakta();
  const stats: HeroStat[] = [
    ...(fakta !== null ? [{ nilai: String(fakta), label: "fakta regulasi" }] : []),
    { nilai: String(DASAR_HUKUM.length), label: "sumber hukum" },
    { nilai: "3", label: "status kepastian" },
  ];
  return (
    <Hero
      eyebrow="Sistem Berbasis Pengetahuan · PP 28/2025"
      title="Kewajiban Perizinan"
      subtitle="Usaha Makanan & Minuman"
      lead="Ketahui izin apa saja yang wajib dimiliki warung, kafe, katering, atau usaha roti Anda, lengkap dengan alasan terurut dan pasal peraturannya."
      actions={
        <>
          <ButtonLink variant="accent" href={hrefPeriksa}>
            Mulai pemeriksaan
            <ArrowRight size={18} aria-hidden="true" />
          </ButtonLink>
          <ButtonLink variant="ghostLight" href={hrefBandingkan}>
            <GitCompareArrows size={18} aria-hidden="true" />
            Bandingkan dua profil
          </ButtonLink>
        </>
      }
      stats={stats}
      preview={
        <aside className={styles.contoh} aria-label="Contoh ringkasan hasil">
          <div className={styles.contohKepala}>
            <span className={styles.contohJudul}>Contoh hasil · Warung 56102 Mikro</span>
            <span className={styles.contohMeta}>Modal Rp200 jt</span>
          </div>
          <ul className={styles.contohDaftar}>
            {CONTOH_HASIL.map((c) => (
              <li key={c.nama} className={styles.contohBaris}>
                <div className={styles.contohInfo}>
                  <span className={styles.contohNama}>{c.nama}</span>
                  <span className={styles.contohSitasi}>{c.catatan}</span>
                </div>
                <StatusStamp status={c.status} />
              </li>
            ))}
          </ul>
          <div className={styles.contohKaki}>
            <a href={hrefPeriksa} className={styles.contohTautan}>
              Periksa profil usaha Anda
              <ArrowRight size={15} aria-hidden="true" />
            </a>
          </div>
        </aside>
      }
    />
  );
}

const CARA = [
  {
    nomor: "01",
    judul: "Isi profil usaha",
    teks: "Pilih kegiatan (KBLI 2025 atau 2020), isi modal dan hasil penjualan, lalu jawab pertanyaan singkat.",
  },
  {
    nomor: "02",
    judul: "Periksa kewajiban",
    teks: "Mesin penalaran SWI-Prolog mencocokkan profil dengan aturan regulasi, dokumen demi dokumen.",
  },
  {
    nomor: "03",
    judul: "Telusuri dasarnya",
    teks: "Setiap status menunjuk pasal peraturan. Data yang kurang diminta sekali tanpa tebakan.",
  },
];

/** "Cara kerja": three numbered rows. */
export function CaraKerja() {
  return (
    <PageSection
      id="cara-kerja"
      nomor="§ 1"
      eyebrow="Cara kerja"
      title="Tiga langkah menuju kepastian"
      tone="paper"
    >
      <ol className={styles.baris}>
        {CARA.map(({ nomor, judul, teks }) => (
          <li key={judul} className={styles.cara}>
            <span className={styles.nomor} aria-hidden="true">
              {nomor}
            </span>
            <h3 className={styles.kartuJudul}>{judul}</h3>
            <p className={styles.kartuTeks}>{teks}</p>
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

/** The three statuses, explained with their stamps, as a legend. */
export function TigaStatus() {
  return (
    <PageSection
      id="tiga-status"
      nomor="§ 2"
      eyebrow="Transparansi"
      title="Tiga status, tanpa tebakan"
      intro="Setiap dokumen mendapat satu dari tiga status. Jika data belum cukup, LEGALIN mengatakannya terus terang."
      tone="canvas"
    >
      <ul className={styles.baris}>
        {STATUS.map(({ status, teks }) => (
          <li key={status} className={styles.status}>
            <StatusStamp status={status} />
            <p className={styles.kartuTeks}>{teks}</p>
          </li>
        ))}
      </ul>
    </PageSection>
  );
}

/* Categories and document names from docs/DATABASE.md ("Document IDs in scope"). */
const CAKUPAN = [
  {
    nomor: "01",
    judul: "Perizinan berusaha",
    teks: "Mengikuti tingkat risiko kegiatan dan skala usaha.",
    contoh: ["NIB", "Sertifikat Standar", "Izin"],
  },
  {
    nomor: "02",
    judul: "Persyaratan dasar",
    teks: "Tempat dan bangunan usaha, kecuali di gedung bersama yang sudah berizin.",
    contoh: ["KKPR", "Persetujuan Lingkungan", "PBG", "SLF"],
  },
  {
    nomor: "03",
    judul: "Perizinan pendukung",
    teks: "PB UMKU yang melekat pada kegiatan tertentu.",
    contoh: ["SLHS", "Label HSP", "SPP-IRT", "SKPL", "NKV"],
  },
  {
    nomor: "04",
    judul: "Sertifikat halal",
    teks: "Mengikuti jadwal penahapan kewajiban pada tanggal pemeriksaan.",
    contoh: ["Sertifikat Halal"],
  },
];

/** What the check covers: four groups of documents, as an index. */
export function Cakupan() {
  return (
    <PageSection
      id="cakupan"
      nomor="§ 3"
      eyebrow="Cakupan"
      title="Empat kelompok dokumen yang diperiksa"
      tone="paper"
    >
      <ul className={styles.baris}>
        {CAKUPAN.map(({ nomor, judul, teks, contoh }) => (
          <li key={judul} className={styles.cakupan}>
            <span className={styles.nomor} aria-hidden="true">
              {nomor}
            </span>
            <div className={styles.cakupanIsi}>
              <h3 className={styles.kartuJudul}>{judul}</h3>
              <p className={styles.kartuTeks}>{teks}</p>
            </div>
            <ul className={styles.label} aria-label={`Dokumen ${judul}`}>
              {contoh.map((c) => (
                <li key={c}>{c}</li>
              ))}
            </ul>
          </li>
        ))}
      </ul>
    </PageSection>
  );
}

/** The regulations LEGALIN reads, as a ruled register. */
export function DasarHukum() {
  return (
    <PageSection
      id="dasar-hukum"
      nomor="§ 4"
      eyebrow="Rujukan"
      title="Dasar hukum yang digunakan"
      intro="Setiap fakta dalam basis pengetahuan diambil dari teks peraturan berikut dan dicatat sumbernya."
      tone="canvas"
    >
      <ul className={styles.baris}>
        {DASAR_HUKUM.map((d) => (
          <li key={d.dokumen} className={styles.dasarItem}>
            <span className={styles.dasarDokumen}>{d.dokumen}</span>
            <span className={styles.dasarUntuk}>{d.untuk}</span>
          </li>
        ))}
      </ul>
    </PageSection>
  );
}

/** Closing band of the home page that leads to the check, set off by a cut line. */
export function AjakanPeriksa({ hrefPeriksa }: { hrefPeriksa: string }) {
  return (
    <section className={styles.ajakan} aria-labelledby="ajakan-judul">
      <div className={styles.ajakanInner}>
        <div className={styles.ajakanTeksBlok}>
          <h2 id="ajakan-judul" className={styles.ajakanJudul}>
            Siap memeriksa usaha Anda?
          </h2>
          <p className={styles.ajakanTeks}>
            Cukup beberapa menit. Data yang Anda isi tidak disimpan setelah pemeriksaan selesai.
          </p>
        </div>
        <ButtonLink variant="accent" href={hrefPeriksa}>
          Mulai pemeriksaan
          <ArrowRight size={18} aria-hidden="true" />
        </ButtonLink>
      </div>
    </section>
  );
}
