import { fireEvent, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("./api/client", async (importOriginal) => {
  const asli = await importOriginal<typeof import("./api/client")>();
  const { mockApi } = await import("./api/mock/mockApi");
  return { ...asli, api: mockApi };
});

const { App } = await import("./App");

beforeEach(() => {
  vi.useFakeTimers({ shouldAdvanceTime: true });
});
afterEach(() => {
  vi.useRealTimers();
});

describe("App", () => {
  it("shows the empty state and the disclaimer before any check", () => {
    render(<App />);
    expect(screen.getByRole("heading", { level: 1, name: /Izin apa yang wajib/ })).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Hasil pemeriksaan" })).toBeTruthy();
    expect(screen.getByText(/Isi profil usaha untuk melihat dokumen/)).toBeTruthy();
    expect(screen.getByText(/gunakan OSS atau hubungi DPMPTSP/)).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Dasar hukum yang digunakan" })).toBeTruthy();
  });

  it("asks for an activity before checking", async () => {
    render(<App />);
    await screen.findByLabelText(/cari kode atau nama/);
    fireEvent.click(screen.getByRole("button", { name: "Periksa kewajiban" }));
    expect(screen.getByText("Pilih minimal satu kegiatan usaha (KBLI).")).toBeTruthy();
  });

  it("checks a profile and shows the summary", async () => {
    render(<App />);
    fireEvent.change(await screen.findByLabelText(/cari kode atau nama/), {
      target: { value: "kafe" },
    });
    fireEvent.click(screen.getByRole("button", { name: /56303/ }));
    fireEvent.click(screen.getByRole("button", { name: "Periksa kewajiban" }));
    expect(await screen.findByText(/15 dokumen diperiksa/)).toBeTruthy();
    expect(screen.getByRole("heading", { name: /^Persyaratan dasar/ })).toBeTruthy();
  });

  it("switches to the compare view and back", async () => {
    render(<App />);
    fireEvent.click(screen.getByRole("button", { name: "Bandingkan profil" }));
    expect(screen.getByRole("heading", { name: "Bandingkan profil", level: 1 })).toBeTruthy();
    expect(
      screen.getByRole("button", { name: "Bandingkan profil" }).getAttribute("aria-current"),
    ).toBe("page");
    fireEvent.click(screen.getByRole("button", { name: "Pemeriksaan" }));
    expect(await screen.findByRole("heading", { name: "Hasil pemeriksaan" })).toBeTruthy();
  });
});
