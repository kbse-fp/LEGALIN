import { useCallback, useEffect, useState } from "react";
import { api, ApiError } from "../../api/client";
import type { KbliItem, Pertanyaan } from "../../api/types";

export type Referensi =
  | { status: "memuat" }
  | { status: "gagal"; pesan: string; muatUlang: () => void }
  | { status: "siap"; kbli: KbliItem[]; pertanyaan: Pertanyaan[] };

/** Loads the KBLI list and the questions once, for the profile form. */
export function useReferensi(): Referensi {
  const [state, setState] = useState<Referensi>({ status: "memuat" });
  const [percobaan, setPercobaan] = useState(0);
  const muatUlang = useCallback(() => {
    setState({ status: "memuat" });
    setPercobaan((n) => n + 1);
  }, []);

  useEffect(() => {
    let aktif = true;
    Promise.all([api.kbli(), api.pertanyaan()])
      .then(([kbli, pertanyaan]) => {
        if (aktif) setState({ status: "siap", kbli, pertanyaan });
      })
      .catch((e: unknown) => {
        const pesan = e instanceof ApiError ? e.pesan : "Data referensi gagal dimuat.";
        if (aktif) setState({ status: "gagal", pesan, muatUlang });
      });
    return () => {
      aktif = false;
    };
  }, [percobaan, muatUlang]);

  return state;
}
