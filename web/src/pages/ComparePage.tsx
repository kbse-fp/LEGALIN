import { PageHeader } from "../components";
import { CompareView } from "../features/compare";
import type { ProfilForm, Referensi } from "../features/profile";
import { hrefRute } from "../hooks/useRute";

export interface ComparePageProps {
  referensi: Referensi;
  /** The profile from the check; both sides start as a copy of it. */
  profilAwal: ProfilForm;
}

/** Bandingkan: two profiles side by side and the documents whose status changes. */
export function ComparePage({ referensi, profilAwal }: ComparePageProps) {
  return (
    <>
      <PageHeader
        remah={[{ label: "Beranda", href: hrefRute("beranda") }, { label: "Bandingkan profil" }]}
        title="Bandingkan profil"
        lead="Ubah profil di sisi “Sesudah”, misalnya modal yang bertambah, untuk melihat dokumen mana yang berubah status."
      />
      <CompareView referensi={referensi} profilAwal={profilAwal} />
    </>
  );
}
