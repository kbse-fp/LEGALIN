import { useCallback, useEffect, useState } from "react";

/* Hash routing for the three pages. No router library (docs/TECH_STACK.md):
   the hash keeps the browser's back button and links like #/periksa working,
   and the Prolog server only has to serve index.html. */

export type Rute = "beranda" | "periksa" | "bandingkan";

const HASH: Record<Rute, string> = {
  beranda: "#/",
  periksa: "#/periksa",
  bandingkan: "#/bandingkan",
};

export function hrefRute(rute: Rute): string {
  return HASH[rute];
}

function baca(): Rute {
  const h = window.location.hash;
  if (h.startsWith("#/periksa")) return "periksa";
  if (h.startsWith("#/bandingkan")) return "bandingkan";
  return "beranda";
}

/** The current page, and a function to go to another one. */
export function useRute(): [Rute, (rute: Rute) => void] {
  const [rute, setRute] = useState<Rute>(baca);

  useEffect(() => {
    const ganti = () => {
      setRute(baca());
      window.scrollTo?.({ top: 0 });
    };
    window.addEventListener("hashchange", ganti);
    return () => window.removeEventListener("hashchange", ganti);
  }, []);

  const pergi = useCallback((tujuan: Rute) => {
    if (baca() === tujuan) {
      window.scrollTo?.({ top: 0 });
      return;
    }
    window.location.hash = HASH[tujuan];
  }, []);

  return [rute, pergi];
}
