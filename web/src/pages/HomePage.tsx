import {
  AjakanPeriksa,
  Cakupan,
  CaraKerja,
  DasarHukum,
  Intro,
  TigaStatus,
} from "../features/intro";
import { hrefRute } from "../hooks/useRute";

/** Beranda: what LEGALIN is, how it works, what it covers, and the way in. */
export function HomePage() {
  return (
    <>
      <CaraKerja />
      <TigaStatus />
      <Cakupan />
      <DasarHukum />
      <AjakanPeriksa hrefPeriksa={hrefRute("periksa")} />
    </>
  );
}

/** The hero of the home page, passed to AppShell so it sits under the header. */
export function HomeHero() {
  return <Intro hrefPeriksa={hrefRute("periksa")} hrefBandingkan={hrefRute("bandingkan")} />;
}
