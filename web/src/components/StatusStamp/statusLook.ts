import { CircleHelp, Minus, Stamp, type LucideIcon } from "lucide-react";
import type { Status } from "../../api/types";

export interface StatusLook {
  /** Sentence-case word shown in the stamp. */
  label: string;
  Icon: LucideIcon;
  /** Key of the colour class in StatusStamp.module.css. */
  tone: "wajib" | "tidak" | "belum";
}

/* Label, icon, and colour per status (docs/DESIGN_SYSTEM.md, "Status colours"). */
export const STATUS_LOOK: Record<Status, StatusLook> = {
  wajib: { label: "Wajib", Icon: Stamp, tone: "wajib" },
  tidak_wajib: { label: "Tidak wajib", Icon: Minus, tone: "tidak" },
  belum_dapat_ditentukan: { label: "Belum dapat ditentukan", Icon: CircleHelp, tone: "belum" },
};

/** Display label for a status, for places that need the word without the stamp. */
export function statusLabel(status: Status): string {
  return STATUS_LOOK[status].label;
}
