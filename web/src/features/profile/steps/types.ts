import type { Dispatch } from "react";
import type { KbliItem, Pertanyaan } from "../../../api/types";
import type { ProfilAction, ProfilForm } from "../profileState";

/** Field errors keyed by API field path: "kegiatan", "modal", "omzet", "tanggal_periksa". */
export type KesalahanField = Record<string, string | undefined>;

/** What every step of the profile receives. */
export interface LangkahProps {
  idPrefix: string;
  profil: ProfilForm;
  dispatch: Dispatch<ProfilAction>;
  kbli: KbliItem[];
  pertanyaan: Pertanyaan[];
  kesalahan: KesalahanField;
}
