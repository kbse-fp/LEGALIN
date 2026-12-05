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

const lanjut = () => fireEvent.click(screen.getByRole("button", { name: /Lanjut/ }));

describe("App", () => {
  it("opens with the hero, the steps, and the legal basis", async () => {
    render(<App />);
    expect(screen.getByRole("heading", { level: 1, name: /Kewajiban Perizinan/ })).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Periksa usaha Anda" })).toBeTruthy();
    expect(screen.getByRole("heading", { name: "Dasar hukum yang digunakan" })).toBeTruthy();
    expect(await screen.findByText("Langkah 1 dari 4")).toBeTruthy();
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
    fireEvent.change(await screen.findByLabelText(/cari kode atau nama/), {
      target: { value: "kafe" },
    });
    fireEvent.click(screen.getByRole("button", { name: /56303/ }));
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

  it("switches to the compare view and back", async () => {
    render(<App />);
    fireEvent.click(screen.getByRole("button", { name: "Bandingkan profil" }));
    expect(screen.getByRole("heading", { name: "Bandingkan profil", level: 1 })).toBeTruthy();
    expect(
      screen.getByRole("button", { name: "Bandingkan profil" }).getAttribute("aria-current"),
    ).toBe("page");
    fireEvent.click(screen.getByRole("button", { name: "Pemeriksaan" }));
    expect(await screen.findByRole("heading", { name: "Periksa usaha Anda" })).toBeTruthy();
  });
});
