/* Element ids for the profile fields. The prefix keeps them unique when two
   forms are on one page (the compare view). */

export const fieldId = {
  kegiatan: (prefix: string) => `${prefix}-kegiatan`,
  pilihan: (prefix: string, kode2025: string) => `${prefix}-pilihan-${kode2025}`,
  modal: (prefix: string) => `${prefix}-modal`,
  omzet: (prefix: string) => `${prefix}-omzet`,
  tanggal: (prefix: string) => `${prefix}-tanggal`,
  jawaban: (prefix: string, atribut: string) => `${prefix}-jawaban-${atribut}`,
};
