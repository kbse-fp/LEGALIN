/* Rupiah helpers (docs/DESIGN_SYSTEM.md: Intl.NumberFormat("id-ID")). */

const angka = new Intl.NumberFormat("id-ID");

/** 200000000 -> "200.000.000" (no "Rp"; the input shows that as a prefix). */
export function formatAngka(nilai: number): string {
  return angka.format(nilai);
}

/** 200000000 -> "Rp200.000.000". */
export function formatRupiah(nilai: number): string {
  return `Rp${angka.format(nilai)}`;
}

/** Longest digit string accepted, to stay within Number.MAX_SAFE_INTEGER. */
export const MAKS_DIGIT = 15;

/** "Rp 200.000.000" -> 200000000; "" -> null (unknown, not zero). */
export function parseRupiah(teks: string): number | null {
  const digit = teks.replace(/\D/g, "").slice(0, MAKS_DIGIT);
  return digit === "" ? null : Number(digit);
}
