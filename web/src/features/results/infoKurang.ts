import type { HasilEvaluasi } from "../../api/types";

/** One piece of missing information, with how many documents wait for it. */
export interface ItemKurang {
  atribut: string;
  /** The KBLI 2025 code, for pilih_kbli; null otherwise. */
  kode: string | null;
  /** Number of documents whose status depends on it. */
  jumlah: number;
}

/**
 * Collects the missing information of every document into one list without
 * repeats, ordered by how many documents depend on each item. The results
 * page asks for each item once instead of once per document.
 */
export function kumpulkanInfoKurang(hasil: HasilEvaluasi): ItemKurang[] {
  const peta = new Map<string, ItemKurang>();
  for (const dok of hasil.dokumen) {
    if (dok.status !== "belum_dapat_ditentukan") continue;
    const kodePilihan = dok.alasan.find((a) => a.jenis === "perlu_pilihan_kbli")?.kegiatan ?? null;
    const dilihat = new Set<string>();
    for (const info of dok.info_kurang) {
      const kode = info.atribut === "pilih_kbli" ? kodePilihan : null;
      const kunci = `${info.atribut}:${kode ?? ""}`;
      if (dilihat.has(kunci)) continue;
      dilihat.add(kunci);
      const ada = peta.get(kunci);
      if (ada) ada.jumlah += 1;
      else peta.set(kunci, { atribut: info.atribut, kode, jumlah: 1 });
    }
  }
  return [...peta.values()].sort((a, b) => b.jumlah - a.jumlah);
}
