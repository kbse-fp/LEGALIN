import {
  ArrowRight,
  BadgeCheck,
  BookOpenText,
  Building2,
  ClipboardCheck,
  FileBadge,
  FileSearch,
  GitCompareArrows,
  ListChecks,
} from "lucide-react";
import { useEffect, useState } from "react";
import { api } from "../../api/client";
import type { Status } from "../../api/types";
import {
  ButtonLink,
  Hero,
  Ornament,
  PageSection,
  StatusStamp,
  type HeroStat,
} from "../../components";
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

/** The home page hero: what LEGALIN is, and the way in. */
export function Intro({ hrefPeriksa, hrefBandingkan }: IntroProps) {
  const fakta = useJumlahFakta();
  const stats: HeroStat[] = [
    ...(fakta !== null ? [{ nilai: String(fakta), label: "fakta dari teks peraturan" }] : []),
    { nilai: String(DASAR_HUKUM.length), label: "sumber hukum rujukan" },
    { nilai: "3", label: "status jawaban yang jelas" },
  ];
  return (
    <Hero
      eyebrow="SISTEM PAKAR PERIZINAN BERUSAHA"
      title="Kewajiban Perizinan"
      subtitle="Usaha Makanan dan Minuman"
      lead="Ketahui izin apa saja yang wajib dimiliki warung, kafe, katering, atau usaha roti Anda, lengkap dengan pasal peraturan yang menjadi dasarnya."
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
    />
  );
}

const CARA = [
  {
    Icon: ListChecks,
    judul: "Isi profil usaha",
    teks: "Pilih kegiatan (KBLI), isi modal dan hasil penjualan, lalu jawab beberapa pertanyaan singkat.",
  },
  {
    Icon: FileSearch,
    judul: "Periksa kewajiban",
    teks: "Mesin penalaran mencocokkan profil Anda dengan aturan, dokumen demi dokumen.",
  },
  {
    Icon: BookOpenText,
    judul: "Telusuri dasarnya",
    teks: "Setiap status menunjuk pasal peraturan. Data yang kurang diminta sekali saja.",
  },
];

/** "Cara kerja": three numbered cards. */
export function CaraKerja() {
  return (
    <PageSection
      id="cara-kerja"
      eyebrow="CARA KERJA"
      title="Tiga langkah menuju kepastian"
      tone="paper"
    >
      <ol className={styles.kartu3}>
        {CARA.map(({ Icon, judul, teks }, i) => (
          <li key={judul} className={styles.cara}>
            <span className={styles.romawi} aria-hidden="true">
              {["I", "II", "III"][i]}
            </span>
            <span className={styles.ikonBulat} aria-hidden="true">
              <Icon size={22} strokeWidth={1.5} />
            </span>
            <h3 className={styles.kartuJudul}>{judul}</h3>
            <p className={styles.kartuTeks}>{teks}</p>
          </li>
        ))}
      </ol>
    </PageSection>
  );
}

/* Definitions from README.md ("What it does"), worded like the general
   provisions (Ketentuan Umum) that open an Indonesian regulation. */
const STATUS: { status: Status; istilah: string; arti: string }[] = [
  {
    status: "wajib",
    istilah: "Wajib",
    arti: "adalah status bagi dokumen yang diharuskan oleh sedikitnya satu aturan untuk profil usaha Anda. Pasal yang mengharuskannya selalu disebutkan.",
  },
  {
    status: "belum_dapat_ditentukan",
    istilah: "Belum dapat ditentukan",
    arti: "adalah status bagi dokumen yang belum dapat diputuskan karena ada data yang belum diketahui. LEGALIN menyebutkan data yang perlu dilengkapi dan tidak menebak.",
  },
  {
    status: "tidak_wajib",
    istilah: "Tidak wajib",
    arti: "adalah status bagi dokumen yang tidak diharuskan oleh aturan mana pun, setelah semua data yang dibutuhkan diketahui.",
  },
];

/** The three statuses as the general provisions of a regulation: numbered definitions with their stamps. */
export function TigaStatus() {
  return (
    <PageSection
      id="tiga-status"
      eyebrow="JAWABAN"
      title="Tiga status, tanpa tebakan"
      intro="Setiap dokumen mendapat satu dari tiga status. Jika data belum cukup, LEGALIN mengatakannya terus terang."
    >
      <article className={styles.ketentuan} aria-labelledby="ketentuan-judul">
        <header className={styles.ketentuanKepala}>
          <p className={styles.bab}>Ketentuan umum</p>
          <h3 id="ketentuan-judul" className={styles.pasalJudul}>
            Pasal 1
          </h3>
          <p className={styles.pembuka}>Dalam pemeriksaan ini, yang dimaksud dengan:</p>
        </header>
        <ol className={styles.definisi}>
          {STATUS.map(({ status, istilah, arti }, i) => (
            <li key={status} className={styles.butir}>
              <span className={styles.angka} aria-hidden="true">
                {i + 1}.
              </span>
              <span className={styles.cap}>
                <StatusStamp status={status} />
              </span>
              <p className={styles.arti}>
                <strong>{istilah}</strong> {arti}
              </p>
            </li>
          ))}
        </ol>
      </article>
    </PageSection>
  );
}

/* Categories and document names from docs/DATABASE.md ("Document IDs in scope"). */
const CAKUPAN = [
  {
    Icon: FileBadge,
    judul: "Perizinan berusaha",
    teks: "Mengikuti tingkat risiko kegiatan dan skala usaha.",
    contoh: ["NIB", "Sertifikat Standar", "Izin"],
  },
  {
    Icon: Building2,
    judul: "Persyaratan dasar",
    teks: "Tempat dan bangunan usaha, kecuali di gedung bersama yang sudah berizin.",
    contoh: ["KKPR", "Persetujuan Lingkungan", "PBG", "SLF"],
  },
  {
    Icon: ClipboardCheck,
    judul: "Perizinan pendukung",
    teks: "PB UMKU yang melekat pada kegiatan tertentu.",
    contoh: ["SLHS", "Label HSP", "SPP-IRT", "SKPL", "NKV"],
  },
  {
    Icon: BadgeCheck,
    judul: "Sertifikat halal",
    teks: "Mengikuti jadwal penahapan kewajiban pada tanggal pemeriksaan.",
    contoh: ["Sertifikat Halal"],
  },
];

/** What the check covers: four groups of documents. */
export function Cakupan() {
  return (
    <PageSection
      id="cakupan"
      eyebrow="CAKUPAN"
      title="Empat kelompok dokumen yang diperiksa"
      tone="paper"
    >
      <ul className={styles.kartu4}>
        {CAKUPAN.map(({ Icon, judul, teks, contoh }) => (
          <li key={judul} className={styles.cakupan}>
            <span className={styles.ikonKotak} aria-hidden="true">
              <Icon size={22} strokeWidth={1.5} />
            </span>
            <h3 className={styles.kartuJudul}>{judul}</h3>
            <p className={styles.kartuTeks}>{teks}</p>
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

/** The regulations LEGALIN reads, as a band of cards. */
export function DasarHukum() {
  return (
    <PageSection
      id="dasar-hukum"
      eyebrow="RUJUKAN"
      title="Dasar hukum yang digunakan"
      intro="Setiap fakta dalam basis pengetahuan diambil dari teks peraturan berikut dan dicatat sumbernya."
    >
      <ul className={styles.dasar}>
        {DASAR_HUKUM.map((d) => (
          <li key={d.dokumen} className={styles.dasarItem}>
            <span className={styles.pasal} aria-hidden="true">
              §
            </span>
            <span className={styles.dasarDokumen}>{d.dokumen}</span>
            <span className={styles.kartuTeks}>{d.untuk}</span>
          </li>
        ))}
      </ul>
    </PageSection>
  );
}

/** Closing band of the home page that leads to the check. */
export function AjakanPeriksa({ hrefPeriksa }: { hrefPeriksa: string }) {
  return (
    <section className={styles.ajakan} aria-labelledby="ajakan-judul">
      <div className={styles.ajakanInner}>
        <h2 id="ajakan-judul" className={styles.ajakanJudul}>
          Siap memeriksa usaha Anda?
        </h2>
        <Ornament align="center" tone="onPrimary" />
        <p className={styles.ajakanTeks}>
          Cukup beberapa menit. Data yang Anda isi tidak disimpan setelah pemeriksaan selesai.
        </p>
        <ButtonLink variant="accent" href={hrefPeriksa}>
          Mulai pemeriksaan
          <ArrowRight size={18} aria-hidden="true" />
        </ButtonLink>
      </div>
    </section>
  );
}
