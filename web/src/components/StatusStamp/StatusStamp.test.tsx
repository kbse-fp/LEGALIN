import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import type { Status } from "../../api/types";
import { StatusStamp } from "./StatusStamp";
import { statusLabel } from "./statusLook";

const CASES: [Status, string][] = [
  ["wajib", "Wajib"],
  ["tidak_wajib", "Tidak wajib"],
  ["belum_dapat_ditentukan", "Belum dapat ditentukan"],
];

describe("StatusStamp", () => {
  it.each(CASES)("shows the word for %s as text, not only colour", (status, label) => {
    render(<StatusStamp status={status} />);
    const stamp = screen.getByText(label);
    expect(stamp.dataset.status).toBe(status);
    expect(statusLabel(status)).toBe(label);
  });

  it("hides the icon from screen readers", () => {
    const { container } = render(<StatusStamp status="wajib" />);
    const icon = container.querySelector("svg");
    expect(icon?.getAttribute("aria-hidden")).toBe("true");
  });
});
