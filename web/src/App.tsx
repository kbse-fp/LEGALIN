import { AppShell, ButtonLink, type FooterKolom, type NavItem } from "./components";
import { DASAR_HUKUM } from "./features/intro";
import { useReferensi } from "./features/profile";
import { usePemeriksaan } from "./hooks/usePemeriksaan";
import { hrefRute, useRute, type Rute } from "./hooks/useRute";
import { CheckPage, ComparePage, HomePage } from "./pages";

const MENU: { rute: Rute; label: string }[] = [
  { rute: "beranda", label: "Beranda" },
  { rute: "periksa", label: "Pemeriksaan" },
  { rute: "bandingkan", label: "Bandingkan" },
];

const FOOTER: FooterKolom[] = [
  { judul: "Halaman", item: MENU.map((m) => ({ label: m.label, href: hrefRute(m.rute) })) },
  { judul: "Dasar hukum", item: DASAR_HUKUM.map((d) => ({ label: d.dokumen })) },
  {
    judul: "Tentang",
    item: [
      { label: "Sistem berbasis pengetahuan" },
      { label: "Rekayasa Sistem Berbasis Pengetahuan" },
      { label: "Institut Teknologi Sepuluh Nopember" },
    ],
  },
];

/**
 * Root component: picks the page from the URL hash and holds the state that
 * must survive moving between pages (the reference data and the check).
 */
export function App() {
  const [rute, pergi] = useRute();
  const referensi = useReferensi();
  const pemeriksaan = usePemeriksaan();

  const nav: NavItem[] = MENU.map((m) => ({
    label: m.label,
    href: hrefRute(m.rute),
    active: rute === m.rute,
  }));

  return (
    <AppShell
      nav={nav}
      homeHref={hrefRute("beranda")}
      footer={FOOTER}
      aksi={
        rute !== "periksa" && (
          <ButtonLink variant="light" href={hrefRute("periksa")}>
            Mulai pemeriksaan
          </ButtonLink>
        )
      }
    >
      {rute === "beranda" && (
        <HomePage
          referensi={referensi}
          pemeriksaan={pemeriksaan}
          onPeriksa={() => pergi("periksa")}
        />
      )}
      {rute === "periksa" && <CheckPage referensi={referensi} pemeriksaan={pemeriksaan} />}
      {rute === "bandingkan" && (
        <ComparePage referensi={referensi} profilAwal={pemeriksaan.profil} />
      )}
    </AppShell>
  );
}
