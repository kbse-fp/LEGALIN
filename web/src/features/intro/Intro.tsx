import { ArrowRight, GitCompareArrows } from "lucide-react";
import type { CSSProperties, ReactNode } from "react";
import { useEffect, useState } from "react";
import { api } from "../../api/client";
import { EVALUASI_FIXTURE } from "../../api/mock/fixtures";
import type { Status } from "../../api/types";
import { Band, BingkaiAplikasi, ButtonLink, StatusStamp, TriStateQuestion } from "../../components";
import { ReasonChain, ResultsView } from "../results";
import { DASAR_HUKUM } from "./dasarHukum";
import styles from "./Intro.module.css";

/* The pictures of the app show the example from docs/API.md (a micro warung
   makan), labelled as an example. They render the real components. */
const CONTOH = EVALUASI_FIXTURE;
const CONTOH_NIB = CONTOH.dokumen.find((d) => d.id === "nib")?.alasan ?? [];

export interface HalamanLink {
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

/** The opening: espresso with a warm glow, the promise, and a picture of a real result. */
export function Pembuka({ hrefPeriksa, hrefBandingkan }: HalamanLink) {
  const fakta = useJumlahFakta();
  return (
    <Band
      id="pembuka"
      tone="dark"
      glow
      gambar="/images/latar-gelap.webp"
      layout="center"
      level={1}
      eyebrow="Sistem pakar perizinan berusaha"
      title="Kepastian izin untuk usaha makanan dan minuman."
      intro={
        <>
          Ketahui dokumen yang wajib dimiliki warung, kafe, katering, atau usaha roti Anda, lengkap
          dengan pasal yang menjadi dasarnya.
          {fakta !== null && (
            <span className={styles.fakta}>
              Disusun dari {fakta} fakta peraturan dan {DASAR_HUKUM.length} sumber hukum.
            </span>
          )}
        </>
      }
      aksi={
        <>
          <ButtonLink variant="light" href={hrefPeriksa}>
            Mulai pemeriksaan
            <ArrowRight size={16} aria-hidden="true" />
          </ButtonLink>
          <ButtonLink variant="outlineLight" href={hrefBandingkan}>
            <GitCompareArrows size={16} aria-hidden="true" />
            Bandingkan dua profil
          </ButtonLink>
        </>
      }
    >
      <div className={styles.layar}>
        <BingkaiAplikasi
          alamat="legalin · hasil pemeriksaan"
          keterangan="Contoh hasil pemeriksaan untuk warung makan skala mikro: tiga dokumen wajib, empat belum dapat ditentukan, delapan tidak wajib, masing-masing dengan pasal dasarnya."
          tinggi={620}
        >
          <ResultsView hasil={CONTOH} judul="Contoh hasil pemeriksaan" />
        </BingkaiAplikasi>
      </div>
    </Band>
  );
}

/* The three steps, each with a public-domain engraving (web/ASSETS.md). */
const LANGKAH: { gambar: string; judul: ReactNode; teks: string; href: "periksa" | "dasar" }[] = [
  {
    gambar: "/images/ilustrasi/pena-bulu.webp",
    judul: (
      <>
        Isi <em>profil</em> usaha
      </>
    ),
    teks: "Pilih kegiatan (KBLI), isi modal dan hasil penjualan, lalu jawab beberapa pertanyaan singkat. Yang belum Anda ketahui boleh dikosongkan.",
    href: "periksa",
  },
  {
    gambar: "/images/ilustrasi/timbangan.webp",
    judul: (
      <>
        Periksa <em>kewajiban</em>
      </>
    ),
    teks: "Mesin penalaran mencocokkan profil Anda dengan aturan, dokumen demi dokumen, dan memberi setiap dokumen satu status.",
    href: "periksa",
  },
  {
    gambar: "/images/ilustrasi/gulungan.webp",
    judul: (
      <>
        Telusuri <em>dasarnya</em>
      </>
    ),
    teks: "Setiap status menunjuk pasal peraturannya. Data yang kurang diminta sekali, lalu hasilnya diperbarui.",
    href: "dasar",
  },
];

/** Three steps on staggered white cards over a warm photo. */
export function LangkahKartu({ hrefPeriksa }: Pick<HalamanLink, "hrefPeriksa">) {
  return (
    <Band
      id="langkah"
      tone="dark"
      gambar="/images/latar-emas.webp"
      serif
      eyebrow="Mengapa LEGALIN"
      title={
        <>
          Tiga langkah, <em>satu jawaban.</em>
        </>
      }
      intro="Dari profil usaha Anda sampai pasal yang menjadi dasarnya, tanpa perlu membaca peraturan satu per satu."
    >
      <ol className={styles.kartuLangkah}>
        {LANGKAH.map((l, i) => (
          <li key={l.gambar} className={styles.kartu}>
            <span
              className={styles.ilustrasi}
              style={{ "--ilustrasi": `url("${l.gambar}")` } as CSSProperties}
              aria-hidden="true"
            />
            <h3 className={styles.kartuJudul}>
              <span className="visually-hidden">Langkah {i + 1}: </span>
              {l.judul}
            </h3>
            <p className={styles.kartuTeks}>{l.teks}</p>
            <a
              className={styles.panah}
              href={l.href === "periksa" ? hrefPeriksa : "#dasar-hukum"}
              aria-label={
                l.href === "periksa" ? "Mulai pemeriksaan" : "Lihat dasar hukum yang digunakan"
              }
            >
              <ArrowRight size={18} strokeWidth={1.5} aria-hidden="true" />
            </a>
          </li>
        ))}
      </ol>
    </Band>
  );
}

/** How it works, shown with two pictures of the real interface. */
export function CaraKerja({ hrefPeriksa }: Pick<HalamanLink, "hrefPeriksa">) {
  return (
    <Band
      id="cara-kerja"
      tone="light"
      eyebrow="Di dalam pemeriksaan"
      title="Pertanyaan singkat. Jawaban berikut pasalnya."
      intro="Pilih kegiatan usaha, isi modal dan hasil penjualan, lalu jawab beberapa pertanyaan singkat. Yang belum Anda ketahui boleh dikosongkan."
      aksi={
        <ButtonLink variant="secondary" href={hrefPeriksa}>
          Mulai pemeriksaan
        </ButtonLink>
      }
    >
      <div className={styles.dua}>
        <figure className={styles.contoh}>
          <BingkaiAplikasi
            nada="light"
            alamat="legalin · pertanyaan"
            keterangan="Pertanyaan singkat dengan pilihan Ya, Tidak, dan Belum tahu."
          >
            <div className={styles.contohIsi}>
              <TriStateQuestion
                id="contoh-gedung"
                label="Apakah usaha Anda berada di gedung bersama yang sudah berizin?"
                hint="Misalnya kios di mal, food court, atau ruko dalam kompleks."
                value={null}
                onChange={() => {}}
              />
              <TriStateQuestion
                id="contoh-halal"
                label="Apakah produk Anda termasuk yang wajib bersertifikat halal?"
                value="ya"
                onChange={() => {}}
              />
            </div>
          </BingkaiAplikasi>
          <figcaption className={styles.contohTeks}>
            <strong>Pertanyaan singkat.</strong> Ragu? Pilih “Belum tahu”. Hasilnya akan memberi
            tahu apa yang perlu dilengkapi.
          </figcaption>
        </figure>
        <figure className={styles.contoh}>
          <BingkaiAplikasi
            nada="light"
            alamat="legalin · dasar aturan"
            keterangan="Rantai alasan untuk NIB: skala usaha, tingkat risiko, dan pasal yang mewajibkannya, masing-masing dengan kutipan peraturan."
          >
            <div className={styles.contohIsi}>
              <ReasonChain alasan={CONTOH_NIB} />
            </div>
          </BingkaiAplikasi>
          <figcaption className={styles.contohTeks}>
            <strong>Setiap jawaban menunjuk pasalnya.</strong> Dari skala usaha, ke tingkat risiko,
            ke pasal yang mewajibkan dokumen itu.
          </figcaption>
        </figure>
      </div>
    </Band>
  );
}

/* Definitions from README.md ("What it does"). */
const STATUS: { status: Status; judul: string; teks: string }[] = [
  {
    status: "wajib",
    judul: "Ada aturan yang mewajibkan.",
    teks: "Pasal yang mewajibkannya selalu ditampilkan.",
  },
  {
    status: "belum_dapat_ditentukan",
    judul: "Datanya belum cukup.",
    teks: "LEGALIN menyebutkan apa yang perlu dilengkapi, tanpa menebak.",
  },
  {
    status: "tidak_wajib",
    judul: "Tidak ada aturan yang mewajibkan.",
    teks: "Semua data yang dibutuhkan sudah diketahui.",
  },
];

/** The three statuses, each stamp with its meaning, on espresso. */
export function TigaStatus() {
  return (
    <Band
      id="tiga-status"
      tone="dark"
      eyebrow="Jawaban"
      title="Tiga status, tanpa tebakan."
      intro="Setiap dokumen mendapat satu dari tiga status. Jika data belum cukup, LEGALIN mengatakannya terus terang."
    >
      <ul className={styles.tiga}>
        {STATUS.map((s) => (
          <li key={s.status} className={styles.status}>
            <StatusStamp status={s.status} />
            <h3 className={styles.statusJudul}>{s.judul}</h3>
            <p className={styles.statusTeks}>{s.teks}</p>
          </li>
        ))}
      </ul>
    </Band>
  );
}

/* Groups and document names from docs/DATABASE.md ("Document IDs in scope"). */
const CAKUPAN = [
  {
    judul: "Perizinan berusaha",
    dokumen: "NIB, Sertifikat Standar, Izin",
    dasar: "Mengikuti tingkat risiko kegiatan dan skala usaha.",
  },
  {
    judul: "Persyaratan dasar",
    dokumen: "KKPR, Persetujuan Lingkungan, PBG, SLF",
    dasar: "Tempat usaha; dikecualikan di gedung bersama yang sudah berizin.",
  },
  {
    judul: "Perizinan pendukung",
    dokumen: "SLHS, Label HSP, SPP-IRT, SKPL, NKV",
    dasar: "PB UMKU yang melekat pada kegiatan tertentu.",
  },
  {
    judul: "Sertifikat halal",
    dokumen: "Sertifikat Halal",
    dasar: "Mengikuti jadwal penahapan pada tanggal pemeriksaan.",
  },
];

/** What the check covers: four groups, set as text columns without boxes. */
export function Cakupan() {
  return (
    <Band
      id="cakupan"
      tone="cream"
      eyebrow="Cakupan"
      title="Empat kelompok dokumen yang diperiksa."
      intro="Setiap pemeriksaan menilai semua dokumen di bawah ini untuk profil usaha Anda."
    >
      <ul className={styles.empat}>
        {CAKUPAN.map((c, i) => (
          <li key={c.judul} className={styles.kelompok}>
            <span className={styles.nomor}>{String(i + 1).padStart(2, "0")}</span>
            <h3 className={styles.kelompokJudul}>{c.judul}</h3>
            <p className={styles.kelompokDok}>{c.dokumen}</p>
            <p className={styles.kelompokDasar}>{c.dasar}</p>
          </li>
        ))}
      </ul>
    </Band>
  );
}

/** The regulations LEGALIN reads, as a numbered list beside the title. */
export function DasarHukum() {
  return (
    <Band
      id="dasar-hukum"
      tone="light"
      eyebrow="Rujukan"
      title="Dasar hukum yang digunakan."
      intro={
        <ol className={styles.daftar}>
          {DASAR_HUKUM.map((d, i) => (
            <li key={d.dokumen} className={styles.butir}>
              <span className={styles.nomor}>{String(i + 1).padStart(2, "0")}</span>
              <span>
                <span className={styles.butirDok}>{d.dokumen}</span>
                <span className={styles.butirUntuk}>{d.untuk}</span>
              </span>
            </li>
          ))}
        </ol>
      }
    />
  );
}
