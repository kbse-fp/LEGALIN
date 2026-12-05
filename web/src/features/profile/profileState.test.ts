import { describe, expect, it } from "vitest";
import { hariIni, keRequest, profilAwal, profilReducer, validasiProfil } from "./profileState";

const warung = { versi: "kbli2020" as const, kode: "56102" };
const restoran2025 = { versi: "kbli2025" as const, kode: "56101" };

describe("profilReducer", () => {
  it("adds an activity once and stops at five", () => {
    let p = profilAwal("2026-11-30");
    p = profilReducer(p, { type: "tambahKegiatan", kegiatan: warung });
    p = profilReducer(p, { type: "tambahKegiatan", kegiatan: warung });
    expect(p.kegiatan).toHaveLength(1);
    for (const kode of ["10710", "10750", "10792", "56303", "56304"]) {
      p = profilReducer(p, { type: "tambahKegiatan", kegiatan: { versi: "kbli2020", kode } });
    }
    expect(p.kegiatan).toHaveLength(5);
  });

  it("drops the split-code choice when its activity is removed", () => {
    let p = profilReducer(profilAwal(), { type: "tambahKegiatan", kegiatan: restoran2025 });
    p = profilReducer(p, { type: "pilihKbli", kode2025: "56101", kodeLampiran: "56102" });
    expect(p.pilihan_kbli).toEqual({ "56101": "56102" });
    p = profilReducer(p, { type: "hapusKegiatan", ...restoran2025 });
    expect(p.pilihan_kbli).toEqual({});
  });
});

describe("keRequest", () => {
  it("keeps unknown values as null, as API.md requires", () => {
    let p = profilReducer(profilAwal("2026-11-30"), { type: "tambahKegiatan", kegiatan: warung });
    p = profilReducer(p, { type: "setJawaban", atribut: "produk_wajib_halal", nilai: "ya" });
    expect(keRequest(p)).toEqual({
      kegiatan: [warung],
      pilihan_kbli: {},
      modal: null,
      omzet: null,
      jawaban: { produk_wajib_halal: "ya" },
      tanggal_periksa: "2026-11-30",
    });
  });
});

describe("validasiProfil", () => {
  it("asks for at least one activity but not for money values", () => {
    expect(validasiProfil(profilAwal("2026-11-30"))).toEqual({
      kegiatan: "Pilih minimal satu kegiatan usaha (KBLI).",
    });
  });

  it("formats today as YYYY-MM-DD", () => {
    expect(hariIni(new Date(2026, 11, 5))).toBe("2026-12-05");
  });
});
