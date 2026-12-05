import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import type { Status } from "../../api/types";
import { StatusStamp } from "./StatusStamp";
import { STATUS_LOOK, statusLabel } from "./statusLook";

const CASES: [Status, string][] = [
  ["wajib", "Wajib"],
  ["tidak_wajib", "Tidak wajib"],
  ["belum_dapat_ditentukan", "Belum dapat ditentukan"],
];

describe("StatusStamp", () => {
  it.each(CASES)("shows the word for %s as text, not only colour", (status, label) => {
    render(<StatusStamp status={status} />);
    expect(screen.getByText(label).closest("[data-status]")?.getAttribute("data-status")).toBe(
      status,
    );
    expect(statusLabel(status)).toBe(label);
  });

  it("gives every status a different mark shape", () => {
    const bentuk = new Set(Object.values(STATUS_LOOK).map((l) => l.tanda));
    expect(bentuk.size).toBe(3);
  });

  it("hides the mark from screen readers", () => {
    const { container } = render(<StatusStamp status="wajib" />);
    expect(container.querySelector("svg")?.getAttribute("aria-hidden")).toBe("true");
  });
});
