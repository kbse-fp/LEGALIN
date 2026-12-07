# API

The LEGALIN API is a small JSON-over-HTTP interface served by the SWI-Prolog process. It has six endpoints: three read reference data, two run the reasoning, and one checks health. This document is the contract between the frontend (C) and the reasoning engine (B). Any change to it goes in the same pull request as the matching change to `server/` and `web/src/api/types.ts`.

## Basics

| Item | Value |
| --- | --- |
| Base URL, development | `http://localhost:5173/api` (Vite proxies to port 8080) |
| Base URL, demo build | `http://localhost:8080/api` |
| Format | JSON, UTF-8, `Content-Type: application/json` |
| Authentication | None |
| Versioning | None; one version, changed only through this document |
| Maximum request body | 16 KB |

### Authentication

The API has no authentication. LEGALIN is a public information tool with no accounts, and it stores nothing a user sends: each profile exists only for the duration of its request. If the app is ever deployed beyond a local demo, put it behind a reverse proxy that adds HTTPS and rate limiting; the API itself does not need to change.

### Conventions

- **Keys are Indonesian snake_case** and match the knowledge base: `kegiatan`, `modal`, `omzet`, `jawaban`, `tanggal_periksa`.
- **Enumerated values are the knowledge base atoms**, as strings: `"mikro"`, `"menengah_rendah"`, `"wajib"`, `"belum_dapat_ditentukan"`.
- **Money** is an integer number of rupiah. No decimals, no separators.
- **Dates** are `"YYYY-MM-DD"`.
- **`null` means unknown.** A `null` capital, sales figure, or answer is not sent to the rules as a fact, which is how the three-status logic tells "no" from "not known yet".
- **KBLI codes are strings** of five digits, such as `"56102"`.

## Endpoints

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/api/health` | Server and knowledge base status |
| GET | `/api/kbli` | KBLI codes the app supports, with their KBLI 2025 mapping |
| GET | `/api/pertanyaan` | The yes/no questions and their help texts |
| GET | `/api/sumber/{id}` | One regulation reference |
| POST | `/api/evaluasi` | Evaluate one business profile |
| POST | `/api/bandingkan` | Evaluate two profiles and list what changed |

---

### GET `/api/health`

Response `200`:

```json
{
  "status": "ok",
  "versi_kb": "2026-11-30",
  "jumlah_fakta": 151,
  "mode_aturan": "aktif"
}
```

`versi_kb` is the date of the last knowledge base change, taken from a `meta(versi_kb, Tanggal)` fact, or `null` while the knowledge base has no such fact. `jumlah_fakta` counts the fact groups of DATABASE.md ("Size"). `mode_aturan` is `"aktif"` when the rules in `kb/rules/` are loaded, and `"stub"` when they are not: in stub mode `POST /api/evaluasi` and `POST /api/bandingkan` answer with the example in this document (stored in `server/stub/evaluasi.json`), so the frontend can be built before the rules are merged. The reference endpoints always read the real knowledge base.

---

### GET `/api/kbli`

Query parameters:

| Name | Required | Values |
| --- | --- | --- |
| `versi` | no | `kbli2020` or `kbli2025`; both when omitted |

Response `200`:

```json
{
  "kbli": [
    {
      "versi": "kbli2025",
      "kode": "56101",
      "judul": "Aktivitas Penyediaan Makanan di Bangunan Tetap",
      "kelompok": "penyediaan_makanan",
      "pola": "pecah",
      "padanan": [
        { "kode": "56101", "judul": "Restoran" },
        { "kode": "56102", "judul": "Warung/Rumah Makan" }
      ]
    },
    {
      "versi": "kbli2020",
      "kode": "56102",
      "judul": "Warung/Rumah Makan",
      "kelompok": "penyediaan_makanan",
      "pola": null,
      "padanan": []
    }
  ]
}
```

`padanan` lists the Lampiran I codes a KBLI 2025 code maps to. When `pola` is `"pecah"`, the frontend must ask the user to choose one and send the choice in `pilihan_kbli`.

---

### GET `/api/pertanyaan`

Response `200`:

```json
{
  "pertanyaan": [
    {
      "atribut": "gedung_bersama_berizin",
      "teks": "Apakah usaha Anda berada di gedung bersama yang pengelolanya sudah memiliki persyaratan dasar?",
      "penjelasan": "Contoh: kios di mal atau pusat jajanan yang dikelola satu pengelola."
    },
    {
      "atribut": "produk_wajib_halal",
      "teks": "Apakah produk Anda termasuk produk yang wajib bersertifikat halal?",
      "penjelasan": "Makanan dan minuman pada umumnya termasuk, kecuali produk yang berasal dari bahan yang diharamkan."
    }
  ]
}
```

---

### GET `/api/sumber/{id}`

Response `200`:

```json
{
  "id": "lamp_IL_14",
  "dokumen": "PP 28/2025",
  "pasal": "Lampiran I.L No. 14",
  "url": "https://...",
  "diakses": "2026-11-30"
}
```

Response `404` when the ID does not exist (see Errors).

---

### POST `/api/evaluasi`

Evaluates one business profile and returns a status for every document in scope.

#### Request

```json
{
  "kegiatan": [
    { "versi": "kbli2020", "kode": "56102" }
  ],
  "pilihan_kbli": {},
  "modal": 200000000,
  "omzet": 600000000,
  "jawaban": {
    "gedung_bersama_berizin": null,
    "produk_wajib_halal": "ya",
    "menjual_minuman_beralkohol": "tidak",
    "diproduksi_industri_rumah_tangga": null
  },
  "tanggal_periksa": "2026-11-30"
}
```

| Field | Type | Required | Rules |
| --- | --- | --- | --- |
| `kegiatan` | array | yes | 1 to 5 items; no duplicates |
| `kegiatan[].versi` | string | yes | `kbli2020` or `kbli2025` |
| `kegiatan[].kode` | string | yes | Must exist in `GET /api/kbli` for that version |
| `pilihan_kbli` | object | no | Keys: KBLI 2025 codes with `pola: "pecah"`; values: one of their `padanan` codes |
| `modal` | integer or null | no | ≥ 0; capital excluding land and buildings |
| `omzet` | integer or null | no | ≥ 0; annual sales |
| `jawaban` | object | no | Keys from `GET /api/pertanyaan`; values `"ya"`, `"tidak"`, or `null` |
| `tanggal_periksa` | string | no | `YYYY-MM-DD`; today on the server when omitted |

Unknown keys are rejected, so a typo in a field name fails loudly instead of silently becoming "unknown".

#### Response `200`

The example is a micro warung makan checked on 30 November 2026. It shows all three statuses.

```json
{
  "tanggal_periksa": "2026-11-30",
  "skala": {
    "usaha": {
      "nilai": "mikro",
      "dasar": "modal",
      "teks": "Modal Rp200.000.000 tidak lebih dari Rp1.000.000.000",
      "sumber": { "id": "pp7_ps35_3", "dokumen": "PP 7/2021", "pasal": "Pasal 35 ayat (3)" }
    },
    "kemudahan": {
      "nilai": "mikro",
      "dasar": "omzet",
      "teks": "Hasil penjualan tahunan Rp600.000.000 tidak lebih dari Rp2.000.000.000",
      "sumber": { "id": "pp7_ps35_5", "dokumen": "PP 7/2021", "pasal": "Pasal 35 ayat (5)" }
    }
  },
  "kegiatan": [
    {
      "versi_input": "kbli2020",
      "kode_input": "56102",
      "kode_lampiran": "56102",
      "judul": "Warung/Rumah Makan",
      "status": "tercantum",
      "risiko": "menengah_rendah",
      "sumber": { "id": "lamp_IL_14", "dokumen": "PP 28/2025", "pasal": "Lampiran I.L No. 14" },
      "mulai_operasi": "Setelah NIB terbit dan pernyataan mandiri disampaikan melalui OSS"
    }
  ],
  "dokumen": [
    {
      "id": "nib",
      "nama": "Nomor Induk Berusaha (NIB)",
      "kategori": "pb_berbasis_risiko",
      "status": "wajib",
      "alasan": [
        {
          "jenis": "via_risiko",
          "kegiatan": "56102",
          "langkah": [
            { "teks": "Skala usaha mikro", "sumber": { "id": "pp7_ps35_3", "dokumen": "PP 7/2021", "pasal": "Pasal 35 ayat (3)" } },
            { "teks": "Tingkat risiko menengah rendah untuk KBLI 56102 skala mikro", "sumber": { "id": "lamp_IL_14", "dokumen": "PP 28/2025", "pasal": "Lampiran I.L No. 14" } },
            { "teks": "Risiko menengah rendah mewajibkan NIB", "sumber": { "id": "pp28_ps131_1", "dokumen": "PP 28/2025", "pasal": "Pasal 131 ayat (1)" } }
          ]
        }
      ],
      "info_kurang": [],
      "catatan": []
    },
    {
      "id": "hsp",
      "nama": "Label Higiene Sanitasi Pangan (HSP)",
      "kategori": "pb_umku",
      "status": "wajib",
      "alasan": [
        {
          "jenis": "pb_umku",
          "kegiatan": "56102",
          "langkah": [
            { "teks": "KBLI 56102 skala mikro memerlukan Label HSP", "sumber": { "id": "lamp_IL_14", "dokumen": "PP 28/2025", "pasal": "Lampiran I.L No. 14" } }
          ]
        }
      ],
      "info_kurang": [],
      "catatan": []
    },
    {
      "id": "slhs",
      "nama": "Sertifikat Laik Higiene Sanitasi (SLHS)",
      "kategori": "pb_umku",
      "status": "tidak_wajib",
      "alasan": [
        { "jenis": "tidak_ada_aturan_pemicu", "kegiatan": null, "langkah": [] }
      ],
      "info_kurang": [],
      "catatan": []
    },
    {
      "id": "kkpr",
      "nama": "Kesesuaian Kegiatan Pemanfaatan Ruang (KKPR)",
      "kategori": "persyaratan_dasar",
      "status": "belum_dapat_ditentukan",
      "alasan": [],
      "info_kurang": [
        {
          "atribut": "gedung_bersama_berizin",
          "teks": "Apakah usaha Anda berada di gedung bersama yang pengelolanya sudah memiliki persyaratan dasar?",
          "sumber": { "id": "pp28_ps13", "dokumen": "PP 28/2025", "pasal": "Pasal 12 dan 13" }
        }
      ],
      "catatan": []
    },
    {
      "id": "sertifikat_halal",
      "nama": "Sertifikat Halal",
      "kategori": "halal",
      "status": "tidak_wajib",
      "alasan": [
        {
          "jenis": "belum_berlaku",
          "kegiatan": null,
          "langkah": [
            { "teks": "Skala mikro menurut hasil penjualan tahunan", "sumber": { "id": "pp7_ps35_5", "dokumen": "PP 7/2021", "pasal": "Pasal 35 ayat (5)" } },
            { "teks": "Masa penahapan wajib halal untuk usaha mikro dan kecil berakhir 17 Oktober 2028", "sumber": { "id": "pp42_ps160_perubahan_2026", "dokumen": "PP 42/2024 sebagaimana diubah", "pasal": "Pasal 160" } }
          ]
        }
      ],
      "info_kurang": [],
      "catatan": ["Kewajiban berlaku mulai 18 Oktober 2028."]
    }
  ],
  "ringkasan": { "wajib": 3, "tidak_wajib": 8, "belum_dapat_ditentukan": 4 }
}
```

The example shows five of the fifteen documents; `ringkasan` counts all fifteen.

#### Response fields

| Field | Meaning |
| --- | --- |
| `skala.usaha` | Scale from capital, used for risk; `null` when `modal` is unknown |
| `skala.kemudahan` | Scale from annual sales, used for halal; `null` when `omzet` is unknown |
| `kegiatan[].status` | `tercantum` (has a Lampiran I row), `tidak_tercantum` (no row for this scale), `perlu_pilihan` (split code, no choice yet), or `skala_belum_diketahui` (capital unknown, so the row cannot be looked up) |
| `kegiatan[].risiko` | Risk level, or `null` unless `status` is `tercantum` |
| `kegiatan[].mulai_operasi` | When the business may start operating, for that activity's risk level |
| `dokumen[]` | Every document in scope, always; sorted by category, then by `wajib`, `belum_dapat_ditentukan`, `tidak_wajib` |
| `dokumen[].status` | `wajib`, `tidak_wajib`, or `belum_dapat_ditentukan` |
| `dokumen[].alasan` | For `wajib`: every reason that requires the document, one per activity or rule. For `tidak_wajib`: the exception or `tidak_ada_aturan_pemicu`. For `belum_dapat_ditentukan`: the blocking reason when it is not missing data, such as `kombinasi_tidak_tercantum` |
| `dokumen[].alasan[].jenis` | `via_risiko`, `pb_umku`, `pb_umku_bersyarat`, `persyaratan_dasar`, `halal`, `pengecualian`, `belum_berlaku`, `tidak_ada_aturan_pemicu`, `kombinasi_tidak_tercantum`, `perlu_pilihan_kbli` |
| `dokumen[].info_kurang` | What the user must fill in before the document can be decided; empty unless the status is `belum_dapat_ditentukan`. `atribut` is a question attribute, `kegiatan`, `skala` (capital), `skala_kemudahan` (annual sales), or `pilih_kbli`. `sumber` is the article that makes the item matter, or `null` when no single article applies |
| `dokumen[].catatan` | Notes that are not reasons, such as Pasal 234 ayat (2) for low-risk UMK (NIB also counts as the halal statement) |

---

### POST `/api/bandingkan`

Evaluates two profiles and lists the documents whose status changed.

#### Request

```json
{
  "sebelum": { "kegiatan": [{ "versi": "kbli2020", "kode": "56101" }], "modal": 800000000, "omzet": 1500000000, "jawaban": {}, "tanggal_periksa": "2026-11-30" },
  "sesudah": { "kegiatan": [{ "versi": "kbli2020", "kode": "56101" }], "modal": 3000000000, "omzet": 1500000000, "jawaban": {}, "tanggal_periksa": "2026-11-30" }
}
```

Each side follows the `POST /api/evaluasi` request format and is validated the same way.

#### Response `200`

```json
{
  "sebelum": { "...": "same shape as the evaluasi response" },
  "sesudah": { "...": "same shape as the evaluasi response" },
  "perubahan": [
    {
      "dokumen": "sertifikat_standar_terverifikasi",
      "nama": "Sertifikat Standar (terverifikasi)",
      "dari": "tidak_wajib",
      "ke": "wajib",
      "penyebab": "Skala usaha berubah dari mikro ke kecil"
    }
  ]
}
```

`perubahan` is empty when nothing changed. When both profiles have the same `tanggal_periksa`, the rules explain each change (`bandingkan/3`). When the dates differ, every change is attributed to the date: `"Tanggal pemeriksaan berubah dari 2024-01-01 ke 2026-11-30"`.

Validation errors name the side in `field`, for example `"sesudah.modal"`.

## Errors

Every error uses the same body:

```json
{
  "error": {
    "kode": "validasi_gagal",
    "pesan": "Modal usaha tidak boleh bernilai negatif.",
    "field": "modal"
  }
}
```

`pesan` is written in Bahasa Indonesia, so the frontend can show it to the user as is. `field` is the JSON path of the offending input, or `null`.

| HTTP | `kode` | When |
| --- | --- | --- |
| 400 | `json_tidak_valid` | The body is not valid JSON |
| 400 | `validasi_gagal` | A field is missing, has the wrong type, is out of range, or is unknown |
| 404 | `tidak_ditemukan` | Unknown path, or an unknown `{id}` in `/api/sumber/{id}` |
| 405 | `metode_tidak_diizinkan` | Wrong HTTP method for the path |
| 413 | `body_terlalu_besar` | Request body over 16 KB |
| 422 | `kbli_tidak_dikenal` | A KBLI code is well formed but not in the knowledge base |
| 422 | `pilihan_kbli_tidak_valid` | A `pilihan_kbli` value is not one of that code's `padanan` |
| 500 | `kesalahan_server` | Unexpected error; details go to the server log only |

Missing information is **not** an error. A profile with no capital, no sales, and no answers returns `200`, with most documents marked `belum_dapat_ditentukan` and their `info_kurang` filled in.

## TypeScript types

`web/src/api/types.ts` mirrors this document; it also has the reference-data, result, and compare types. The core types:

```ts
export type Status = "wajib" | "tidak_wajib" | "belum_dapat_ditentukan";
export type Skala = "mikro" | "kecil" | "menengah" | "besar";
export type Risiko = "rendah" | "menengah_rendah" | "menengah_tinggi" | "tinggi";
export type YaTidak = "ya" | "tidak" | null;

export interface Sumber { id: string; dokumen: string; pasal: string }
export interface Langkah { teks: string; sumber: Sumber }
export interface InfoKurang { atribut: string; teks: string; sumber: Sumber | null }

export interface ProfilUsaha {
  kegiatan: { versi: "kbli2020" | "kbli2025"; kode: string }[];
  pilihan_kbli?: Record<string, string>;
  modal?: number | null;
  omzet?: number | null;
  jawaban?: Record<string, YaTidak>;
  tanggal_periksa?: string;
}

export interface HasilDokumen {
  id: string;
  nama: string;
  kategori: "pb_berbasis_risiko" | "persyaratan_dasar" | "pb_umku" | "halal";
  status: Status;
  alasan: { jenis: string; kegiatan: string | null; langkah: Langkah[] }[];
  info_kurang: InfoKurang[];
  catatan: string[];
}

export interface ApiError { error: { kode: string; pesan: string; field: string | null } }
```

## Testing the API by hand

```bash
curl -s http://localhost:8080/api/health

curl -s -X POST http://localhost:8080/api/evaluasi \
  -H "Content-Type: application/json" \
  -d '{"kegiatan":[{"versi":"kbli2020","kode":"56102"}],"modal":200000000,"omzet":600000000,"jawaban":{"produk_wajib_halal":"ya"},"tanggal_periksa":"2026-11-30"}'
```
