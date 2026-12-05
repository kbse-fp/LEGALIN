import type { Status } from "../../api/types";

export interface StatusLook {
  /** Sentence-case word shown in the stamp. */
  label: string;
  /**
   * The mark before the word. Its shape alone tells the statuses apart, so the
   * stamp never relies on colour: a filled seal for an obligation, an empty
   * ring for none, a broken ring for "not yet known".
   */
  tanda: "penuh" | "kosong" | "putus";
  /** Key of the colour class in StatusStamp.module.css. */
  tone: "wajib" | "tidak" | "belum";
}

/* Label, mark, and colour per status (docs/DESIGN_SYSTEM.md, "Status stamp"). */
export const STATUS_LOOK: Record<Status, StatusLook> = {
  wajib: { label: "Wajib", tanda: "penuh", tone: "wajib" },
  tidak_wajib: { label: "Tidak wajib", tanda: "kosong", tone: "tidak" },
  belum_dapat_ditentukan: { label: "Belum dapat ditentukan", tanda: "putus", tone: "belum" },
};

/** Display label for a status, for places that need the word without the stamp. */
export function statusLabel(status: Status): string {
  return STATUS_LOOK[status].label;
}
