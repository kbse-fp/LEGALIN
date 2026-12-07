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
  window.location.hash = "";
});

const lanjut = () => fireEvent.click(screen.getByRole("button", { name: /Lanjut/ }));

describe("Beranda", () => {
  it("opens with the hero, the explanations, and a way into the check", () => {
    render(<App />);
    expect(screen.getByRole("heading", { level: 1, name: /Kewajiban Perizinan/ })).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Tiga status, tanpa tebakan" })).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Dasar hukum yang digunakan" })).toBeTruthy();
    const mulai = screen.getAllByRole("link", { name: /Mulai pemeriksaan/ });
    expect(mulai[0]!.getAttribute("href")).toBe("#/periksa");
    expect(screen.getByRole("link", { name: "Beranda" }).getAttribute("aria-current")).toBe("page");
  });
});

describe("Pemeriksaan", () => {
  beforeEach(() => {
    window.location.hash = "#/periksa";
  });

  it("asks for an activity before moving on", async () => {
    render(<App />);
    await screen.findByLabelText(/cari kode atau nama/);
    lanjut();
    expect(screen.getByText("Pilih minimal satu kegiatan usaha (KBLI).")).toBeTruthy();
    expect(screen.getByText("Langkah 1 dari 4")).toBeTruthy();
  });

  it("walks through the steps to the result and asks for missing data once", async () => {
    render(<App />);
    expect(
      screen.getByRole("heading", { level: 1, name: "Pemeriksaan kewajiban perizinan" }),
    ).toBeTruthy();
    fireEvent.change(await screen.findByLabelText(/cari kode atau nama/), {
      target: { value: "kafe" },
    });
    fireEvent.click(screen.getByRole("button", { name: /56303/ }));
    expect(screen.getByRole("complementary", { name: "Ringkasan jawaban" })).toBeTruthy();
    lanjut();
    expect(screen.getByText("Langkah 2 dari 4")).toBeTruthy();
    lanjut();
    expect(screen.getByText("Langkah 3 dari 4")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: /Periksa kewajiban/ }));
    expect(await screen.findByText(/15 dokumen diperiksa/)).toBeTruthy();
    expect(
      screen.getByRole("heading", { name: "Lengkapi agar semua status dapat ditentukan" }),
    ).toBeTruthy();
    expect(screen.getByText("Menentukan 4 dokumen")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: /Ubah jawaban/ }));
    expect(screen.getByText("Langkah 1 dari 4")).toBeTruthy();
  });

  it("lets presenters jump into a one-click demo preset", async () => {
    render(<App />);
    const presetBtn = await screen.findByRole("button", { name: "Warung 56102 (Lengkap)" });
    fireEvent.click(presetBtn);
    expect(await screen.findByText(/15 dokumen diperiksa/)).toBeTruthy();
  });
});

describe("Bandingkan", () => {
  it("has its own page with a breadcrumb back home", () => {
    window.location.hash = "#/bandingkan";
    render(<App />);
    expect(screen.getByRole("heading", { level: 1, name: "Bandingkan profil" })).toBeTruthy();
    const remah = screen.getByRole("navigation", { name: "Remah roti" });
    expect(remah.querySelector("a")?.getAttribute("href")).toBe("#/");
    expect(screen.getByRole("link", { name: "Bandingkan" }).getAttribute("aria-current")).toBe(
      "page",
    );
  });
});
