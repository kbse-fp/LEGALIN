import type { Status } from "../../api/types";

export interface StatusLook {
  /** Sentence-case word shown in the stamp. */
  label: string;
  /**
   * The mark before the word, drawn as a small square so it matches the
   * square buttons: a tick for an obligation, three dots for "not yet
   * known", a dash for no obligation. The shapes alone tell the statuses
   * apart, so the stamp never relies on colour.
   */
  tanda: "centang" | "titik" | "strip";
  /** Key of the colour class in StatusStamp.module.css. */
  tone: "wajib" | "tidak" | "belum";
}

/* Label, mark, and colour per status (docs/DESIGN_SYSTEM.md, "Status stamp"). */
export const STATUS_LOOK: Record<Status, StatusLook> = {
  wajib: { label: "Wajib", tanda: "centang", tone: "wajib" },
  tidak_wajib: { label: "Tidak wajib", tanda: "strip", tone: "tidak" },
  belum_dapat_ditentukan: { label: "Belum dapat ditentukan", tanda: "titik", tone: "belum" },
};

/** Display label for a status, for places that need the word without the stamp. */
export function statusLabel(status: Status): string {
  return STATUS_LOOK[status].label;
}
