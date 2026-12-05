/* Mock client for VITE_API_MOCK=1: answers every call with example data
   after a short delay, so loading states are visible. It does not reason;
   it only echoes the request's check date into the fixed example result. */

import type { LegalinApi } from "../client";
import { ApiError } from "../errors";
import type { HasilEvaluasi, Perubahan, ProfilUsaha } from "../types";
import { EVALUASI_FIXTURE, KBLI_FIXTURE, PERTANYAAN_FIXTURE } from "./fixtures";

const tunda = <T>(value: T, ms = 300): Promise<T> =>
  new Promise((resolve) => setTimeout(() => resolve(structuredClone(value)), ms));

function contohHasil(profil: ProfilUsaha): HasilEvaluasi {
  // Deep copy, so callers can change the result without touching the fixture.
  const hasil = structuredClone(EVALUASI_FIXTURE);
  hasil.tanggal_periksa = profil.tanggal_periksa ?? hasil.tanggal_periksa;
  return hasil;
}

export const mockApi: LegalinApi = {
  health: () =>
    tunda({ status: "ok", versi_kb: "2026-11-30", jumlah_fakta: 151, mode_aturan: "stub" }),
  kbli: (versi) => tunda(KBLI_FIXTURE.filter((k) => !versi || k.versi === versi)),
  pertanyaan: () => tunda(PERTANYAAN_FIXTURE),
  sumber: (id) => {
    for (const dok of EVALUASI_FIXTURE.dokumen) {
      for (const alasan of dok.alasan) {
        const langkah = alasan.langkah.find((l) => l.sumber.id === id);
        if (langkah) return tunda({ ...langkah.sumber, url: null, diakses: null });
      }
    }
    return Promise.reject(
      new ApiError("tidak_ditemukan", `Sumber ${id} tidak ditemukan.`, null, 404),
    );
  },
  evaluasi: (profil) => {
    if (profil.kegiatan.length === 0) {
      return Promise.reject(
        new ApiError("validasi_gagal", "Pilih minimal satu kegiatan usaha.", "kegiatan", 400),
      );
    }
    return tunda(contohHasil(profil));
  },
  bandingkan: (sebelum, sesudah) => {
    const a = contohHasil(sebelum);
    const b = contohHasil(sesudah);
    const ss = b.dokumen.find((d) => d.id === "sertifikat_standar_terverifikasi");
    if (ss) ss.status = "wajib";
    const perubahan: Perubahan[] = [
      {
        dokumen: "sertifikat_standar_terverifikasi",
        nama: "Sertifikat Standar (terverifikasi)",
        dari: "tidak_wajib",
        ke: "wajib",
        penyebab: "Skala usaha berubah dari mikro ke kecil",
      },
    ];
    return tunda({ sebelum: a, sesudah: b, perubahan });
  },
};
