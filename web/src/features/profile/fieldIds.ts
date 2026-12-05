/* Field ids shared by the form and the results' "Isi sekarang" links, so a
   missing item (API.md: info_kurang[].atribut) can focus its form field. */

export const fieldId = {
  kegiatan: (prefix: string) => `${prefix}-kegiatan`,
  pilihan: (prefix: string, kode2025: string) => `${prefix}-pilihan-${kode2025}`,
  modal: (prefix: string) => `${prefix}-modal`,
  omzet: (prefix: string) => `${prefix}-omzet`,
  tanggal: (prefix: string) => `${prefix}-tanggal`,
  jawaban: (prefix: string, atribut: string) => `${prefix}-jawaban-${atribut}`,
};

/** Maps an info_kurang attribute to the id of the field that fills it. */
export function fieldUntukAtribut(prefix: string, atribut: string, kode?: string | null): string {
  switch (atribut) {
    case "kegiatan":
      return fieldId.kegiatan(prefix);
    case "skala":
      return fieldId.modal(prefix);
    case "skala_kemudahan":
      return fieldId.omzet(prefix);
    case "pilih_kbli":
      return kode ? fieldId.pilihan(prefix, kode) : fieldId.kegiatan(prefix);
    default:
      return fieldId.jawaban(prefix, atribut);
  }
}

/** Scrolls to a field and focuses it. Returns false when the field is not on the page. */
export function fokusField(id: string): boolean {
  const el = document.getElementById(id);
  if (!el) return false;
  const halus = !window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
  el.scrollIntoView?.({ behavior: halus ? "smooth" : "auto", block: "center" });
  el.focus({ preventScroll: true });
  return true;
}
