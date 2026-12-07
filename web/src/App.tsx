import { AppShell, type NavItem } from "./components";
import { useReferensi } from "./features/profile";
import { usePemeriksaan } from "./hooks/usePemeriksaan";
import { hrefRute, useRute, type Rute } from "./hooks/useRute";
import { CheckPage, ComparePage, HomeHero, HomePage } from "./pages";

const MENU: { rute: Rute; label: string }[] = [
  { rute: "beranda", label: "Beranda" },
  { rute: "periksa", label: "Pemeriksaan" },
  { rute: "bandingkan", label: "Bandingkan" },
];

/**
 * Root component: picks the page from the URL hash and holds the state that
 * must survive moving between pages (the reference data and the check).
 */
export function App() {
  const [rute] = useRute();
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
      hero={rute === "beranda" ? <HomeHero /> : undefined}
    >
      {rute === "beranda" && <HomePage />}
      {rute === "periksa" && <CheckPage referensi={referensi} pemeriksaan={pemeriksaan} />}
      {rute === "bandingkan" && (
        <ComparePage referensi={referensi} profilAwal={pemeriksaan.profil} />
      )}
    </AppShell>
  );
}
