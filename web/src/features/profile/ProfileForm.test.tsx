import { fireEvent, render, screen } from "@testing-library/react";
import { useReducer } from "react";
import { describe, expect, it, vi } from "vitest";
import { KBLI_FIXTURE, PERTANYAAN_FIXTURE } from "../../api/mock/fixtures";
import { ProfileForm } from "./ProfileForm";
import { profilAwal, profilReducer } from "./profileState";
import type { Referensi } from "./useReferensi";

const siap: Referensi = { status: "siap", kbli: KBLI_FIXTURE, pertanyaan: PERTANYAAN_FIXTURE };

function Harness({ onSubmit = () => {} }: { onSubmit?: () => void }) {
  const [profil, dispatch] = useReducer(profilReducer, profilAwal("2026-11-30"));
  return (
    <ProfileForm
      idPrefix="t"
      judul="Profil usaha"
      profil={profil}
      dispatch={dispatch}
      referensi={siap}
      onSubmit={onSubmit}
    />
  );
}

describe("ProfileForm", () => {
  it("adds a KBLI 2025 split code and asks which Lampiran code fits", () => {
    render(<Harness />);
    fireEvent.change(screen.getByLabelText(/cari kode atau nama/), { target: { value: "56101" } });
    fireEvent.click(screen.getByRole("button", { name: /56101/ }));
    expect(screen.getByRole("group", { name: "Usaha Anda lebih mirip yang mana?" })).toBeTruthy();
    expect(screen.getByLabelText(/Warung\/Rumah Makan/)).toBeTruthy();
  });

  it("removes an activity", () => {
    render(<Harness />);
    fireEvent.change(screen.getByLabelText(/cari kode atau nama/), { target: { value: "kafe" } });
    fireEvent.click(screen.getByRole("button", { name: /56303/ }));
    fireEvent.click(screen.getByRole("button", { name: "Hapus kegiatan 56303" }));
    expect(screen.queryByRole("list", { name: "Kegiatan yang dipilih" })).toBeNull();
  });

  it("shows every yes/no question except the split-code choice", () => {
    render(<Harness />);
    expect(screen.getAllByRole("group").length).toBeGreaterThanOrEqual(4);
    expect(screen.getByRole("group", { name: /minuman beralkohol/ })).toBeTruthy();
  });

  it("submits with the main button", () => {
    const onSubmit = vi.fn();
    render(<Harness onSubmit={onSubmit} />);
    fireEvent.click(screen.getByRole("button", { name: "Periksa kewajiban" }));
    expect(onSubmit).toHaveBeenCalledOnce();
  });
});
