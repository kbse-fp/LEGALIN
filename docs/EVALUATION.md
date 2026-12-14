# Evaluation

Results for report Chapter 6, as of 2026-12-14. The numbers in "Results" are the output of `make eval` (`tests/evaluate.pl`) over the 24 test cases in `tests/cases.pl` (described in `tests/cases.md`). Run `make eval` again after any change and replace that section.

## Method

- **Test cases.** 24 business profiles, each with the expected status of all 15 documents: 360 document decisions. The expected statuses were worked out by hand from the domain facts and the team decisions, not by running the rules (`tests/cases.md`, "How the expected outputs were made").
- **Accuracy.** Per document decision, and per case (all 15 documents right).
- **Confusion matrix.** Three classes: Wajib, Belum Dapat Ditentukan, Tidak Wajib.
- **Dangerous errors.** Tidak Wajib where the expected status was Wajib or Belum Dapat Ditentukan: the owner would skip a permit they may need.
- **Explanations.** Expected citations (document, source ID) present in the explanation; every Wajib document has a reason chain whose steps all cite a registered source. Whether each cited article says what the step claims is a manual check (below).
- **Consistency.** Each case run 10 times through the API path; the full result (statuses, reasons, missing data) must be identical.
- **Time.** CPU time per evaluation through the API path, without HTTP.

## Results

### Per case

Counts are wajib / belum dapat ditentukan / tidak wajib.

| Case | Profile | Expected | Actual | Match | Differences |
| --- | --- | --- | --- | --- | --- |
| TC-01 | Warung mikro, diperiksa 22 November 2026: halal belum berlaku | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-02 | Warung mikro yang sama, diperiksa 18 Oktober 2028: halal wajib | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-03 | Kedai minuman kecil di gedung bersama berizin: persyaratan dasar dikecualikan | 3 / 0 / 12 | 3 / 0 / 12 | yes |  |
| TC-04 | Makanan keliling mikro, gedung bersama belum dijawab, 17 Oktober 2028 (hari terakhir penahapan) | 3 / 4 / 8 | 3 / 4 / 8 | yes |  |
| TC-05 | Restoran kecil: risiko menengah tinggi, SLHS dan NKV | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-06 | Restoran menengah di mal, menjual minuman beralkohol: SKPL wajib, halal jasa 2028 | 5 / 0 / 10 | 5 / 0 / 10 | yes |  |
| TC-07 | Restoran mikro, minuman beralkohol belum dijawab: SKPL tidak tercantum untuk mikro | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-08 | Kedai makanan, modal tepat Rp1.000.000.000: masih mikro, HSP | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-09 | Kafe besar menjual minuman beralkohol: SKPL untuk semua skala | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-10 | Rumah makan lainnya kecil, produk tidak wajib halal, diperiksa 2029 | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-11 | Kedai makanan, modal Rp1.000.000.001: kecil, SLHS menggantikan HSP | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-12 | Minuman keliling menengah: kombinasi tidak tercantum di Lampiran I | 4 / 10 / 1 | 4 / 10 / 1 | yes |  |
| TC-13 | Industri roti mikro: tidak tercantum di Lampiran I.F (D6) | 4 / 10 / 1 | 4 / 10 / 1 | yes |  |
| TC-14 | Industri roti kecil, produksi rumah tangga: risiko rendah, SPP-IRT | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-15 | Industri roti menengah: halal wajib sejak 18 Oktober 2024 | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-16 | Industri roti besar, produksi rumah tangga belum dijawab: risiko tinggi, izin | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-17 | Industri makanan olahan kecil, diperiksa 18 Oktober 2028: halal wajib | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-18 | Industri kue basah besar, pertanyaan halal belum dijawab | 7 / 1 / 7 | 7 / 1 / 7 | yes |  |
| TC-19 | Warung dan kafe mikro, menjual minuman beralkohol: kewajiban digabung | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-20 | Kafe dan industri roti kecil di gedung bersama: industri tetap wajib persyaratan dasar | 8 / 0 / 7 | 8 / 0 / 7 | yes |  |
| TC-21 | KBLI 2025 56102 (kode terbagi) tanpa pilihan: semua belum dapat ditentukan | 0 / 15 / 0 | 0 / 15 / 0 | yes |  |
| TC-22 | KBLI 2025 56102 dengan pilihan 56103, skala kecil: SLHS | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-23 | KBLI 2025 56290 (satu ke satu), jasa boga menengah | 7 / 0 / 8 | 7 / 0 / 8 | yes |  |
| TC-24 | Jasa boga event, modal belum diisi: dokumen berbasis skala belum dapat ditentukan | 4 / 10 / 1 | 4 / 10 / 1 | yes |  |

### Accuracy

| Measure | Correct | Total | Accuracy |
| --- | --- | --- | --- |
| Document decisions | 360 | 360 | 100.00% |
| Cases with every document right | 24 | 24 | 100.00% |

### Confusion matrix

Rows are the expected status, columns the status the system gave.

| Expected \ Actual | Wajib | Belum dapat ditentukan | Tidak wajib | Recall |
| --- | --- | --- | --- | --- |
| Wajib | 150 | 0 | 0 | 100.00% |
| Belum dapat ditentukan | 0 | 50 | 0 | 100.00% |
| Tidak wajib | 0 | 0 | 160 | 100.00% |
| Precision | 100.00% | 100.00% | 100.00% | |

### Error types

| Error | Count | Why it matters |
| --- | --- | --- |
| Dangerous: tidak wajib, but expected wajib or belum dapat ditentukan | 0 | The owner skips a permit they may need |
| Missed wajib: expected wajib, got another status | 0 | Includes the dangerous errors above |
| Over-required: wajib, but expected another status | 0 | The owner prepares a permit they do not need |

### Explanations

| Check | Result |
| --- | --- |
| Expected citations found in the explanation | 63 of 63 |
| Wajib documents with a reason chain whose every step cites a source | 150 of 150 |
| Distinct sources cited across all cases | 22 (0 not in sumber/3) |

Whether each cited article really says what the step claims is checked by hand (trace validity), not here.

### Consistency

24 of 24 cases gave an identical full result (statuses, reasons, missing data) in 10 runs through the API path.

### Time

240 evaluations through the API path (JSON in, result dict out, no HTTP): mean 1.90 ms, max 4.57 ms CPU. Target: under 100 ms (docs/ARCHITECTURE.md).

## Before and after the D12 fix

The first run of the 24 cases (2026-12-14, before decision D12) gave:

| Measure | Before | After |
| --- | --- | --- |
| Document decisions right | 358 of 360 (99.44%) | 360 of 360 (100%) |
| Cases with every document right | 22 of 24 (91.67%) | 24 of 24 (100%) |
| Tidak Wajib expected, Belum given | 2 | 0 |
| Dangerous errors | 0 | 0 |

## Failure analysis

| Case | Symptom | Cause | Fix | Owner | Status |
| --- | --- | --- | --- | --- | --- |
| TC-07 | SKPL Belum Dapat Ditentukan for a micro restaurant with the alcohol question unanswered; expected Tidak Wajib | `atribut_relevan/3` counted the trigger question as relevant when the activity had a `pb_umku_bersyarat/5` row at any scale; Lampiran I.L No. 13 lists SKPL for 56101 only at small, medium, and large | `kondisi_relevan/3` checks the row at the profile's scale (D12) | B | Fixed, tests added in `tests/test_rules.pl` |
| TC-16 | SPP-IRT Belum Dapat Ditentukan for a large bakery with the home-industry question unanswered; expected Tidak Wajib | Same cause; Lampiran I.F No. 57 lists SPP-IRT for 10710 at small and medium only | Same fix | B | Fixed |
| (app audit) | `GET` of a path that is not a file in demo mode (`make run`), for example `/periksa`, gave a 500 whose body showed the server's absolute paths | `http_reply_from_files/3` fails on a missing file and throws on a path outside the folder; the dispatcher turns both into a 500 | `statis/2` in `server/api.pl` answers 404 | C | Fixed, tests in `tests/test_api.pl` (unit `statis`) |
| (fact audit) | The page numbers of `bps_konversi_2026` were off by one | Read from the PDF page index instead of the printed page number | Corrected to hlm. 197-198, 327-328, 393-394 in `docs/sources.csv`, `kb/sources.pl`, `kb/domain/konversi.pl`, README | A | Fixed |

Both rule failures were cautious answers (Belum where Tidak Wajib was right): the system asked a question that could not change the result. Neither could hide a Wajib.

## Fact audit (final, 2026-12-14)

Every domain fact group was re-read against the regulation PDFs in `Peraturan/` (text layer with `pdftotext -layout`; PP 40/2026 has no text layer and was read from page images).

| Fact group | Result |
| --- | --- |
| `risiko_kbli` (37) | Verified against Lampiran I.L rows 13-19, 22-24 and Lampiran I.F rows 57, 68, 78; every Ref matches its row; scales left out are absent in the annex |
| `pb_umku`, `pb_umku_bersyarat` (47) | Verified, including the scale cells of SKPL (56101 small to large; 56303 every scale) and SPP-IRT (10710 small and medium) |
| `kbli` (23) | Verified against the annex and the BPS conversion table (the KB follows the annex wording, D6) |
| `konversi_kbli` (14) | Mappings verified; no other KBLI 2025 code maps to an in-scope code except 56400 (out of scope). Page citation corrected |
| `ambang_skala` (8) | Verified, PP 7/2021 Pasal 35 ayat (3) and (5); upper bounds are inclusive ("sampai dengan paling banyak") |
| `jadwal_halal`, `jadwal_halal_jasa` (8) | Verified, PP 42/2024 Pasal 160 as rewritten by PP 40/2026: ayat (1) until 17 October 2024, ayat (1a) services from 18 October 2028, ayat (2) until 17 October 2028 |
| `izin_risiko`, `mulai_operasi` | Verified, PP 28/2025 Pasal 130 to 133 |
| `persyaratan_dasar` (4) | Verified, PP 28/2025 Pasal 12 ayat (1) and Pasal 13 |
| `bpom4_2024` | Pasal 3 ayat (1) to (3) and Pasal 4 ayat (1) read; the exemptions are now in the SPP-IRT question (D11) |

Not checked: Lampiran II of PP 28/2025 (named in `pb_umku.pl` as a source, no fact depends on it alone) and the OSS cross-check in `risiko.pl`, which was done on 2026-11-30.

The annexes are scanned; codes, scales, risk levels, and titles were readable, capitalisation and hyphenation in the text layer are not reliable.

## Trace validity

The automatic checks confirm that each step cites a registered source and that the expected citations are present. Whether each cited article says what its step claims still needs the manual check in the implementation plan (D with A): open each of the 24 cases, read every Wajib chain, and mark valid or invalid. The 22 distinct sources cited across the cases are the same IDs re-checked in the fact audit above.

## App audit (2026-12-14)

| Area | Check | Result |
| --- | --- | --- |
| Prolog suites | `make test`: KB integrity, rules, 24 cases, API, 8 CQs | All pass, no warnings |
| Frontend | `make lint`, `make test-web`, `make build` | Pass (35 tests) |
| Demo build | `make run`: index, assets, reference endpoints, health (`mode_aturan: aktif`, 151 facts) | Correct |
| Validation | Broken JSON, wrong types, decimal capital, invalid dates, six activities, unknown split choice, body over 16 KB, wrong content type | 400 or 413 with the right field and code |
| Isolation | 60 parallel requests with two different profiles | 60 of 60 answers matched their own profile |
| UI flow | Bakery (TC-14) entered in the browser on the demo build | 7 / 0 / 8, small scale, low risk, Lampiran I.F No. 57; no console errors |

## Limitations

- **Coverage.** Food and drink only: 13 KBLI 2020 codes and the 10 KBLI 2025 codes that map to them. No location check against spatial plans (RDTR): KKPR is reported as a requirement, not checked.
- **Owner judgement.** "Pangan olahan tertentu" and "pangan siap saji" (Peraturan BPOM 4/2024) and "produk wajib halal" are not broken down; the owner answers the question (D11).
- **Cautious answers by design.** A split KBLI 2025 code without a choice makes every document undetermined even when all its targets agree (TC-21); an unlisted (code, scale) pair or an unknown capital makes every scale-dependent document undetermined, including conditional permits the code never has (TC-12, TC-13, TC-24); a profile with only service activities and unknown sales gets halal as undetermined although the service date is the same at every scale. None of these can hide a Wajib.
- **Annex over OSS.** Micro 10710 and 10750 are undetermined because the annex lists no micro row, while OSS shows one (D6).
- **Ground truth.** The expected outputs were made by the team from the same facts the system uses; an error in a fact would appear in both. The fact audit above is the guard against that.
- **Time.** Regulations change: every fact carries its access date, and PP 40/2026 (October 2026) is the latest amendment included.
