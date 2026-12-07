import { fireEvent, render, screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { EVALUASI_FIXTURE } from "../../api/mock/fixtures";
import { formatTanggal } from "./format";
import { kelompokkan } from "./grouping";
import { kumpulkanInfoKurang } from "./infoKurang";
import { ResultsView } from "./ResultsView";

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

describe("kumpulkanInfoKurang", () => {
  it("asks once for an item that several documents wait for", () => {
    expect(kumpulkanInfoKurang(EVALUASI_FIXTURE)).toEqual([
      { atribut: "gedung_bersama_berizin", kode: null, jumlah: 4 },
    ]);
  });
});

describe("ResultsView", () => {
  it("states the counts and the check date", () => {
    render(<ResultsView hasil={EVALUASI_FIXTURE} />);
    expect(
      screen.getByText("15 dokumen diperiksa: 3 wajib, 4 belum dapat ditentukan."),
    ).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Hasil pemeriksaan" })).toBeTruthy();
    expect(screen.getByText("Per 30 November 2026")).toBeTruthy();
    expect(formatTanggal("2026-11-30")).toBe("30 November 2026");
  });

  it("expands a row to show the reason chain with citations", () => {
    render(<ResultsView hasil={EVALUASI_FIXTURE} />);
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

  it("filters the documents by status", () => {
    render(<ResultsView hasil={EVALUASI_FIXTURE} />);
    const saring = screen.getByRole("group", { name: "Saring menurut status" });
    fireEvent.click(within(saring).getByRole("button", { name: /^Wajib/ }));
    const daftar = screen.getByRole("region", { name: "Daftar dokumen" });
    expect(within(daftar).getAllByRole("listitem")).toHaveLength(3);
    expect(within(daftar).queryByText("Izin")).toBeNull();
  });

  it("expands and collapses all reason chains in bulk", () => {
    render(<ResultsView hasil={EVALUASI_FIXTURE} />);
    const toggle = screen.getByRole("button", { name: "Buka semua alasan" });
    fireEvent.click(toggle);
    expect(screen.getByRole("button", { name: "Tutup semua alasan" })).toBeTruthy();
    const nib = screen.getByRole("button", { name: /Nomor Induk Berusaha/ });
    expect(nib.getAttribute("aria-expanded")).toBe("true");
    fireEvent.click(screen.getByRole("button", { name: "Tutup semua alasan" }));
    expect(nib.getAttribute("aria-expanded")).toBe("false");
  });
});
