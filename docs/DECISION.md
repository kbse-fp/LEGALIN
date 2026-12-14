# Decisions

This file records the decisions the team made while building the knowledge base, so everyone works from the same assumptions. Each decision says what was decided, why, which source supports it, and where it is applied in the repository and the proposal.

The team asked A to close the open discussion points from week 14. The decisions below were made on 30 November 2026 and take effect immediately. If you disagree with one, say so before the Thursday check; a change needs the agreement of the whole team and must be recorded here.

## Agreement

Tick your row once you have read this file and agree with every decision. If you disagree with one, write its number in the notes column instead of ticking.

| Role | Member | Agree | Notes |
| --- | --- | --- | --- |
| A, Knowledge engineer | | [ ] | Reset 2026-12-14 for D11 and D12 |
| B, Reasoning engineer | | [ ] | Reset 2026-12-14 for D11 and D12 |
| C, Integration engineer | | [ ] | |
| D, QA and report lead | | [ ] | |

## Summary

| # | Topic | Decision |
| --- | --- | --- |
| D1 | Halal for food and drink services | KBLI 56 follows the service schedule: obligation from 18 October 2028 at every scale |
| D2 | Shared-building exemption (Pasal 13) | Applies to KBLI 56 only; one question covers all four basic requirements |
| D3 | SPP-IRT regulation | Cite Peraturan BPOM 4/2024, not BPOM 22/2018 |
| D4 | KBLI 2025 mapping | Follow the BPS conversion table: 56101 and 56102 (2025) are both split codes |
| D5 | Peraturan BPS 6/2026 | No effect on the codes in scope |
| D6 | OSS versus the annex | The annex and the BPS table win; differences go into the report |
| D7 | Conditional PB UMKU | One row per scale where the annex lists only some scales |
| D8 | Article references | Sales thresholds cite Pasal 35 ayat (5); the self-declared certificate cites Pasal 131 ayat (2) |
| D9 | Fact count | 151 facts; proposal Table 6 updated |
| D10 | Missing information rows | `butuh_info/2` has one row per document (15 rows) |
| D11 | SPP-IRT exemptions (proposed) | Carried in the wording of the existing question, no new rule |
| D12 | Trigger questions per scale (proposed) | SKPL and SPP-IRT questions count as missing only at a scale the annex lists |

## D1. Halal for food and drink services

**Context.** PP 40/2026 amended PP 42/2024 and added Pasal 160 ayat (1a): the halal obligation for *produk jasa* for food, drink, and slaughtered products (except slaughter services) starts on 18 October 2028. The proposal assumed medium and large food businesses have been required since 17 October 2024.

**Decision.** Food and drink service activities (KBLI 56: restaurants, warung, cafes, caterers) are service products. Their phase-in ends on 17 October 2028 at every scale, so the obligation applies from 18 October 2028. The processed-food industry (KBLI 10) keeps the schedule in `jadwal_halal/3`: medium and large since 18 October 2024, micro and small from 18 October 2028.

**Why it is safe.** Ayat (1a) ends with "sebagaimana dimaksud pada ayat (1)", which can be read as limiting it to medium and large businesses or not. Both readings give the same result, because micro and small businesses already end their phase-in on 17 October 2028 under ayat (2).

**Applied in.** `jadwal_halal_jasa/3` in `kb/domain/halal.pl`, `kelompok_jasa/1` in `kb/domain/kbli.pl`, source `pp42_ps160_1a_2026`, `docs/DATABASE.md`, proposal background, Table 1, Table 5, section 5f.

**For B.** The halal rule picks `jadwal_halal_jasa/3` when the activity's `kbli/4` group is in `kelompok_jasa/1`, otherwise `jadwal_halal/3`.

## D2. Shared-building exemption (PP 28/2025 Pasal 13)

**Context.** Pasal 13 says a business in a shared building or trade/service complex whose manager already has "KKPR, PL, PBG, dan/atau SLF" does not need to meet the basic requirements. The proposal said the exemption was for service businesses only, and did not settle whether it covers all four documents at once.

**Decision.** The exemption applies to *pelaku usaha perdagangan/jasa*. In our scope that is KBLI 56 (service), not KBLI 10 (industry). It covers all four basic requirements together, through the single question `gedung_bersama_berizin`, whose text now names "KKPR, persetujuan lingkungan, PBG, dan/atau SLF".

**Why.** The article text says the business "tidak perlu memenuhi persyaratan dasar" as a whole, not per document. One question keeps the form short and matches the text.

**Applied in.** `kelompok_jasa/1` (the same fact as D1), `pertanyaan(gedung_bersama_berizin, ...)` in `kb/domain/ui.pl`, note on `pp28_ps13` in `docs/sources.csv`, proposal snippet 3 and section 5f.

**For B.** Define `kegiatan_jasa(U)` from `kbli/4` and `kelompok_jasa/1`.

## D3. SPP-IRT regulation

**Context.** The proposal cites Peraturan BPOM 22/2018 for SPP-IRT. JDIH BPK shows it was revoked by Peraturan BPOM 4/2024, in force since 16 February 2024.

**Decision.** Cite Peraturan BPOM 4/2024 (*Pedoman Penerbitan Sertifikat Pemenuhan Komitmen Produksi Pangan Olahan Industri Rumah Tangga*).

**Open point (closed 2026-12-07).** The article that requires SPP-IRT has been read from the regulation text: Pasal 3 ayat (1) and (2) require SPP-IRT for certain processed food made by a household industry and sold in retail packaging, ayat (3) exempts food with a shelf life under 7 days, ready-to-eat food, and unprocessed food, and Pasal 4 ayat (1) names the Bupati/Wali Kota as issuer. The `pasal_atau_baris` column of `bpom4_2024` now gives these articles.

**Applied in.** Source `bpom4_2024`, proposal Table 1.

## D4. KBLI 2025 mapping

**Context.** Proposal Table 4 was built by the team from the KBLI 2025 descriptions before BPS published its conversion table.

**Decision.** Follow the BPS *Tabel Konversi KBLI 2020–2025* (April 2026):

| KBLI 2025 | Lampiran I codes (KBLI 2020) | Pattern |
| --- | --- | --- |
| 56101 | 56101, 56102, 56109 | pecah |
| 56102 | 56103, 56104, 56109 | pecah |
| 56210, 56290, 56303, 56304, 56306, 10710, 10750, 10792 | the same code | satu_satu |

**Consequence.** A user with KBLI 2025 code 56102 must answer `pilih_kbli`, because 56103 at small scale needs SLHS while the other two codes need HSP.

**Applied in.** `kb/domain/konversi.pl` (14 rows), `kb/domain/kbli.pl` (10 KBLI 2025 codes), source `bps_konversi_2026`, proposal Table 4 and section 5d.

## D5. Peraturan BPS 6/2026

**Context.** BPS amended Peraturan BPS 7/2025 (KBLI 2025) in September 2026.

**Decision.** No change to the knowledge base. The official abstract on JDIH BPS lists only codes 27201, 27203, and 68122 as changed; none is in our scope. The full annex could not be read, which is noted in the register.

**Applied in.** Note on `bps_konversi_2026` in `docs/sources.csv`.

## D6. OSS versus the annex

**Context.** The cross-check of five codes on OSS found two differences:

- OSS lists a micro scale for 10710 (rendah) and 10750 (menengah rendah); Lampiran I.F has no micro row for them.
- OSS says 2 KBLI 2020 codes were merged into 56101 (2025); the BPS table lists 3, including 56109.

**Decision.** The annex of PP 28/2025 is the legal source and the BPS table is the official conversion, so both win over OSS. Micro industry codes stay "not listed" and give *Belum Dapat Ditentukan*. Both differences are reported in the evaluation chapter with both sources.

**Applied in.** Comments in `kb/domain/risiko.pl`.

## D7. Conditional PB UMKU per scale

**Context.** The schema allowed one `pb_umku_bersyarat/5` row per code and document, with the scale left open. But the annex lists SKPL on 56101 for small, medium, and large only, and SPP-IRT on 10710 for small and medium only.

**Decision.** Use one row per scale in those cases (6 rows instead of 3). The key becomes (Kode, Skala, Dokumen). A row may still leave the scale open when the annex lists every scale, as for SKPL on 56303.

**Applied in.** `kb/domain/pb_umku.pl`, `kb/schema.pl`, `docs/DATABASE.md`.

## D8. Article references

**Decision.**

- Sales thresholds for business scale cite PP 7/2021 Pasal 35 **ayat (5)** (`pp7_ps35_5`). Ayat (4) only says annual sales are used for *kemudahan*.
- The self-declared form of the Sertifikat Standar cites PP 28/2025 Pasal 131 **ayat (2)** (`pp28_ps131_2`). Ayat (1) only names the certificate.
- Each of Pasal 130 to 133 has its own source ID, so the explanation can cite the exact article.

**Applied in.** `kb/sources.pl`, `docs/sources.csv`, `docs/API.md`, proposal section 5h.

## D9. Fact count

**Decision.** The knowledge base has 151 facts, counted by `make register`:

| Group | Facts |
| --- | --- |
| `kbli` (13 Lampiran codes, 10 KBLI 2025 codes) | 23 |
| `konversi_kbli` | 14 |
| `risiko_kbli` | 37 |
| `pb_umku` (32 from I.L, 9 from I.F) | 41 |
| `pb_umku_bersyarat` | 6 |
| `ambang_skala` | 8 |
| `izin_risiko` | 7 |
| `persyaratan_dasar` | 4 |
| `jadwal_halal` | 4 |
| `jadwal_halal_jasa` | 4 |
| `kelompok_jasa` | 3 |
| **Total** | **151** |

**Applied in.** Proposal Table 6, `docs/DATABASE.md`, `tests/check_register.pl`.

## D10. Missing information rows

**Decision.** `butuh_info/2` has one row per document (15 rows), so constraint C10 passes. The risk-based documents and the PB UMKU need the activity and the scale; the basic requirements need the activity and `gedung_bersama_berizin`; SKPL and SPP-IRT also need their trigger question; the halal certificate needs the activity (for D1), the sales scale, and `produk_wajib_halal`.

**For B.** Check these rows against the status rules when you write them, and change them here if a rule needs a different attribute list.

**Applied in.** `kb/domain/ui.pl`, `docs/DATABASE.md`. D12 narrows when the trigger questions count as missing.

## D11. SPP-IRT exemptions (proposed 2026-12-14, pending agreement)

**Context.** Peraturan BPOM 4/2024 Pasal 3 ayat (1) and (2) require SPP-IRT for *pangan olahan tertentu* made by a household industry (IRTP) and sold in retail packaging. Ayat (3) exempts (a) processed food with a shelf life under 7 days, (b) *pangan siap saji*, and (c) unprocessed food. The rules ask one question, `diproduksi_industri_rumah_tangga`, whose old wording ("dibuat di rumah ... untuk dijual dalam kemasan") did not mention the exemptions, so an exempt bakery that answered "Ya" got SPP-IRT as Wajib.

**Decision.** Keep the rule and the attribute. Reword the question so that "Ya" means the product falls under ayat (1) and is not exempt under ayat (3): made by a household industry, sold in retail packaging, and not ready-to-eat food or food with a shelf life under 7 days. The explanation text names Pasal 3 and the exemptions. The rules are frozen (week 16), and this change needs no rule, predicate, or API change.

**Why.** It models the regulation exactly with one question, and the existing trigger mechanism (`pb_umku_bersyarat/5`) already gives the right status for each answer. A separate exemption question would add a predicate, a `butuh_info/2` change, API and form changes after the code freeze.

**Limitation.** "Pangan olahan tertentu" is not broken down further, and the regulation's text gives no definition of *pangan siap saji*; the owner judges this when answering. Reported in Chapter 6.

**Applied in.** `pertanyaan(diproduksi_industri_rumah_tangga, ...)` in `kb/domain/ui.pl`, the short label in `web/src/features/profile/pertanyaanSingkat.ts`, the mock in `web/src/api/mock/fixtures.ts`. Source `bpom4_2024` (Pasal 3 ayat (1) to (3)), read in the regulation text on 2026-12-14.

## D12. Trigger questions per scale (proposed 2026-12-14, pending agreement)

**Context.** D7 lists SKPL on 56101 for kecil, menengah, and besar only, and SPP-IRT on 10710 for kecil and menengah only. `atribut_relevan/3` counted the trigger question as missing whenever the activity had a conditional row at any scale. A micro restaurant that left the alcohol question empty got SKPL as Belum Dapat Ditentukan, and a large bakery got SPP-IRT as Belum Dapat Ditentukan, although no answer could make either document Wajib. Test cases TC-07 and TC-16 found this.

**Decision.** A trigger question counts as missing only when some activity has a `pb_umku_bersyarat/5` row for that document at the profile's scale (or a row with an open scale). While the capital is unknown, any row counts, and the scale is reported as missing as well.

**Why.** It is what F11 (the relevance filter) and D10 intend: ask only what can change the answer. The change can only turn Belum Dapat Ditentukan into Tidak Wajib where the annex lists no such permit for that scale, so it cannot hide a Wajib.

**Applied in.** `kondisi_relevan/3` in `kb/rules/status.pl`, tests in `tests/test_rules.pl` and cases TC-07 and TC-16. A fix for failing tests after the rule freeze, so D approves it.

## Changing a decision

1. Write the proposed change as a new section at the end of this file, with the reason and the source.
2. Get the agreement of all four members, then update the affected files and this file in the same commit.
3. Run `make test-kb` and `make register` before pushing.
