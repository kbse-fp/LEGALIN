# Design System

LEGALIN's users are owners of warung, kafe, catering, and bakery businesses who want a straight answer to "which permits do I need?" Most will use a phone, and few know the regulations. The interface borrows from the thing they already know from permit offices: a stamped document. Each permit gets a status stamp, and the reasons behind it read like the margin notes of a careful clerk, citing the exact article.

The look is that of a law faculty or a court: deep maroon and gold, large serif titles, a classical columned facade and the scales of justice drawn in gold lines, and results presented like a certificate on cream paper. The stamp stays the one element that carries the answer; everything around it frames it.

## Principles

1. **One thing at a time.** The profile is asked in short steps with a progress bar, not as one long form. Each step has one question as its title.
2. **The answer comes first.** The results open with the counts and the documents. Explanations are one tap away, never in the way.
3. **Unknown is an honest answer.** Every yes/no question offers "Belum tahu". "Belum dapat ditentukan" is a normal status with a clear next step: the missing data is asked once, in one panel, right above the documents.
4. **Every claim shows its source.** A status without a citation is a bug. Citations use the serif face so they read as quoted law.
5. **Colour carries meaning; gold only decorates.** The three status colours and the error colour are the only colours that carry information. Maroon is the brand and the primary action. Gold appears only as ornament (illustration, rules, dividers, icons on maroon) and never as the only sign of anything.
6. **Plain Indonesian.** The interface speaks to the owner, not to a lawyer. Questions use short everyday wording; the full legal wording is one tap away under "Selengkapnya".

## Language

The interface is in Bahasa Indonesia. This document is in English for the team, with interface copy quoted in Indonesian.

## Colour

| Token | Hex | Use |
| --- | --- | --- |
| `--color-ink` | `#231A1C` | Body text |
| `--color-ink-muted` | `#625759` | Secondary text, hints, metadata |
| `--color-canvas` | `#F8F4EC` | Page background (cream paper) |
| `--color-paper` | `#FFFFFF` | Sheets, cards, inputs, alternate page bands |
| `--color-surface` | `#F1EADC` | Quiet panels, count badges |
| `--color-line` | `#E4D9C6` | Borders and dividers |
| `--color-line-strong` | `#CDBD9F` | Stronger dividers, unfinished steps |
| `--color-primary` | `#6E1A26` | Maroon: headings, primary buttons, links, focus ring; also the Wajib stamp |
| `--color-primary-strong` | `#4E111B` | Primary button hover and pressed |
| `--color-primary-deep` | `#3A0C14` | Header, top of the hero gradient, footer |
| `--color-on-primary` | `#FFFFFF` | Text on maroon |
| `--color-on-primary-muted` | `#EADFD0` | Secondary text on maroon |
| `--color-accent` | `#A8823A` | Gold ornaments on cream: sheet rules, dividers, finished steps |
| `--color-accent-strong` | `#7D5F22` | Gold text on cream (eyebrows, numbering) |
| `--color-accent-on-primary` | `#E2C37A` | Gold on maroon: illustration, logo mark, hero figures, the gold button |

Maroon is the brand colour, after the colours of law faculties and court seals. Every text colour meets WCAG AA (4.5:1) on the backgrounds it is used on; gold ornaments meet 3:1 against the cream page.

### Status colours

| Status | Text and border | Tint background | Mark |
| --- | --- | --- | --- |
| Wajib | `#6E1A26` | `#F5E6E8` | Filled seal (a dot inside a ring) |
| Tidak wajib | `#256641` | `#E3F1E8` | Empty ring |
| Belum dapat ditentukan | `#874F00` | `#FAEBD3` | Broken (dashed) ring |
| Error (input and API errors only) | `#B42318` | `#FEECEB` | `CircleAlert` |

Every text colour above meets WCAG AA contrast (at least 4.5:1) on both white and its own tint. Status is never shown by colour alone: the stamp always carries the word, and the three marks differ in shape.

A required document is not a problem; it is an instruction, so it uses the brand maroon. Errors use a brighter red and always come with the `CircleAlert` icon and a sentence, so they are never confused with Wajib.

## Typography

| Role | Typeface | Why |
| --- | --- | --- |
| Interface and body text | Plus Jakarta Sans (variable) | Designed for Jakarta's city identity; clear at small sizes and handles long Indonesian words well |
| Headings, the brand name, figures, regulation citations, and quoted rule text | Source Serif 4 (variable) | Gives titles and citations the register of a legal document and separates "what the rule says" from interface text |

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
| `--text-xs` | 13 / 18 px | 500 | Stamp label, eyebrows, metadata |
| `--text-sm` | 14 / 20 px | 400 | Hints, citations, captions |
| `--text-base` | 16 / 25 px | 400 | Body, inputs, buttons |
| `--text-lg` | 18 / 27 px | 600 | Card titles, group headings |
| `--text-xl` | 22 / 30 px | 700 | Scale values |
| `--text-2xl` | 28 / 36 px | 600 | Step titles, result title, hero figures |
| `--text-3xl` | 36 / 44 px | 600 | Section titles, summary numbers |
| `--text-display` | 40 to 76 px (fluid) / 1.05 | 600 | Hero title only |

Rules:

- Sentence case for headings, buttons, labels, and stamps.
- Eyebrow lines above section titles ("CARA KERJA", "PEMERIKSAAN") are the one exception: short, capitals, letter-spaced 0.12 to 0.14em, in gold. They decorate; the title below says the same thing in sentence case.
- Body text stays under 70 characters per line. Serif citations get a line height of 1.6.
- Numbers in the ledger and in money fields use `font-variant-numeric: tabular-nums` so amounts line up.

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

Radius follows hierarchy instead of one value everywhere:

| Token | Value | Use |
| --- | --- | --- |
| `--radius-stamp` | 3 px | Status stamps; close to square, like a rubber stamp |
| `--radius-control` | 6 px | Inputs, buttons, segmented controls |
| `--radius-panel` | 10 px | Sheets and cards |

Structure comes from 1 px `--color-line` borders and spacing. Sheets (the step sheet, the result certificate, the document list) sit on the page with a soft `--shadow-sheet`; the step sheet has a 3 px gold top rule. Dialogs and the mobile sticky action bar use the stronger `--shadow-raised`. Rows inside a sheet never have shadows.

## Layout

LEGALIN has three pages, reached from the header and by URL hash so the browser's back button works: **Beranda** (`#/`), **Pemeriksaan** (`#/periksa`), and **Bandingkan** (`#/bandingkan`). The profile and the result survive moving between pages.

**Beranda** is a column of full-width bands, alternating white and cream, each with a centred eyebrow, serif title, and gold ornament:

1. Header: deep maroon bar with the logo (a link home) and the three pages.
2. Hero: maroon gradient with the gold line illustration, centred title, lead, "Mulai pemeriksaan" and "Bandingkan dua profil", and a strip of figures.
3. Cara kerja (white): three cards with Roman numerals.
4. Tiga status (cream): one card per status with its stamp and meaning.
5. Cakupan (white): the four document groups, with their documents as small labels.
6. Dasar hukum (cream): the regulations as cards.
7. Ajakan (maroon): "Siap memeriksa usaha Anda?" and the button into the check.
8. Footer: deep maroon, with the disclaimer.

**Pemeriksaan** and **Bandingkan** open with a short page header (breadcrumb, title, one-line lead) instead of the hero, then their work area, at most 1120 px wide.

```
Pemeriksaan, while answering (960 px and wider)
┌──────────────────────────────────────────────────────────┐
│ ⚖ LEGALIN               Beranda  Pemeriksaan  Bandingkan │
├──────────────────────────────────────────────────────────┤
│ Beranda › Pemeriksaan                          ⚖         │ page header
│ Pemeriksaan kewajiban perizinan                          │
├──────────────────────────────────────────────────────────┤
│        ✓ Kegiatan ── ② Skala usaha ── ③ ── ④ Hasil       │
│ ┌──────────── step sheet ───────────┐ ┌── Ringkasan ──┐  │
│ │ Langkah 2 dari 4                  │ │ Kegiatan  Ubah│  │
│ │ Seberapa besar usaha Anda?        │ │ 56303 Kafe    │  │
│ │ [Rp 200.000.000            ]      │ │ Skala     Ubah│  │
│ │ [Rp 600.000.000            ]      │ │ Pertanyaan    │  │
│ │ [← Kembali]          [Lanjut →]   │ │ ▓▓░░ 2 dari 4 │  │
│ └───────────────────────────────────┘ └───────────────┘  │
└──────────────────────────────────────────────────────────┘
```

The step sheet takes the remaining width and the answers summary is 320 px, sticky. On the result step the summary goes away and the result takes up to 960 px, centred.

**Mobile (below 640 px):** one column. The answers summary is hidden below 960 px (the stepper is enough); "Kembali" and "Lanjut" stay in a sticky bar at the bottom of the step sheet; ledger rows put the stamp under the document name.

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

### Header and views

Deep maroon bar. Left: a round logo mark (lucide `Scale` in gold, with a double ring) and "LEGALIN" in the serif, letter-spaced, with a one-line tagline. Right: the views as buttons; the current one has `aria-current="page"` and a gold underline. A "Langsung ke isi halaman" skip link appears on keyboard focus.

### Hero

Full width. A gradient from `--color-primary-deep` to `--color-primary`, a faint diagonal hatch, and an original gold line illustration (`HeroIllustration`): a classical columned facade behind the title, the scales of justice on the right, and a section sign (§) over an open law book on the left. In front, centred: a gold eyebrow, the title in `--text-display` serif with a smaller second line, a gold ornament, the lead, a gold button ("Mulai pemeriksaan") and a light outline button ("Bandingkan dua profil"), then a strip of figures in gold serif. The figures are real: the fact count comes from `GET /api/health`.

The illustration is drawn for LEGALIN and must stay original; do not replace it with photos of real buildings or statues without the rights to use them.

### Page header

The top of Pemeriksaan and Bandingkan: a short maroon band with a gold bottom rule, a faint crop of the hero illustration without the section sign and book (so nothing sits behind the text), a breadcrumb ("Beranda › Pemeriksaan") with gold links, the page title in serif, and one line of lead.

### Answers summary

Beside the step sheet: "Ringkasan jawaban", with one part per step (Kegiatan, Skala usaha, Pertanyaan, Tanggal pemeriksaan), each with an "Ubah" link back to its step. Unfilled values read "Belum diisi" or "Belum tahu"; a gold bar shows how many questions are answered. It never blocks the check: unknown is allowed.

### Page section

A full-width band with a centred eyebrow, a serif title (`--text-3xl`), a gold ornament, and an optional one-line intro. Bands alternate `canvas` and `paper`.

### Ornament

A thin gold rule with a small diamond in the middle, like the divider in a printed regulation. Under every section title, in the hero, the result certificate, and the footer. Decorative, `aria-hidden`.

### Stepper

Four numbered circles joined by a line: Kegiatan, Skala usaha, Pertanyaan, Hasil. The current step is a filled maroon circle with a soft halo; finished steps are gold with a check mark and can be pressed to go back; later steps are outlined. The current item has `aria-current="step"`.

### Step sheet (wizard)

One step at a time on a white sheet: "Langkah 2 dari 4" in gold, the step's question as a serif title, one line of help, the fields, then "Kembali" (secondary, with a left arrow icon) and "Lanjut" (primary, right arrow icon) on the last line. The last input step's button is "Periksa kewajiban" with a search icon. Moving to a step moves focus to its title. Step 1 requires at least one activity; everything else may be left unknown.

### Result certificate

The top of the result: a white sheet with gold corner brackets, an inner hairline frame, and a faint scales watermark. A maroon seal with the scales, the title "Hasil pemeriksaan", the date in serif italic, "Ubah jawaban" and "Bandingkan" buttons, an ornament, then three summary numbers (Wajib, Belum dapat ditentukan, Tidak wajib) in the status colours with a 3 px top rule, and a dashed rule above the scale and activity facts with their citations. The numbers repeat the sentence screen readers get ("15 dokumen diperiksa: …"), so they are `aria-hidden`.

### Missing-information panel

Between the certificate and the documents, only when something is missing. Amber tint with a 4 px amber left rule, the title "Lengkapi agar semua status dapat ditentukan", and each missing item once, on a white card with a badge "Menentukan N dokumen" and the right control: a money input for capital or sales, a tri-state question, the split-code choice, or "Ubah kegiatan". One button, "Perbarui hasil", re-runs the check without leaving the result.

### Status filter

Pill buttons above the document list: "Semua", "Wajib", "Belum dapat ditentukan", "Tidak wajib", each with its count. The pressed one is maroon (`aria-pressed="true"`).

### Ledger row

One row per document: a gold two-digit number, the name, a one-line note ("2 dasar aturan", "Menunggu 1 data", or the first note), and the stamp on the right. The row is a disclosure button that unfolds the missing data (if any) and the reason chain. On mobile the stamp moves under the name.

### Reason chain

Shown on the cream page colour with a 2 px gold left rule. An ordered list, because the steps really are a sequence: scale, then risk, then the rule. Each step has a sentence in the sans face and its citation beneath it in Source Serif 4 at `--text-sm`, for example *PP 28/2025, Lampiran I.L No. 14*. A citation opens its register details (URL and access date) from `GET /api/sumber/{id}`.

For a document required by several activities, each activity gets its own short chain under a subheading with the KBLI code.

### Tri-state question

A short everyday question as the legend, one hint line, then a segmented control with three options: "Ya", "Tidak", "Belum tahu". "Belum tahu" is selected by default and sends `null`. Each option is at least 44 px tall. "Selengkapnya" folds out the full question and explanation from the knowledge base in the serif, with a gold left rule.

### Money input

Label above, a fixed "Rp" prefix inside the field, digits grouped with dots as the user types (`200.000.000`), and the integer value stored without separators. Empty means unknown, not zero; the hint says "Kosongkan jika belum tahu."

### KBLI picker

A search box with a list of matching codes below it: type a code or words from the title, then press a code to add it. A switch above it selects KBLI 2025 (default) or KBLI 2020. A business can add up to five activities; each appears as a removable row. When a KBLI 2025 code maps to several Lampiran I codes, a follow-up question appears right under it as radio options ("Usaha Anda lebih mirip yang mana?").

### Buttons

| Variant | Look | Use |
| --- | --- | --- |
| Primary | `--color-primary` fill, white text | One per view: "Lanjut", "Periksa kewajiban", "Perbarui hasil", "Bandingkan" |
| Secondary | White fill, `--color-line` border, ink text | "Kembali", "Ubah jawaban", "Ubah kegiatan" |
| Text | No border, primary text, underline on hover | Inline links |
| Accent | Gold fill, deep maroon text | On maroon only: "Mulai pemeriksaan" |
| Ghost light | Transparent, light outline, white text | On maroon only: "Bandingkan dua profil" |

An action that opens another page is a link styled as a button (`ButtonLink`), so it can be opened in a new tab and the back button returns.

Button labels say exactly what happens. Direction is shown with an icon (lucide `ArrowLeft`, `ArrowRight`, `ArrowDown`), never with arrow characters in the text.

### Compare view

The Bandingkan page: the page header, then two complete profiles side by side on desktop, stacked on mobile; then a sheet listing the changed documents (name, old stamp, new stamp, and the cause in one sentence, for example "Skala usaha berubah dari mikro ke kecil"); then both result certificates and lists side by side.

### Notices

- **Disclaimer**, at the foot of every result and in the footer: "LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi DPMPTSP setempat."
- **Error banner**, at the top of the step sheet when the API returns an error, in the error colours with the API's `pesan`. The check returns to the step that holds the offending field.

## Motion

Motion only answers a user's action. The reason chain expands over 150 ms; moving between steps and finishing the check scroll the page smoothly to the check section. No entrance animations on rows or sections. With `prefers-reduced-motion: reduce`, all transitions are off and scrolling jumps.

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
  --leading-3xl: 2.75rem;
  --text-display: clamp(2.5rem, 1.6rem + 4vw, 4.75rem);
  --leading-display: 1.05;

  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-3: 0.75rem;
  --space-4: 1rem;
  --space-5: 1.5rem;
  --space-6: 2rem;
  --space-7: 3rem;
  --space-8: 4rem;
  --space-9: 6rem;

  --radius-stamp: 3px;
  --radius-control: 6px;
  --radius-panel: 10px;

  /* Sheets sit on the page like paper on a desk; dialogs and the mobile bar float. */
  --shadow-sheet: 0 1px 2px rgb(35 26 28 / 0.06), 0 12px 32px rgb(58 12 20 / 0.08);
  --shadow-raised: 0 4px 16px rgb(35 26 28 / 0.14);
  --focus-ring: 2px solid var(--color-primary);

  --content-max: 1200px;
  --reading-max: 820px;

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
