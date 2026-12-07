import type { HasilDokumen, Kategori } from "../../api/types";
import { KATEGORI_URUTAN, STATUS_URUTAN } from "../../api/types";

/** Groups documents by category in the design-system order; Wajib first within each group. */
export function kelompokkan(dokumen: HasilDokumen[]): [Kategori, HasilDokumen[]][] {
  return KATEGORI_URUTAN.map((kategori): [Kategori, HasilDokumen[]] => [
    kategori,
    dokumen
      .filter((d) => d.kategori === kategori)
      .sort((a, b) => STATUS_URUTAN.indexOf(a.status) - STATUS_URUTAN.indexOf(b.status)),
  ]).filter(([, isi]) => isi.length > 0);
}
