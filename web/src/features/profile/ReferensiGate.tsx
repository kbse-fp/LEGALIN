import type { ReactNode } from "react";
import type { KbliItem, Pertanyaan } from "../../api/types";
import { Button, Callout } from "../../components";
import type { Referensi } from "./useReferensi";

export interface ReferensiGateProps {
  referensi: Referensi;
  children: (kbli: KbliItem[], pertanyaan: Pertanyaan[]) => ReactNode;
}

/** Shows loading and error states until the KBLI list and the questions are in. */
export function ReferensiGate({ referensi, children }: ReferensiGateProps) {
  if (referensi.status === "memuat") {
    return <p role="status">Memuat daftar KBLI…</p>;
  }
  if (referensi.status === "gagal") {
    return (
      <Callout tone="error" title="Daftar KBLI belum dapat dimuat">
        <p>{referensi.pesan}</p>
        <div>
          <Button variant="secondary" onClick={referensi.muatUlang}>
            Coba lagi
          </Button>
        </div>
      </Callout>
    );
  }
  return <>{children(referensi.kbli, referensi.pertanyaan)}</>;
}
