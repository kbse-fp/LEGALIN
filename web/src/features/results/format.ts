/* Display text for values from the API (docs/DESIGN_SYSTEM.md, "Copy guidelines"). */

import type { HasilKegiatan, Kategori, Risiko, Skala, Status } from "../../api/types";

const tanggalPanjang = new Intl.DateTimeFormat("id-ID", {
  day: "numeric",
  month: "long",
  year: "numeric",
  timeZone: "UTC",
});

/** "2026-11-30" -> "30 November 2026". Returns the input when it is not a date. */
export function formatTanggal(iso: string): string {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso);
  if (!m) return iso;
  return tanggalPanjang.format(new Date(Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3]))));
}

/** "menengah_rendah" -> "menengah rendah". */
export function labelNilai(nilai: Skala | Risiko | string): string {
  return nilai.replace(/_/g, " ");
}

export const LABEL_KATEGORI: Record<Kategori, string> = {
  pb_berbasis_risiko: "Perizinan berusaha",
  persyaratan_dasar: "Persyaratan dasar",
  pb_umku: "Perizinan pendukung (PB UMKU)",
  halal: "Sertifikat halal",
};

/** Heading for one reason chain, by `alasan[].jenis` (API.md). */
export const LABEL_JENIS_ALASAN: Record<string, string> = {
  via_risiko: "Karena tingkat risiko kegiatan",
  pb_umku: "Perizinan pendukung untuk kegiatan ini",
  pb_umku_bersyarat: "Perizinan pendukung karena jawaban Anda",
  persyaratan_dasar: "Persyaratan dasar setiap usaha",
  halal: "Jadwal kewajiban halal",
  pengecualian: "Dikecualikan",
  belum_berlaku: "Kewajiban belum berlaku",
  tidak_ada_aturan_pemicu: "Tidak ada aturan yang mewajibkan",
  kombinasi_tidak_tercantum: "Tidak tercantum di lampiran",
  perlu_pilihan_kbli: "Kode KBLI perlu dipilih",
};

/** One line describing an activity's place in Lampiran I. */
export function ringkasKegiatan(k: HasilKegiatan): string {
  switch (k.status) {
    case "tercantum":
      return k.risiko ? `Risiko ${labelNilai(k.risiko)}` : "Tercantum di Lampiran I";
    case "tidak_tercantum":
      return "Tidak tercantum di Lampiran I PP 28/2025 untuk skala ini";
    case "perlu_pilihan":
      return "Pilih kode yang paling sesuai agar risikonya dapat ditentukan";
    case "skala_belum_diketahui":
      return "Isi modal usaha agar risikonya dapat ditentukan";
  }
}

export function kalimatRingkasan(jumlah: number, ringkasan: Record<Status, number>): string {
  return `${jumlah} dokumen diperiksa: ${ringkasan.wajib} wajib, ${ringkasan.belum_dapat_ditentukan} belum dapat ditentukan.`;
}
