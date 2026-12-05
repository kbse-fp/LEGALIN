import { ArrowDown, BookOpenText, FileSearch, GitCompareArrows, ListChecks } from "lucide-react";
import { useEffect, useState } from "react";
import { api } from "../../api/client";
import { Button, Hero, PageSection, type HeroStat } from "../../components";
import { DASAR_HUKUM } from "./dasarHukum";
import styles from "./Intro.module.css";

export interface IntroProps {
  onMulai: () => void;
  onBandingkan: () => void;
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

/** The hero of the check page: what LEGALIN is, and the way in. */
export function Intro({ onMulai, onBandingkan }: IntroProps) {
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
          <Button variant="accent" onClick={onMulai}>
            Mulai pemeriksaan
            <ArrowDown size={18} aria-hidden="true" />
          </Button>
          <Button variant="ghostLight" onClick={onBandingkan}>
            <GitCompareArrows size={18} aria-hidden="true" />
            Bandingkan dua profil
          </Button>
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

/** "Cara kerja": three short steps, shown above the check. */
export function CaraKerja() {
  return (
    <ol className={styles.cara}>
      {CARA.map(({ Icon, judul, teks }, i) => (
        <li key={judul} className={styles.caraItem}>
          <span className={styles.caraNomor} aria-hidden="true">
            {["I", "II", "III"][i]}
          </span>
          <span className={styles.caraIkon} aria-hidden="true">
            <Icon size={22} strokeWidth={1.5} />
          </span>
          <h3 className={styles.caraJudul}>{judul}</h3>
          <p className={styles.caraTeks}>{teks}</p>
        </li>
      ))}
    </ol>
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
      tone="paper"
    >
      <ul className={styles.dasar}>
        {DASAR_HUKUM.map((d) => (
          <li key={d.dokumen} className={styles.dasarItem}>
            <span className={styles.pasal} aria-hidden="true">
              §
            </span>
            <span className={styles.dasarDokumen}>{d.dokumen}</span>
            <span className={styles.dasarUntuk}>{d.untuk}</span>
          </li>
        ))}
      </ul>
    </PageSection>
  );
}
