# Data Model

LEGALIN has no separate database. The Prolog knowledge base is the data store: regulation facts are static Prolog files loaded at startup, and a user's business profile lives in thread-local working memory only for the length of one request. This document describes that data the way a database schema would: entities, fields, keys, relationships, constraints, and indexing.

## Why no database

- **Nothing needs to persist.** There are no user accounts and no saved history in scope. The what-if comparison sends both profiles in one request, so it needs no storage either.
- **The knowledge must be inference-ready.** Facts stored in SQL would have to be loaded into Prolog before every query anyway.
- **Less to build, test, and explain.** A database would add a schema, migrations, a driver, and security concerns, and none of these earn marks in the course rubric.
- **Privacy by default.** Business capital and sales figures are never written to disk.

If saved profiles become a requirement later, SQLite through SWI-Prolog's ODBC or `prosqlite` pack is the suggested route, and only for the case data. Regulation facts stay in Prolog.

## Two kinds of data

| Kind | Where | Lifetime | Written by | Read by |
| --- | --- | --- | --- | --- |
| Domain facts | `kb/domain/*.pl`, `kb/sources.pl` | Loaded at server start; read-only | Knowledge engineer (A), by hand from the regulations | Rules |
| Case facts (working memory) | `kb/case.pl` (thread-local predicates) | One request | `server/json_io.pl` from the request body | Rules |

Absence of a case fact means "unknown", never "no". This convention is what makes the third status, Belum Dapat Ditentukan, possible.

## Entity relationships

```mermaid
erDiagram
    KBLI ||--o{ RISIKO_KBLI : "has a risk row per scale"
    KBLI ||--o{ PB_UMKU : "carries fixed permits"
    KBLI ||--o{ PB_UMKU_BERSYARAT : "carries conditional permits"
    KBLI ||--o{ KONVERSI_KBLI : "is the Lampiran I target of"
    SKALA ||--o{ RISIKO_KBLI : "qualifies"
    SKALA ||--o{ AMBANG_SKALA : "has thresholds"
    SKALA ||--o{ JADWAL_HALAL : "has a phase-in end date"
    TINGKAT_RISIKO ||--o{ RISIKO_KBLI : "is assigned in"
    TINGKAT_RISIKO ||--|{ IZIN_RISIKO : "requires"
    TINGKAT_RISIKO ||--|| MULAI_OPERASI : "allows operation when"
    DOKUMEN ||--o{ IZIN_RISIKO : "is required by"
    DOKUMEN ||--o{ PB_UMKU : "is"
    DOKUMEN ||--o{ PB_UMKU_BERSYARAT : "is"
    DOKUMEN ||--o| PERSYARATAN_DASAR : "may be"
    DOKUMEN ||--|| BUTUH_INFO : "needs attributes"
    PERTANYAAN ||--o{ PB_UMKU_BERSYARAT : "is the condition of"
    SUMBER ||--o{ RISIKO_KBLI : "is cited by"
    SUMBER ||--o{ PB_UMKU : "is cited by"
    SUMBER ||--o{ PB_UMKU_BERSYARAT : "is cited by"
    SUMBER ||--o{ JADWAL_HALAL : "is cited by"
```

Case facts relate to these through values: `kbli_pengguna/3` holds a KBLI code, `jawaban/3` holds an attribute from `pertanyaan/3`.

## Domain entities

Field types: `atom` (Prolog atom), `code` (quoted KBLI code such as `'56102'`), `int` (integer rupiah), `date` (`date(Y, M, D)`), `text` (quoted atom for display), `list`.

### `kbli/4`: activities

| Field | Type | Allowed values / notes |
| --- | --- | --- |
| Versi | atom | `kbli2020` (codes used in Lampiran I) or `kbli2025` |
| Kode | code | Five digits |
| Judul | text | Official title in that version |
| Kelompok | atom | `penyediaan_makanan`, `penyediaan_minuman`, `jasa_boga`, `industri_pangan_olahan` |

Key: (Versi, Kode). The same code can appear in both versions with different meanings, for example `'56102'`.

### `konversi_kbli/3`: KBLI 2025 to Lampiran I mapping

| Field | Type | Notes |
| --- | --- | --- |
| Kode2025 | code | Must exist as `kbli(kbli2025, Kode2025, _, _)` |
| KodeLampiran | code | Must exist as `kbli(kbli2020, KodeLampiran, _, _)` |
| Pola | atom | `satu_satu` or `pecah` |

Key: (Kode2025, KodeLampiran). A code with pattern `pecah` has two or more rows; the user picks one through the `pilih_kbli` question.

### `ambang_skala/3`: scale thresholds (PP 7/2021 Pasal 35)

| Field | Type | Notes |
| --- | --- | --- |
| Kriteria | atom | `modal` or `omzet` |
| Skala | atom | `mikro`, `kecil`, `menengah`, `besar` |
| Batas | int or atom | Upper bound in rupiah, inclusive; `tak_terbatas` for `besar` |

Key: (Kriteria, Skala). Exactly 8 rows.

### `risiko_kbli/4`: risk per activity and scale (Lampiran I)

| Field | Type | Notes |
| --- | --- | --- |
| Kode | code | A `kbli2020` code |
| Skala | atom | One of the four scales |
| Risiko | atom | `rendah`, `menengah_rendah`, `menengah_tinggi`, `tinggi` |
| Ref | atom | Source ID, for example `lamp_IL_14` |

Key: (Kode, Skala). A missing row is meaningful: the combination is not listed in Lampiran I, and the rules return Belum Dapat Ditentukan rather than guessing.

### `izin_risiko/2` and `mulai_operasi/2`: documents and operation by risk level (Pasal 130 to 133)

| Predicate | Fields | Key | Notes |
| --- | --- | --- | --- |
| `izin_risiko/2` | Risiko, Dokumen | (Risiko, Dokumen) | 7 rows; every level includes `nib` |
| `mulai_operasi/2` | Risiko, Syarat | Risiko | 4 rows; Syarat is an atom such as `setelah_nib_dan_pernyataan_mandiri` |

### `pb_umku/4` and `pb_umku_bersyarat/5`: supporting permits (Lampiran I and II)

| Predicate | Fields | Key | Notes |
| --- | --- | --- | --- |
| `pb_umku/4` | Kode, Skala, Dokumen, Ref | (Kode, Skala, Dokumen) | Always applies to that KBLI and scale |
| `pb_umku_bersyarat/5` | Kode, Skala, Dokumen, Kondisi, Ref | (Kode, Skala, Dokumen) | Applies only when `jawaban(U, Kondisi, ya)`; Skala may be `_` for all scales. One row per scale when the annex lists the permit for some scales only (SKPL on 56101, SPP-IRT on 10710) |

### `persyaratan_dasar/1`: basic requirements (Pasal 12)

One field, Dokumen: `kkpr`, `persetujuan_lingkungan`, `pbg`, `slf`. Exactly 4 rows.

### `jadwal_halal/3`: halal phase-in (PP 42/2024 Pasal 160, as amended)

| Field | Type | Notes |
| --- | --- | --- |
| Skala | atom | Scale by annual sales |
| AkhirPenahapan | date | Last day of the phase-in; the obligation applies from the next day |
| Ref | atom | Source ID |

Key: Skala. Exactly 4 rows. Current values:

```prolog
jadwal_halal(mikro,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal(kecil,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal(menengah, date(2024,10,17), pp42_ps160).
jadwal_halal(besar,    date(2024,10,17), pp42_ps160).
```

The micro and small dates changed from 17 October 2026 to 17 October 2028 with PP 40/2026 (amending PP 42/2024, set 14 October 2026).

### `jadwal_halal_jasa/3` and `kelompok_jasa/1`: service products (PP 40/2026 Pasal 160 ayat (1a))

PP 40/2026 added Pasal 160 ayat (1a): the halal obligation for *produk jasa* for food, drink and slaughtered products (except slaughter services) starts on 18 October 2028. Team decision: food and drink service (KBLI 56: restaurants, warung, cafes, caterers) counts as such a service, so its phase-in ends on 17 October 2028 at every scale. Processed-food industry (KBLI 10) keeps `jadwal_halal/3`.

```prolog
jadwal_halal_jasa(mikro,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal_jasa(kecil,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal_jasa(menengah, date(2028,10,17), pp42_ps160_1a_2026).
jadwal_halal_jasa(besar,    date(2028,10,17), pp42_ps160_1a_2026).

kelompok_jasa(penyediaan_makanan).
kelompok_jasa(penyediaan_minuman).
kelompok_jasa(jasa_boga).
```

`kelompok_jasa/1` also decides who can use the Pasal 13 shared-building exemption, which applies to *pelaku usaha perdagangan/jasa*. The halal rule picks `jadwal_halal_jasa` when the activity's `kbli/4` group is in `kelompok_jasa/1`, otherwise `jadwal_halal`.

### `butuh_info/2`: what must be known before deciding a document

| Field | Type | Notes |
| --- | --- | --- |
| Dokumen | atom | A document ID |
| DaftarAtribut | list | Attributes from `pertanyaan/3`, plus `kegiatan`, `skala`, `skala_kemudahan` |

Key: Dokumen. Every document in `dokumen/3` has exactly one row. An attribute that belongs to a conditional permit or an exception only counts as needed when it is relevant to the profile: `diproduksi_industri_rumah_tangga` matters only if one of the activities carries SPP-IRT as a conditional permit, and `gedung_bersama_berizin` only for service activities. `info_kurang/3` applies this filter through `atribut_relevan/3`, so a warung is never asked about home-industry production. Example:

```prolog
butuh_info(nib,               [kegiatan, skala]).
butuh_info(kkpr,              [kegiatan, gedung_bersama_berizin]).
butuh_info(sertifikat_halal,  [kegiatan, skala_kemudahan, produk_wajib_halal]).
butuh_info(spp_irt,           [kegiatan, skala, diproduksi_industri_rumah_tangga]).

% all 15 rows are in kb/domain/ui.pl
```

### `dokumen/3` and `pertanyaan/3`: display data for the frontend

These two predicates are added by this document; they are not in the proposal. They keep display text in the knowledge base so the frontend never hard-codes document names or questions.

| Predicate | Fields | Notes |
| --- | --- | --- |
| `dokumen/3` | Id, Nama, Kategori | Kategori: `pb_berbasis_risiko`, `persyaratan_dasar`, `pb_umku`, `halal` |
| `pertanyaan/3` | Atribut, Teks, Penjelasan | Question shown to the user and a one-line hint |

Document IDs in scope:

| Id | Nama | Kategori |
| --- | --- | --- |
| `nib` | Nomor Induk Berusaha (NIB) | pb_berbasis_risiko |
| `sertifikat_standar_pernyataan_mandiri` | Sertifikat Standar (pernyataan mandiri) | pb_berbasis_risiko |
| `sertifikat_standar_terverifikasi` | Sertifikat Standar (terverifikasi) | pb_berbasis_risiko |
| `izin` | Izin | pb_berbasis_risiko |
| `kkpr` | Kesesuaian Kegiatan Pemanfaatan Ruang (KKPR) | persyaratan_dasar |
| `persetujuan_lingkungan` | Persetujuan Lingkungan | persyaratan_dasar |
| `pbg` | Persetujuan Bangunan Gedung (PBG) | persyaratan_dasar |
| `slf` | Sertifikat Laik Fungsi (SLF) | persyaratan_dasar |
| `slhs` | Sertifikat Laik Higiene Sanitasi (SLHS) | pb_umku |
| `hsp` | Label Higiene Sanitasi Pangan (HSP) | pb_umku |
| `spp_irt` | Sertifikat Produksi Pangan Industri Rumah Tangga (SPP-IRT) | pb_umku |
| `skpl` | Surat Keterangan Penjualan Langsung Minuman Beralkohol (SKPL) | pb_umku |
| `nkv` | Sertifikasi Nomor Kontrol Veteriner (NKV) | pb_umku |
| `pb_umku_pangan_olahan` | PB UMKU pangan olahan lainnya | pb_umku |
| `sertifikat_halal` | Sertifikat Halal | halal |

Question attributes in scope: `gedung_bersama_berizin`, `menjual_minuman_beralkohol`, `diproduksi_industri_rumah_tangga`, `produk_wajib_halal`, and `pilih_kbli(Kode)` for split KBLI codes.

### `sumber/3`: regulation references

| Field | Type | Notes |
| --- | --- | --- |
| Id | atom | Referenced by every fact and rule that cites a source |
| Dokumen | text | For example `'PP 28/2025'` |
| Pasal | text | Article, paragraph, or annex row, for example `'Lampiran I.L No. 14'` |

Key: Id. `docs/sources.csv` is the human-readable register of the same IDs, with the URL and access date of each document:

```csv
id,dokumen,pasal_atau_baris,url,diakses,catatan
lamp_IL_14,PP 28/2025,Lampiran I.L No. 14,https://...,2026-11-30,
pp42_ps160,PP 42/2024,Pasal 160,https://...,2026-11-30,
```

## Case entities (working memory)

All are declared `thread_local` in `kb/case.pl`. `U` is the profile ID generated per request.

| Predicate | Fields | Cardinality | Notes |
| --- | --- | --- | --- |
| `kbli_pengguna/3` | U, Versi, Kode | 1 to 5 per profile | At least one activity is required |
| `modal/2` | U, Nilai | 0 or 1 | Rupiah, integer, ≥ 0; absent when unknown |
| `omzet/2` | U, Nilai | 0 or 1 | Rupiah, integer, ≥ 0; absent when unknown |
| `jawaban/3` | U, Atribut, Nilai | 0 or 1 per attribute | Nilai is `ya` or `tidak`; absent when the user chose "Belum tahu" |
| `tanggal_periksa/1` | Tanggal | exactly 1 | Defaults to today on the server if the request omits it |

## Constraints

Prolog does not enforce constraints when facts are loaded, so `tests/test_kb_integrity.pl` checks every one of them. `make test` fails if any is broken.

| ID | Constraint |
| --- | --- |
| C1 | Every `Ref` in `risiko_kbli`, `pb_umku`, `pb_umku_bersyarat`, `jadwal_halal`, and `jadwal_halal_jasa` exists in `sumber/3` |
| C2 | Every `Kode` in `risiko_kbli`, `pb_umku`, and `pb_umku_bersyarat` exists as a `kbli2020` code |
| C3 | Every `konversi_kbli` row links an existing `kbli2025` code to an existing `kbli2020` code |
| C4 | A `kbli2025` code has exactly one row if its pattern is `satu_satu` and at least two if `pecah` |
| C5 | No duplicate (Kode, Skala) in `risiko_kbli` |
| C6 | Scale, risk, pattern, and category values come from the allowed sets in `schema.pl` |
| C7 | `ambang_skala` has 8 rows, and within each criterion the bounds increase from `mikro` to `menengah` |
| C8 | `izin_risiko` gives `nib` for all four risk levels |
| C9 | `jadwal_halal` and `jadwal_halal_jasa` each have exactly one row per scale |
| C10 | Every document produced by any `wajib_karena/3` clause has a `dokumen/3` row and a `butuh_info/2` row |
| C13 | Every attribute in `butuh_info/2` is `kegiatan`, `skala`, `skala_kemudahan`, or exists in `pertanyaan/3` |
| C14 | Every group in `kelompok_jasa/1` is used by at least one `kbli/4` row |
| C11 | Every `Kondisi` in `pb_umku_bersyarat` exists in `pertanyaan/3` |
| C12 | Every ID in `sumber/3` appears in `docs/sources.csv`, and the reverse |

Example check:

```prolog
test(c1_refs_exist, [forall(ref_dipakai(Ref))]) :-
    sumber(Ref, _, _).
```

## Indexing

SWI-Prolog indexes clauses automatically. It always indexes the first argument and builds just-in-time indexes on other arguments, or combinations of them, when a call binds them. At a few hundred facts, lookups are effectively instant, so no manual tuning is needed. Two conventions still matter:

- **Put the lookup key first.** Every domain predicate starts with the argument the rules usually know: `risiko_kbli(Kode, …)`, `pb_umku(Kode, …)`, `sumber(Id, …)`, `butuh_info(Dokumen, …)`.
- **Use atoms for codes.** KBLI codes are atoms (`'56102'`), so they index and unify cheaply and never lose leading zeros.

## Size

As entered and verified on 2026-11-30 (proposal Table 6 updated to match), before the display predicates and test profiles:

| Group | Facts |
| --- | --- |
| `kbli` (13 Lampiran codes + 10 KBLI 2025 codes) | 23 |
| `risiko_kbli` | 37 |
| `pb_umku` | 41 |
| `pb_umku_bersyarat` | 6 |
| `konversi_kbli` | 14 |
| `ambang_skala` | 8 |
| `izin_risiko` | 7 |
| `persyaratan_dasar` | 4 |
| `jadwal_halal` | 4 |
| `jadwal_halal_jasa` | 4 |
| `kelompok_jasa` | 3 |
| **Total** | **151** |

`dokumen/3` (15 rows), `pertanyaan/3` (5), `butuh_info/2` (15), `mulai_operasi/2` (4), and `sumber/3` add to this. The course minimum is 50.

## Changing the data

1. Find the value in the regulation text and add or update the row in `docs/sources.csv` first.
2. Edit the fact in `kb/domain/`, citing that source ID.
3. Run `make test-kb`. All constraints must pass.
4. If the change affects a test case's expected output, update the test in the same branch.
