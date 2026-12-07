# Design System

LEGALIN's users are owners of warung, kafe, catering, and bakery businesses who want a straight answer to "which permits do I need?" Most will use a phone, and few know the regulations. The interface borrows from the thing that holds the answer: a printed regulation. Black ink on paper, a masthead like the head of a gazette, numbered sections with the number in the margin, ruled tables, and status stamps pressed beside each document.

Nothing on the page is there only to decorate. There are no gradients, no illustrations, no icon circles, and no coloured card borders: structure comes from type, rules, and the grid.

## Principles

1. **One thing at a time.** The profile is asked in short steps with a progress bar, not as one long form. Each step has one question as its title.
2. **Start where you are.** The home page is usable at once: the first step (choosing the business activity) sits beside the headline.
3. **The answer comes first.** The result opens with the counts and the documents. Explanations are one tap away, never in the way.
4. **Unknown is an honest answer.** Every yes/no question offers "Belum tahu". "Belum dapat ditentukan" is a normal status with a clear next step: the missing data is asked once, in one panel, right above the documents.
5. **Every claim shows its source.** A status without a citation is a bug. Citations use the serif face so they read as quoted law.
6. **One colour.** Archive green is the only brand colour: links, primary actions, focus, the Wajib stamp. Ochre only highlights (a marked word, the current-step label). The status colours and the error colour carry meaning; nothing else is coloured.
7. **Plain Indonesian.** The interface speaks to the owner, not to a lawyer. Questions use short everyday wording; the full legal wording is one tap away under "Selengkapnya".

## Language

The interface is in Bahasa Indonesia. This document is in English for the team, with interface copy quoted in Indonesian.

## Colour

| Token | Hex | Use |
| --- | --- | --- |
| `--color-ink` | `#1B1E1C` | Body text, headings, rules |
| `--color-ink-muted` | `#575C58` | Secondary text, hints, metadata |
| `--color-canvas` | `#F6F3EA` | Page background (paper) |
| `--color-paper` | `#FFFFFF` | Sheets (the step, the result, the start box) and inputs |
| `--color-surface` | `#EEEADF` | Hover, the closing band |
| `--color-line` | `#D9D4C7` | Light rules between rows |
| `--color-line-strong` | `#8E8A7E` | Leaders, dividers that must be seen (3:1) |
| `--color-primary` | `#1F4D3A` | Archive green: links, primary buttons, focus ring, section numbers; also the Wajib stamp |
| `--color-primary-strong` | `#163A2B` | Primary button hover and pressed |
| `--color-on-primary` | `#FFFFFF` | Text on green |
| `--color-accent` | `#A97A22` | Ochre rule (3:1 on paper) |
| `--color-accent-strong` | `#7A5A17` | Ochre text: "Langkah 2 dari 4", "Lembar hasil" |
| `--color-highlight` | `#F3E2B3` | Marker highlight behind a word (`<mark>`), text selection |

Archive green, after the green of archive folders and notary paper. Every text colour meets WCAG AA (4.5:1) on the backgrounds it is used on; rules that must be seen meet 3:1.

### Status colours

| Status | Text and border | Tint background | Mark |
| --- | --- | --- | --- |
| Wajib | `#1F4D3A` | `#E2ECE5` | Filled seal (a dot inside a ring) |
| Tidak wajib | `#4A504C` | `#E9E8E2` | Empty ring |
| Belum dapat ditentukan | `#7A4F00` | `#F6EBD3` | Broken (dashed) ring |
| Error (input and API errors only) | `#A3261E` | `#F8E6E4` | `CircleAlert` |

Every text colour above meets WCAG AA contrast (at least 4.5:1) on both white and its own tint. Status is never shown by colour alone: the stamp always carries the word, and the three marks differ in shape.

"Tidak wajib" is stone grey rather than a second green or a "success" colour: a document that is not required is simply not relevant, and the eye should pass over it.

## Typography

| Role | Typeface | Why |
| --- | --- | --- |
| Interface and body text | Plus Jakarta Sans (variable) | Designed for Jakarta's city identity; clear at small sizes and handles long Indonesian words well |
| Headings, the wordmark, numerals, regulation citations, and quoted rule text | Source Serif 4 (variable) | Gives titles and citations the register of a printed regulation and separates "what the rule says" from interface text |

Both are self-hosted through Fontsource, so the app works offline during the demo.

Fallback stacks:

```css
--font-sans: "Plus Jakarta Sans Variable", "Segoe UI", Roboto, Arial, sans-serif;
--font-serif: "Source Serif 4 Variable", Georgia, "Times New Roman", serif;
```

### Type scale

Base size 16 px, ratio about 1.25.

| Token | Size / line height | Weight | Use |
| --- | --- | --- | --- |
| `--text-xs` | 13 / 18 px | 500 | Stamp label, labels, metadata |
| `--text-sm` | 14 / 20 px | 400 | Hints, citations, captions |
| `--text-base` | 16 / 25 px | 400 | Body, inputs, buttons |
| `--text-lg` | 18 / 27 px | 600 | Leads, table entries |
| `--text-xl` | 22 / 30 px | 600 | Section numbers, scale values, group headings |
| `--text-2xl` | 28 / 36 px | 600 | The wordmark, step titles |
| `--text-3xl` | 36 / 42 px | 600 | Section titles, the result title |
| `--text-display` | 38 to 64 px (fluid) / 1.06 | 600 | The home page headline only |

Rules:

- Sentence case for headings, buttons, labels, and stamps. No all-caps labels.
- Headings are in ink, not in colour.
- Body text stays under 70 characters per line. Serif citations get a line height of 1.6.
- Numbers in the ledger, the counts, and money fields use tabular figures so they line up.

## Spacing, radius, and borders

Spacing uses a 4 px base.

| Token | Value |
| --- | --- |
| `--space-1` | 4 px |
| `--space-2` | 8 px |
| `--space-3` | 12 px |
| `--space-4` | 16 px |
| `--space-5` | 24 px |
| `--space-6` | 32 px |
| `--space-7` | 48 px |
| `--space-8` | 64 px |
| `--space-9` | 96 px |

Corners are almost square, as on paper:

| Token | Value | Use |
| --- | --- | --- |
| `--radius-stamp` | 2 px | Status stamps |
| `--radius-control` | 4 px | Inputs, buttons, segmented controls |
| `--radius-panel` | 6 px | Sheets |

Structure comes from rules, not shadows or fills:

- **Double rule** (3 px double, ink): under the masthead, above the footer, under the result title, above the answers summary.
- **Ink rule** (1 px, ink): above each numbered section, the head of a table, the frame of a sheet.
- **Light rule** (1 px, `--color-line`): between rows.

Only floating things cast a shadow (`--shadow-raised`): the mobile action bar and dialogs.

## Layout

LEGALIN has three pages, reached from the masthead and by URL hash so the browser's back button works: **Beranda** (`#/`), **Pemeriksaan** (`#/periksa`), and **Bandingkan** (`#/bandingkan`). The profile and the result survive moving between pages.

Every page uses one grid: the content is at most 1120 px wide, with a **margin column** of 9rem on the left (from 960 px up) for section numbers and breadcrumbs, like the article numbers in the margin of a law, and the **text column** beside it.

**Beranda**

```
§ LEGALIN                               Beranda  Pemeriksaan  Bandingkan
════════════════════════════════════════════════════════════════════════
Sistem pakar perizinan …              ┌ Langkah 1 dari 4 ────────────┐
Izin apa yang wajib                   │ Mulai dari kegiatan usaha    │
dimiliki usaha makanan                │ [ cari: warung, 56102 … ]    │
dan minuman Anda?                     │ + 56303 Rumah Minum/Kafe     │
Lead …                                │ [ Lanjut ke skala usaha → ]  │
Disusun dari 151 fakta · 5 sumber     └──────────────────────────────┘
────────────────────────────────────────────────────────────────────────
§ 1          Tiga langkah, satu jawaban
Cara kerja   1 Isi profil │ 2 Periksa │ 3 Telusuri
────────────────────────────────────────────────────────────────────────
§ 2          Tiga status, tanpa tebakan
Jawaban      [● WAJIB]     Ada aturan yang mewajibkan …
────────────────────────────────────────────────────────────────────────
§ 3 Cakupan  table: Kelompok │ Dokumen │ Ditentukan oleh
§ 4 Rujukan  PP 28/2025 ··········· Tingkat risiko, dokumen …
────────────────────────────────────────────────────────────────────────
Siap memeriksa usaha Anda?                         [ Mulai pemeriksaan ]
════════════════════════════════════════════════════════════════════════
LEGALIN      Disclaimer …
```

**Pemeriksaan** and **Bandingkan** open with the page header (breadcrumb in the margin column, title in the text column), then the work in the text column; the margin column stays empty, as on a printed page.

```
Pemeriksaan, while answering (960 px and wider)
Beranda      Pemeriksaan kewajiban perizinan
Pemeriksaan  Lead …
             ▬▬▬▬▬▬▬▬ ▬▬▬▬▬▬▬▬ ──────── ────────
             Langkah 1 ✓  Langkah 2  Langkah 3  Langkah 4
             ┌ step sheet ─────────────────┐  ══ Ringkasan jawaban
             │ Langkah 2 dari 4            │  ── Kegiatan       Ubah
             │ Seberapa besar usaha Anda?  │  ── Skala usaha    Ubah
             │ [Rp 200.000.000        ]    │  ── Pertanyaan     Ubah
             │ [← Kembali]     [Lanjut →]  │
             └─────────────────────────────┘
```

On the result step the summary goes away and the result takes the whole text column.

**Mobile (below 640 px):** one column. Section numbers sit on one line with their label; tables stack row by row; the answers summary is hidden below 960 px (the stepper is enough); "Kembali" and "Lanjut" stay in a sticky bar at the bottom of the step sheet. The result's own layout follows its width (container queries), so the two results side by side on Bandingkan stack their rows instead of squeezing them.

The ledger groups documents by category, in this order: Perizinan berusaha, Persyaratan dasar, Perizinan pendukung (PB UMKU), Sertifikat halal. Within each group, Wajib rows come first, then Belum dapat ditentukan, then Tidak wajib. Rows are numbered 01, 02, … down the whole list.

## Components

### Status stamp

The signature element. It looks like an ink impression from a rubber stamp, not a software badge.

| Property | Value |
| --- | --- |
| Frame | 2 px solid border in the ink colour (`::before`), with a 1 px hairline 4 px inside it (`::after`, 50% opacity), radius 2 px |
| Text | Source Serif 4, `--text-sm`, weight 700, `font-variant-caps: all-small-caps`, letter-spacing 0.09em. The text stays sentence case in the markup; the small capitals are only how it is drawn |
| Mark | An 11 px drawn mark before the word (see "Status colours"): filled seal, empty ring, or broken ring. No icon library |
| Ink | The frame, hairline, and tint wash are masked by a faint fractal-noise grain (alpha about 0.55 to 1) so they read as pressed ink. The word and the mark are not masked |
| Accessibility | Rendered as text; the mark is `aria-hidden`. The grain touches only the frame and wash, so the text keeps its full AA contrast on the tint |

Stamps are not rotated: in a ledger, tilted stamps would look careless.

### Masthead

Paper, not a colour band. Left: the wordmark "§ LEGALIN" in the serif (the § in green) with a one-line tagline; it links home. Right: the three pages as text links in ink; the current one is green with `aria-current="page"` and a 3 px green bar that sits on the double rule beneath. A "Langsung ke isi halaman" skip link appears on keyboard focus. The footer mirrors it: a double rule, the wordmark in the margin column, the disclaimer in the text column.

### Home opening

Two columns from 960 px. Left: a short green line naming the system, the headline in `--text-display` serif with the word "wajib" marked in ochre highlight, the lead, and an italic serif line with the real basis ("Disusun dari 151 fakta peraturan · 5 sumber hukum · tanpa menebak"; the fact count comes from `GET /api/health`). Right: the start box.

### Start box

A white sheet with a 1 px ink frame: "Langkah 1 dari 4" in ochre, "Mulai dari kegiatan usaha Anda", the KBLI picker, and one primary button. With an activity chosen it reads "Lanjut ke skala usaha" and opens the check at step 2; without one, "Mulai pemeriksaan" opens it at step 1. The choice goes into the same profile the check uses.

### Section

A numbered part of a page, set like an article: a 1 px ink rule across the top, "§ 1" in green serif with a short label ("Cara kerja") in the margin column, the title (`--text-3xl`, serif, ink) and content in the text column. Sections never use cards inside them; lists, ruled tables, and definition rows do the work.

### Page header

The title block of Pemeriksaan and Bandingkan, on paper: the breadcrumb ("Beranda", "Pemeriksaan") stacked in the margin column, the page title in large serif and one line of lead in the text column.

### Stepper

A segmented bar, one segment per step: a 4 px rule on top (green when done, ink when current, light when later), then "Langkah 1 ✓" and the step name. Finished steps can be pressed to go back. The current item has `aria-current="step"`.

### Step sheet (wizard)

One step at a time on a white sheet with a 1 px ink frame: "Langkah 2 dari 4" in ochre, the step's question as a serif title, one line of help, the fields, then "Kembali" (secondary, left arrow icon) and "Lanjut" (primary, right arrow icon) on the last line. The last input step's button is "Periksa kewajiban" with a search icon. Moving to a step moves focus to its title. Step 1 requires at least one activity; everything else may be left unknown.

### Answers summary

Beside the step sheet, set like margin notes: a double rule, "Ringkasan jawaban", then one part per step (Kegiatan, Skala usaha, Pertanyaan, Tanggal pemeriksaan) separated by light rules, each with an underlined "Ubah" link back to its step. Unfilled values read "Belum diisi" or "Belum tahu"; a thin green bar shows how many questions are answered. No box, no icons.

### Result sheet

The top of the result: a white sheet with a 1 px ink frame. "Lembar hasil" in ochre, the title, and "Diperiksa per 7 Desember 2026" in serif italic, closed by a double rule, with "Ubah jawaban" and "Bandingkan" to the right. Then the three counts as large serif numerals in the status colours, separated by vertical rules, and the facts (scale from capital, scale for halal, each activity) as a ruled list with the label on the left and the value and its citation on the right. The counts repeat the sentence screen readers get ("15 dokumen diperiksa: …"), so they are `aria-hidden`.

### Missing-information panel

Between the result sheet and the documents, only when something is missing. Amber tint with a 4 px amber left rule, the title "Lengkapi agar semua status dapat ditentukan", and each missing item once, on a white card with a badge "Menentukan N dokumen" and the right control: a money input for capital or sales, a tri-state question, the split-code choice, or "Ubah kegiatan". One button, "Perbarui hasil", re-runs the check without leaving the result.

### Status filter

Underlined tabs above the document list, not pills: "Semua", "Wajib", "Belum dapat ditentukan", "Tidak wajib", each with its count in serif. The pressed one is in ink with a 3 px green underline (`aria-pressed="true"`).

### Ledger row

One row per document: an ochre two-digit number, the name, a one-line note ("2 dasar aturan", "Menunggu 1 data", or the first note), and the stamp on the right. The row is a disclosure button that unfolds the missing data (if any) and the reason chain. When the result is narrow (phone, or half of the compare page) the stamp moves under the name.

### Reason chain

Shown on the paper colour with a 2 px ochre left rule, like a note in the margin. An ordered list, because the steps really are a sequence: scale, then risk, then the rule. Each step has a sentence in the sans face and its citation beneath it in Source Serif 4 at `--text-sm`, for example *PP 28/2025, Lampiran I.L No. 14*. A citation opens its register details (URL and access date) from `GET /api/sumber/{id}`.

For a document required by several activities, each activity gets its own short chain under a subheading with the KBLI code.

### Tri-state question

A short everyday question as the legend, one hint line, then a segmented control with three options: "Ya", "Tidak", "Belum tahu". "Belum tahu" is selected by default and sends `null`. Each option is at least 44 px tall; the selected one is filled green. "Selengkapnya" folds out the full question and explanation from the knowledge base in the serif, with an ochre left rule.

### Money input

Label above, a fixed "Rp" prefix inside the field, digits grouped with dots as the user types (`200.000.000`), and the integer value stored without separators. Empty means unknown, not zero; the hint says "Kosongkan jika belum tahu."

### KBLI picker

A search box with a list of matching codes below it: type a code or words from the title, then press a code to add it. A switch above it selects KBLI 2025 (default) or KBLI 2020. A business can add up to five activities; each appears as a removable row. When a KBLI 2025 code maps to several Lampiran I codes, a follow-up question appears right under it as radio options ("Usaha Anda lebih mirip yang mana?").

### Buttons

| Variant | Look | Use |
| --- | --- | --- |
| Primary | `--color-primary` fill, white text | One per view: "Lanjut", "Periksa kewajiban", "Perbarui hasil", "Bandingkan", "Mulai pemeriksaan" |
| Secondary | White fill, 1 px ink border, ink text | "Kembali", "Ubah jawaban", "Ubah kegiatan" |
| Text | No border, green text, underlined | Inline links |

An action that opens another page is a link styled as a button (`ButtonLink`), so it can be opened in a new tab and the back button returns.

Button labels say exactly what happens. Direction is shown with an icon (lucide `ArrowLeft`, `ArrowRight`), never with arrow characters in the text.

### Compare view

The Bandingkan page: the page header, then two complete profiles side by side on desktop, stacked on mobile; then a sheet listing the changed documents (name, old stamp, new stamp, and the cause in one sentence, for example "Skala usaha berubah dari mikro ke kecil"); then both result sheets and lists side by side, each laying itself out for its own width.

### Notices

- **Disclaimer**, at the foot of every result and in the footer: "LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi DPMPTSP setempat."
- **Error banner**, at the top of the step sheet when the API returns an error, in the error colours with the API's `pesan`. The check returns to the step that holds the offending field.

## Motion

Motion only answers a user's action. The reason chain expands over 150 ms; moving between steps and finishing the check scroll the page smoothly to the top of the check. No entrance animations on rows or sections. With `prefers-reduced-motion: reduce`, all transitions are off and scrolling jumps.

## Accessibility

- WCAG 2.1 AA as the floor.
- Visible focus on every interactive element: 2 px `--color-primary` outline, offset 2 px.
- The whole flow works by keyboard: Tab through a step, Enter for "Lanjut" or "Periksa kewajiban", Enter or Space to expand a row or press a filter. Moving to a step moves focus to its title.
- The results region has `aria-live="polite"` and a heading that announces the count: "15 dokumen diperiksa: 3 wajib, 4 belum dapat ditentukan."
- Touch targets are at least 44 by 44 px.
- `<html lang="id">`.
- Form errors are linked to their fields with `aria-describedby`.

## Copy guidelines

| Do | Don't |
| --- | --- |
| "Periksa kewajiban", "Lanjut", "Perbarui hasil" | "Submit", "Proses", "Next" |
| "Belum dapat ditentukan. Lengkapi: modal usaha." | "Data tidak valid" |
| "Modal usaha tidak boleh bernilai negatif." | "Maaf, terjadi kesalahan!" |
| "Isi profil usaha untuk melihat dokumen yang perlu Anda miliki." | An empty white panel |
| "Persetujuan Bangunan Gedung (PBG)" on first mention | "PBG" alone on first mention |

- Address the user as "Anda".
- Format money with `Intl.NumberFormat("id-ID")`: "Rp200.000.000".
- Format dates as "30 November 2026".
- Errors say what went wrong and how to fix it. They never apologise.

## Tokens file

`web/src/styles/tokens.css` holds the full set; the colour tokens are listed above. The rest:

```css
:root {
  --font-sans: "Plus Jakarta Sans Variable", "Segoe UI", Roboto, Arial, sans-serif;
  --font-serif: "Source Serif 4 Variable", Georgia, "Times New Roman", serif;

  --text-xs: 0.8125rem;
  --leading-xs: 1.125rem;
  --text-sm: 0.875rem;
  --leading-sm: 1.25rem;
  --text-base: 1rem;
  --leading-base: 1.5625rem;
  --text-lg: 1.125rem;
  --leading-lg: 1.6875rem;
  --text-xl: 1.375rem;
  --leading-xl: 1.875rem;
  --text-2xl: 1.75rem;
  --leading-2xl: 2.25rem;
  --text-3xl: 2.25rem;
  --leading-3xl: 2.625rem;
  --text-display: clamp(2.375rem, 1.5rem + 3.2vw, 4rem);
  --leading-display: 1.06;

  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-3: 0.75rem;
  --space-4: 1rem;
  --space-5: 1.5rem;
  --space-6: 2rem;
  --space-7: 3rem;
  --space-8: 4rem;
  --space-9: 6rem;

  --radius-stamp: 2px;
  --radius-control: 4px;
  --radius-panel: 6px;

  /* Only floating things cast a shadow: the mobile action bar and dialogs. */
  --shadow-raised: 0 4px 16px rgb(27 30 28 / 0.14);
  --focus-ring: 2px solid var(--color-primary);

  /* The page grid: a margin column for section numbers, then the text column. */
  --content-max: 1120px;
  --margin-col: 9rem;
  --reading-max: 760px;

  /* Documentation only: @media rules use the literal values 640px and 960px. */
  --bp-sm: 640px;
  --bp-lg: 960px;
}
```

CSS custom properties cannot be used inside media queries, so breakpoints in `@media` rules use the literal values 640 px and 960 px; the tokens above document them.

## Out of scope for now

- Dark mode. The tokens are structured so a dark theme can be added later by redefining them.
- An English interface.
- Printing has a simple stylesheet (form hidden, all reason chains expanded) as a roadmap "Should" item, not a separate design.
