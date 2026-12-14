# Demo script

About 8 minutes, five cases, one per inference scenario. Every case is also a test case in `tests/cases.pl`, so what the audience sees is exactly what `make test-cases` checks. The traces below are copied from the running system (2026-12-14). Talk in Bahasa Indonesia; the "Say" lines give the point to make, not a script to read.

If the proposal names its five inference scenarios differently, keep the cases and rename the headings to match the proposal.

## Before the demo

1. `make build` and `make run`, then open http://localhost:8080.
2. `make test` in a second terminal; keep its last lines on screen (all suites pass, 8 CQs OK).
3. Keep a Prolog console open as the fallback: `swipl kb/legalin.pl`.
4. Backup video: record this whole script once at full screen, and keep it on the laptop and in the shared drive.

| Min | Scenario | Case | Page |
| --- | --- | --- | --- |
| 0:00 | Opening | | Beranda |
| 0:45 | 1. Forward chaining with an explanation | TC-01 warung mikro | Pemeriksaan |
| 2:15 | 2. Time and what-if | TC-01 against TC-02 | Bandingkan |
| 3:30 | 3. Exceptions and conditional permits | TC-06 restoran di mal | Pemeriksaan |
| 4:45 | 4. Several activities | TC-20 kafe and roti | Pemeriksaan |
| 6:00 | 5. Three statuses and missing information | TC-21, then TC-22 | Pemeriksaan |
| 7:15 | Close: tests and evaluation | | terminal |

## Opening (45 s)

Say: a small food business does not know which permits it needs. LEGALIN reads PP 28/2025 with its annex, PP 7/2021, PP 42/2024 as amended by PP 40/2026, Peraturan BPOM 4/2024, and the BPS KBLI conversion, and answers each permit with Wajib, Tidak Wajib, or Belum Dapat Ditentukan, with the article behind every step. 151 facts, each with a source ID.

## 1. Forward chaining with an explanation (TC-01)

Input: KBLI 2020 **56102** Warung/Rumah Makan; modal **200.000.000**; penjualan **600.000.000**; gedung bersama **Tidak**; wajib halal **Ya**; tanggal **2026-11-22**.

Expected: 7 Wajib (NIB, Sertifikat Standar pernyataan mandiri, KKPR, Persetujuan Lingkungan, PBG, SLF, HSP), 0 Belum, 8 Tidak Wajib.

Open NIB and read the chain:

```
Skala usaha mikro menurut modal                                  PP 7/2021 Pasal 35 ayat (3)
Tingkat risiko KBLI 56102 untuk skala mikro adalah menengah rendah   PP 28/2025 Lampiran I.L No. 14
Risiko menengah rendah mewajibkan Nomor Induk Berusaha (NIB)      PP 28/2025 Pasal 131 ayat (1)
```

Say: the rules chain scale, then risk, then documents; each step is a fact with its own citation. Click a citation to show the source with its URL and access date (`GET /api/sumber/{id}`).

## 2. Time and what-if (TC-01 against TC-02)

On Bandingkan: left side the warung on **2026-11-22**, right side the same warung on **2028-10-18**.

Expected change: Sertifikat Halal, Tidak Wajib → Wajib, "Tanggal pemeriksaan berubah dari 2026-11-22 ke 2028-10-18".

Halal on the left:

```
Skala usaha mikro menurut hasil penjualan tahunan                PP 7/2021 Pasal 35 ayat (5)
Masa penahapan kewajiban halal berakhir 17 Oktober 2028,
setelah tanggal pemeriksaan                                      PP 42/2024 jo. PP 40/2026 Pasal 160 ayat (2)
```

Say: halal uses annual sales, not capital, and the check date is an input, so the same profile gives a different answer after the phase-in. PP 40/2026 moved the micro and small deadline from 2026 to 2028; the knowledge base follows the amendment.

Optional second what-if, the example in API.md: a restaurant (56101), modal 800.000.000 on the left and 3.000.000.000 on the right, the same date on both sides, questions unanswered. Expected changes, each explained "Skala usaha berubah dari mikro ke kecil": Sertifikat Standar pernyataan mandiri Wajib → Tidak Wajib, Sertifikat Standar terverifikasi Tidak Wajib → Wajib (medium-low to medium-high risk), and SKPL Tidak Wajib → Belum Dapat Ditentukan (the annex lists SKPL for 56101 from small scale up, so the alcohol question now matters). When the dates differ, every change is attributed to the date instead.

## 3. Exceptions and conditional permits (TC-06)

Input: KBLI 2020 **56101** Restoran; modal **7.000.000.000**; penjualan **20.000.000.000**; gedung bersama **Ya**; minuman beralkohol **Ya**; wajib halal **Ya**; tanggal **2026-12-14**.

Expected: 5 Wajib (NIB, Sertifikat Standar terverifikasi, SLHS, NKV, SKPL), 0 Belum, 10 Tidak Wajib.

Show three things:

- The four basic requirements are Tidak Wajib: "Dikecualikan karena seluruh kegiatan adalah usaha jasa di gedung bersama yang pengelolanya sudah memiliki persyaratan dasar" (PP 28/2025 Pasal 12 dan 13, decision D2).
- SKPL is Wajib only because of the answer: "KBLI 56101 memerlukan SKPL karena jawaban Anda "Ya" untuk: Apakah usaha menjual minuman beralkohol?" (Lampiran I.L No. 13). Change the answer to Tidak and it drops.
- Halal is Tidak Wajib although the business is medium-sized: a restaurant sells a service, and PP 40/2026 Pasal 160 ayat (1a) starts the service obligation on 18 October 2028 (decision D1). A medium bakery (TC-15) has been Wajib since 18 October 2024.

## 4. Several activities (TC-20)

Input: KBLI 2020 **56303** Rumah Minum/Kafe and **10710** Industri Produk Roti dan Kue; modal **3.000.000.000**; penjualan **10.000.000.000**; gedung bersama **Ya**; minuman beralkohol **Tidak**; produksi rumah tangga **Tidak**; wajib halal **Ya**; tanggal **2026-12-14**.

Expected: 8 Wajib (NIB, SS pernyataan mandiri, 4 basic requirements, SLHS, PB UMKU pangan olahan), 0 Belum, 7 Tidak Wajib.

NIB has two reason chains, one per activity:

```
[10710] Tingkat risiko KBLI 10710 untuk skala kecil adalah rendah        Lampiran I.F No. 57
        Risiko rendah mewajibkan NIB                                     Pasal 130
[56303] Tingkat risiko KBLI 56303 untuk skala kecil adalah menengah rendah  Lampiran I.L No. 22
        Risiko menengah rendah mewajibkan NIB                            Pasal 131 ayat (1)
```

KKPR is Wajib through the bakery only: "Kegiatan KBLI 10710 wajib memenuhi persyaratan dasar". Say: the shared-building exemption is for trade and service businesses; it covers the cafe but not the industry, so a mixed business still needs the basic requirements.

## 5. Three statuses and missing information (TC-21, then TC-22)

Input: KBLI **2025** **56102** (Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap); leave the split-code choice empty; modal **2.000.000.000** (TC-21 itself uses 200.000.000; the result is the same); penjualan **3.000.000.000**; gedung bersama **Tidak**; wajib halal **Ya**.

Expected: all 15 Belum Dapat Ditentukan, each asking "Kode KBLI yang paling sesuai". Say: the BPS table splits 56102 (2025) into 56103, 56104 and 56109 (2020); at small scale 56103 needs SLHS and the other two need HSP, so the system does not guess.

Now choose **56103 Kedai Makanan** (TC-22). Expected: 7 Wajib (NIB, SS pernyataan mandiri, 4 basic requirements, SLHS from Lampiran I.L No. 15), 0 Belum, 8 Tidak Wajib.

Say: Tidak Wajib means a rule was checked and does not apply; Belum Dapat Ditentukan means the answer depends on something the user has not told us. An empty answer is never read as "no". Only the questions that can change a document are asked: a micro restaurant is not asked about alcohol, because the annex lists SKPL for 56101 only from small scale up (decision D12).

## Close: tests and evaluation (45 s)

Show the terminal: `make test` (integrity constraints C1 to C14, rule regressions, the 24 test cases, the API, the 8 CQs) and `make eval`:

- 360 of 360 document decisions right across 24 cases, 0 dangerous errors (Tidak Wajib where a permit may be needed);
- before the D12 fix, 358 of 360: two over-cautious Belum answers, found by TC-07 and TC-16;
- every expected citation present, every cited source registered;
- identical results in 10 runs per case; about 2 ms per evaluation.

## Fallback: the Prolog console

If the browser fails, run the same case in `swipl kb/legalin.pl`:

```prolog
?- load_case(w, [kbli_pengguna(w, kbli2020, '56102'), modal(w, 200000000),
                 omzet(w, 600000000), jawaban(w, produk_wajib_halal, ya),
                 jawaban(w, gedung_bersama_berizin, tidak),
                 tanggal_periksa(date(2026, 11, 22))]).
?- status(w, nib, S, Alasan).
?- penjelasan(w, nib, Langkah).
?- status(w, sertifikat_halal, S, A).
?- clear_case(w).
```

## Questions the lecturer is likely to ask

| Question | Short answer | Where |
| --- | --- | --- |
| Why Prolog and not if-else code? | Facts and rules stay separate; one rule serves 13 KBLI codes; unification finds every reason; negation as failure gives the "unknown" status | ARCHITECTURE.md, Key design decisions |
| How do you know a fact is right? | Every fact has a source ID in `sumber/3` and `docs/sources.csv` with URL and access date; all facts were re-checked against the PDFs on 2026-12-14 | EVALUATION.md, Fact audit |
| What is the difference between Tidak Wajib and Belum Dapat Ditentukan? | Tidak Wajib: rules checked, none applies. Belum: a needed input is missing, or the (KBLI, scale) pair is not in the annex | `kb/rules/status.pl`, D10, D12 |
| What happens when the regulation changes? | Facts carry their source; PP 40/2026 changed the halal dates and only `halal.pl` and two source rows changed | DECISION.md D1 |
| Why is a micro bakery undetermined? | Lampiran I.F lists 10710 only from small scale up; OSS shows micro, but the annex is the legal source | D6 |
| How is the explanation built? | Each `wajib_karena/3` clause returns a reason term with its source; `penjelasan/3` turns it into steps (scale, risk, rule) | `kb/explain.pl` |
| How do you keep two users apart? | Case facts are `thread_local`; each request loads and clears its own profile inside `setup_call_cleanup/3`; tested with 60 parallel requests | ARCHITECTURE.md, Concurrency |
| What does the system not cover? | Location checks (RDTR), sectors other than food and drink, the meaning of "pangan olahan tertentu" and "siap saji" (the owner answers), halal with unknown sales for services | EVALUATION.md, Limitations |
