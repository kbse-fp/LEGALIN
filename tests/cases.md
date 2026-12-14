# Test cases

The 24 test cases (TC-01 to TC-24) for LEGALIN. Each case is one business profile with the expected status of all 15 documents. The data lives in [`cases.pl`](cases.pl), which is the authoritative copy; this file describes it for the team and the report. If the two ever differ, `cases.pl` wins and this file is fixed.

| Run | Command |
| --- | --- |
| The 24 cases as plunit tests | `make test-cases` |
| The evaluation report (accuracy, confusion matrix, error types, explanations, consistency, time) | `make eval` |

## How the expected outputs were made

Every expected status was worked out by hand, not by running the rules, from:

- the domain facts in `kb/domain/`, each traced to its annex row or article in `docs/sources.csv` (re-checked against the regulation PDFs on 2026-12-14, see the fact audit in `docs/EVALUATION.md`);
- the team decisions D1 to D12 in `docs/DECISION.md`.

Where the team's design is more cautious than the regulation, the expected output follows the design. Those cases are marked below under "Design over law".

## What each run checks

| Check | Meaning |
| --- | --- |
| status | Each of the 15 documents gets its expected status from `status/4` |
| api | The API path (`server/json_io.pl` and `server/hasil.pl`, with the profile sent as JSON) gives the same statuses as `status/4` |
| sitasi | Each expected citation (document and source ID) appears in that document's explanation |
| penjelasan | Every Wajib document has a reason chain in which every step cites a source in `sumber/3`; every Belum Dapat Ditentukan document says what is missing |
| konsisten | Ten runs give an identical full result |
| bersih | No case fact is left in working memory afterwards |

## Cases

Profile abbreviations: `gedung` = `gedung_bersama_berizin`, `alkohol` = `menjual_minuman_beralkohol`, `irt` = `diproduksi_industri_rumah_tangga`, `halal` = `produk_wajib_halal`. A question that is not listed was left unanswered. Every document not listed as Wajib or Belum is expected Tidak Wajib. "Basic requirements (4)" means KKPR, Persetujuan Lingkungan, PBG, and SLF.

| Case | Profile | Input | Wajib | Belum dapat ditentukan | Tests |
| --- | --- | --- | --- | --- | --- |
| TC-01 | Warung mikro, diperiksa 22 November 2026: halal belum berlaku | KBLI 2020 56102, modal Rp200.000.000, omzet Rp600.000.000, gedung=tidak, halal=ya, 2026-11-22 | NIB, SS mandiri, basic requirements (4), HSP | | CQ1, CQ3, CQ6, D1 |
| TC-02 | Warung mikro yang sama, diperiksa 18 Oktober 2028: halal wajib | as TC-01, 2028-10-18 | NIB, SS mandiri, basic requirements (4), HSP, halal | | CQ6, D1 (first day of the obligation) |
| TC-03 | Kedai minuman kecil di gedung bersama berizin: persyaratan dasar dikecualikan | KBLI 2020 56304, modal Rp2.000.000.000, omzet Rp3.000.000.000, gedung=ya, halal=ya, 2026-12-14 | NIB, SS mandiri, HSP | | CQ5, D2 |
| TC-04 | Makanan keliling mikro, gedung bersama belum dijawab, 17 Oktober 2028 | KBLI 2020 56104, modal Rp150.000.000, omzet Rp400.000.000, halal=ya, 2028-10-17 | NIB, SS mandiri, HSP | basic requirements (4) | CQ8, D2, D1 (last day of the phase-in) |
| TC-05 | Restoran kecil: risiko menengah tinggi, SLHS dan NKV | KBLI 2020 56101, modal Rp2.000.000.000, omzet Rp5.000.000.000, gedung=tidak, alkohol=tidak, halal=ya, 2026-12-14 | NIB, SS terverifikasi, basic requirements (4), SLHS, NKV | | CQ2, CQ3, D8 |
| TC-06 | Restoran menengah di mal, menjual minuman beralkohol | KBLI 2020 56101, modal Rp7.000.000.000, omzet Rp20.000.000.000, gedung=ya, alkohol=ya, halal=ya, 2026-12-14 | NIB, SS terverifikasi, SLHS, NKV, SKPL | | CQ5, D1 (service at medium scale: 2028, not 2024), D2, D7 |
| TC-07 | Restoran mikro, minuman beralkohol belum dijawab | KBLI 2020 56101, modal Rp500.000.000, omzet Rp1.000.000.000, gedung=tidak, halal=ya, 2026-12-14 | NIB, SS mandiri, basic requirements (4), SLHS, NKV | | D7, D12 (SKPL not listed for micro, so the question is not asked) |
| TC-08 | Kedai makanan, modal tepat Rp1.000.000.000 | KBLI 2020 56103, modal Rp1.000.000.000, omzet Rp1.200.000.000, gedung=tidak, halal=ya, 2026-12-14 | NIB, SS mandiri, basic requirements (4), HSP | | CQ1 (upper bound of micro is inclusive) |
| TC-09 | Kafe besar menjual minuman beralkohol | KBLI 2020 56303, modal Rp12.000.000.000, omzet Rp60.000.000.000, gedung=tidak, alkohol=ya, halal=ya, 2026-12-14 | NIB, SS mandiri, basic requirements (4), SLHS, SKPL | | CQ5, D7 (SKPL on 56303 at every scale) |
| TC-10 | Rumah makan lainnya kecil, produk tidak wajib halal, diperiksa 2029 | KBLI 2020 56109, modal Rp2.000.000.000, omzet Rp3.000.000.000, gedung=tidak, halal=tidak, 2029-01-01 | NIB, SS mandiri, basic requirements (4), HSP | | CQ6 (no trigger after the phase-in) |
| TC-11 | Kedai makanan, modal Rp1.000.000.001 | KBLI 2020 56103, modal Rp1.000.000.001, omzet Rp3.000.000.000, gedung=tidak, halal=ya, 2026-12-14 | NIB, SS mandiri, basic requirements (4), SLHS | | CQ1 (one rupiah over micro), D4 consequence |
| TC-12 | Minuman keliling menengah: tidak tercantum di Lampiran I | KBLI 2020 56306, modal Rp6.000.000.000, omzet Rp20.000.000.000, gedung=tidak, halal=ya, 2026-12-14 | basic requirements (4) | NIB, SS mandiri, SS terverifikasi, izin, SLHS, HSP, SPP-IRT, SKPL, NKV, PB UMKU pangan olahan | CQ2, CQ8 (unlisted combination) |
| TC-13 | Industri roti mikro: tidak tercantum di Lampiran I.F | KBLI 2020 10710, modal Rp300.000.000, omzet Rp800.000.000, irt=ya, halal=ya, 2026-12-14 | basic requirements (4) | NIB, SS mandiri, SS terverifikasi, izin, SLHS, HSP, SPP-IRT, SKPL, NKV, PB UMKU pangan olahan | D6 (annex over OSS), D2 (industry is never exempt) |
| TC-14 | Industri roti kecil, produksi rumah tangga | KBLI 2020 10710, modal Rp2.000.000.000, omzet Rp3.000.000.000, irt=ya, halal=ya, 2026-12-14 | NIB, basic requirements (4), SPP-IRT, PB UMKU pangan olahan | | CQ3 (low risk: NIB only), CQ5, D11 |
| TC-15 | Industri roti menengah: halal wajib sejak 18 Oktober 2024 | KBLI 2020 10710, modal Rp7.000.000.000, omzet Rp20.000.000.000, irt=tidak, halal=ya, 2026-12-14 | NIB, basic requirements (4), PB UMKU pangan olahan, halal | | CQ6, D1 (industry keeps the 2024 schedule) |
| TC-16 | Industri roti besar, produksi rumah tangga belum dijawab | KBLI 2020 10710, modal Rp15.000.000.000, omzet Rp60.000.000.000, halal=ya, 2026-12-14 | NIB, izin, basic requirements (4), PB UMKU pangan olahan, halal | | CQ3 (high risk: Izin), D12 (SPP-IRT not listed for large) |
| TC-17 | Industri makanan olahan kecil, diperiksa 18 Oktober 2028 | KBLI 2020 10750, modal Rp3.000.000.000, omzet Rp4.000.000.000, halal=ya, 2028-10-18 | NIB, SS mandiri, basic requirements (4), PB UMKU pangan olahan, halal | | CQ6 (UMK industry from 2028) |
| TC-18 | Industri kue basah besar, pertanyaan halal belum dijawab | KBLI 2020 10792, modal Rp20.000.000.000, omzet Rp55.000.000.000, 2026-12-14 | NIB, SS mandiri, basic requirements (4), PB UMKU pangan olahan | halal | CQ8 |
| TC-19 | Warung dan kafe mikro, menjual minuman beralkohol | KBLI 2020 56102 and 56303, modal Rp800.000.000, omzet Rp1.500.000.000, gedung=tidak, alkohol=ya, halal=ya, 2026-12-14 | NIB, SS mandiri, basic requirements (4), HSP, SKPL | | CQ4 (one document, reasons from both activities) |
| TC-20 | Kafe dan industri roti kecil di gedung bersama | KBLI 2020 56303 and 10710, modal Rp3.000.000.000, omzet Rp10.000.000.000, gedung=ya, alkohol=tidak, irt=tidak, halal=ya, 2026-12-14 | NIB, SS mandiri, basic requirements (4), SLHS, PB UMKU pangan olahan | | CQ4, D2 (the industry activity keeps the basic requirements) |
| TC-21 | KBLI 2025 56102 (kode terbagi) tanpa pilihan | KBLI 2025 56102, modal Rp200.000.000, omzet Rp600.000.000, gedung=tidak, halal=ya, 2026-12-14 | | all 15 documents | CQ7, D4 |
| TC-22 | KBLI 2025 56102 dengan pilihan 56103, skala kecil | KBLI 2025 56102, pilih 56102 → 56103, modal Rp2.000.000.000, omzet Rp3.000.000.000, gedung=tidak, halal=ya, 2026-12-14 | NIB, SS mandiri, basic requirements (4), SLHS | | CQ7, D4 |
| TC-23 | KBLI 2025 56290 (satu ke satu), jasa boga menengah | KBLI 2025 56290, modal Rp7.000.000.000, omzet Rp20.000.000.000, gedung=tidak, halal=ya, 2026-12-14 | NIB, SS terverifikasi, basic requirements (4), SLHS | | CQ7, D4, D1 |
| TC-24 | Jasa boga event, modal belum diisi | KBLI 2020 56210, omzet Rp600.000.000, gedung=tidak, halal=ya, 2026-12-14 | basic requirements (4) | NIB, SS mandiri, SS terverifikasi, izin, SLHS, HSP, SPP-IRT, SKPL, NKV, PB UMKU pangan olahan | CQ8 |

Coverage: all 13 Lampiran I codes, both KBLI versions (split and one-to-one codes), all four risk levels, all four capital scales and both sides of the micro/small capital bound, the halal phase-in on its last day and its first day, every yes/no question as yes, no, and unanswered, and single and mixed activities.

## Design over law

These cases follow the team's design where the regulation would allow a sharper answer. None of them can hide a Wajib; each one asks for more information than strictly needed.

| Case | Expected (design) | What the regulation alone would allow | Why the design asks |
| --- | --- | --- | --- |
| TC-21 | All 15 documents Belum | All three codes 56102 (2025) can map to are listed at micro scale with medium-low risk, so NIB and SS mandiri would be Wajib whatever the choice | The activity is unknown until the user picks a code (D4, CQ7); the rules do not reason over every possible choice |
| TC-12 (SPP-IRT, SKPL), TC-13 (SKPL) | Belum | The code's annex rows list that conditional permit at no scale, so it is arguably Tidak Wajib. (SPP-IRT in TC-13 is a real unknown: 10710 lists it for small and medium, and micro is not in the annex.) | An unlisted (code, scale) pair makes every scale-dependent document Belum (D6, D10) |
| TC-24 | SPP-IRT and SKPL Belum | 56210 has no conditional permit at any scale | With the capital unknown, every scale-dependent document needs the scale (D10) |

One more known limitation has no case of its own: a profile with only KBLI 56 activities and unknown annual sales gets the halal certificate as Belum, although every service scale ends its phase-in on the same day (D1). D10 lists the sales scale as needed for the halal certificate.
