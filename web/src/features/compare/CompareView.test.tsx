import { fireEvent, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { KBLI_FIXTURE, PERTANYAAN_FIXTURE } from "../../api/mock/fixtures";
import { profilAwal } from "../profile";

vi.mock("../../api/client", async (importOriginal) => {
  const asli = await importOriginal<typeof import("../../api/client")>();
  const { mockApi } = await import("../../api/mock/mockApi");
  return { ...asli, api: mockApi };
});

const { CompareView } = await import("./CompareView");

beforeEach(() => {
  vi.useFakeTimers({ shouldAdvanceTime: true });
});
afterEach(() => {
  vi.useRealTimers();
});

const referensi = { status: "siap", kbli: KBLI_FIXTURE, pertanyaan: PERTANYAAN_FIXTURE } as const;
const awal = {
  ...profilAwal("2026-11-30"),
  kegiatan: [{ versi: "kbli2020" as const, kode: "56102" }],
};

describe("CompareView", () => {
  it("starts both sides from the current profile, with distinct field ids", () => {
    render(<CompareView referensi={referensi} profilAwal={awal} />);
    expect(screen.getByRole("form", { name: "Sebelum" })).toBeTruthy();
    expect(screen.getByRole("form", { name: "Sesudah" })).toBeTruthy();
    expect(document.getElementById("sebelum-modal")).not.toBe(
      document.getElementById("sesudah-modal"),
    );
    expect(screen.getAllByText("Warung/Rumah Makan")).toHaveLength(2);
  });

  it("lists the documents whose status changed", async () => {
    render(<CompareView referensi={referensi} profilAwal={awal} />);
    fireEvent.click(screen.getByRole("button", { name: "Bandingkan" }));
    expect(await screen.findByText("Skala usaha berubah dari mikro ke kecil")).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Hasil sebelum" })).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Hasil sesudah" })).toBeTruthy();
  });

  it("activates a one-click comparison preset with description", async () => {
    render(<CompareView referensi={referensi} profilAwal={awal} />);
    const presetBtn = screen.getByRole("button", { name: "Restoran 56101: Mikro → Kecil" });
    fireEvent.click(presetBtn);
    expect(presetBtn.getAttribute("aria-pressed")).toBe("true");
    expect(
      screen.getByText("Modal Rp800 jt → Rp3 M: memicu Sertifikat Standar terverifikasi dan SLHS."),
    ).toBeTruthy();
    expect(await screen.findByText("Skala usaha berubah dari mikro ke kecil")).toBeTruthy();
  });
});
