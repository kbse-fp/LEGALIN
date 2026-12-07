import { fireEvent, render, screen, within } from "@testing-library/react";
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
  it("opens with the question, the numbered sections, and a way into the check", () => {
    render(<App />);
    expect(
      screen.getByRole("heading", { level: 1, name: /Kepastian izin untuk usaha makanan/ }),
    ).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Tiga status, tanpa tebakan." })).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Dasar hukum yang digunakan." })).toBeTruthy();
    const mulai = screen.getAllByRole("link", { name: /Mulai pemeriksaan/ });
    expect(mulai.length).toBeGreaterThan(0);
    for (const a of mulai) expect(a.getAttribute("href")).toBe("#/periksa");
    expect(screen.getByRole("contentinfo").textContent).toContain("PP 28/2025");
    expect(
      within(screen.getByRole("navigation", { name: "Halaman" }))
        .getByRole("link", { name: "Beranda" })
        .getAttribute("aria-current"),
    ).toBe("page");
  });

  it("starts the check from the home page with the activity already chosen", async () => {
    render(<App />);
    fireEvent.change(await screen.findByLabelText(/cari kode atau nama/), {
      target: { value: "kafe" },
    });
    fireEvent.click(screen.getByRole("button", { name: /56303/ }));
    fireEvent.click(screen.getByRole("button", { name: /Lanjut ke skala usaha/ }));
    await vi.waitFor(() => expect(window.location.hash).toBe("#/periksa"));
    expect(await screen.findByText("Langkah 2 dari 4")).toBeTruthy();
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
});

describe("Bandingkan", () => {
  it("has its own page with a breadcrumb back home", () => {
    window.location.hash = "#/bandingkan";
    render(<App />);
    expect(screen.getByRole("heading", { level: 1, name: "Bandingkan profil" })).toBeTruthy();
    const remah = screen.getByRole("navigation", { name: "Remah roti" });
    expect(remah.querySelector("a")?.getAttribute("href")).toBe("#/");
    expect(
      within(screen.getByRole("navigation", { name: "Halaman" }))
        .getByRole("link", { name: "Bandingkan" })
        .getAttribute("aria-current"),
    ).toBe("page");
  });
});
