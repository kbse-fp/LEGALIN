import { fireEvent, render, screen, within } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { EVALUASI_FIXTURE } from "../../api/mock/fixtures";
import { kelompokkan } from "./grouping";
import { ResultsView } from "./ResultsView";
import { formatTanggal } from "./format";

describe("kelompokkan", () => {
  it("orders categories as the design system says, Wajib first in each", () => {
    const groups = kelompokkan(EVALUASI_FIXTURE.dokumen);
    expect(groups.map(([k]) => k)).toEqual([
      "pb_berbasis_risiko",
      "persyaratan_dasar",
      "pb_umku",
      "halal",
    ]);
    const pbUmku = groups[2]![1].map((d) => d.status);
    expect(pbUmku[0]).toBe("wajib");
    expect(pbUmku.at(-1)).toBe("tidak_wajib");
  });
});

describe("ResultsView", () => {
  it("states the counts and the check date", () => {
    render(<ResultsView hasil={EVALUASI_FIXTURE} onIsi={() => {}} />);
    expect(
      screen.getByText("15 dokumen diperiksa: 3 wajib, 4 belum dapat ditentukan."),
    ).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Hasil pemeriksaan" })).toBeTruthy();
    expect(screen.getByText("Per 30 November 2026")).toBeTruthy();
    expect(formatTanggal("2026-11-30")).toBe("30 November 2026");
  });

  it("expands a row to show the reason chain with citations", () => {
    render(<ResultsView hasil={EVALUASI_FIXTURE} onIsi={() => {}} />);
    const nib = screen.getByRole("button", { name: /Nomor Induk Berusaha/ });
    expect(nib.getAttribute("aria-expanded")).toBe("false");
    fireEvent.click(nib);
    expect(nib.getAttribute("aria-expanded")).toBe("true");
    const panel = document.getElementById(nib.getAttribute("aria-controls")!)!;
    expect(within(panel).getByText("Risiko menengah rendah mewajibkan NIB")).toBeTruthy();
    expect(
      within(panel).getByRole("button", { name: "PP 28/2025, Pasal 131 ayat (1)" }),
    ).toBeTruthy();
  });

  it("offers 'Isi sekarang' for missing information", () => {
    const onIsi = vi.fn();
    render(<ResultsView hasil={EVALUASI_FIXTURE} onIsi={onIsi} />);
    fireEvent.click(screen.getAllByRole("button", { name: "Isi sekarang" })[0]!);
    expect(onIsi).toHaveBeenCalledWith("gedung_bersama_berizin", null);
  });
});
