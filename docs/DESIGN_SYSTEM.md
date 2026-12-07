# Design System

LEGALIN's users are owners of warung, kafe, catering, and bakery businesses who want a straight answer to "which permits do I need?" Most will use a phone, and few know the regulations. The interface borrows from the thing they already know from permit offices: a stamped document. Each permit gets a status stamp, and the reasons behind it read like the margin notes of a careful clerk, citing the exact article.

The look is a **Clean Civic Ledger**: a crisp white sticky header, warm neutral `#F8F8F6` background, clean white paper sheets framed by `1px` zinc borders, left-aligned sans-serif typography (`Plus Jakarta Sans`) for all UI headings and controls, `Source Serif 4` reserved specifically for regulation citations and quoted rule text, and stamp blue (`#1E40AF`) as the single brand colour. No ornate gold dividers, classical facades, glassmorphism blurs, or decorative watermarks.

## Principles

1. **One thing at a time.** The profile is asked in short steps with a progress bar, not as one long form. Each step has one question as its title.
2. **The answer comes first.** The results open with the counts and the documents. Explanations are one tap away, never in the way.
3. **Unknown is an honest answer.** Every yes/no question offers "Belum tahu". "Belum dapat ditentukan" is a normal status with a clear next step: the missing data is asked once, in one panel, right above the documents.
4. **Every claim shows its source.** A status without a citation is a bug. Citations use the serif face so they read as quoted law.
5. **Colour carries meaning, never decoration.** The three status colours and the error colour are the only colours that carry status meaning. Stamp blue (`#1E40AF`) is the brand colour and primary action.
6. **Plain Indonesian.** The interface speaks to the owner, not to a lawyer. Questions use short everyday wording; the full legal wording is one tap away under "Selengkapnya".

## Language

The interface is in Bahasa Indonesia. This document is in English for the team, with interface copy quoted in Indonesian.

## Colour

| Token | Hex | Use |
| --- | --- | --- |
| `--color-ink` | `#18181B` | Body text, headings |
| `--color-ink-muted` | `#52525B` | Secondary text, hints, metadata |
| `--color-canvas` | `#F8F8F6` | Page background (warm neutral) |
| `--color-paper` | `#FFFFFF` | Sheets, cards, inputs, sticky header, alternate page bands |
| `--color-surface` | `#F1F1EE` | Quiet panels, count badges, micro-tags |
| `--color-line` | `#E4E4E7` | Hairline borders and dividers |
| `--color-line-strong` | `#D4D4D8` | Stronger dividers, button/control borders |
| `--color-primary` | `#1E40AF` | Stamp blue: primary buttons, active states, links, focus ring; also the Wajib stamp |
| `--color-primary-strong` | `#1E3A8A` | Primary button hover and pressed |
| `--color-primary-deep` | `#0F172A` | Deep slate contrast token |
| `--color-on-primary` | `#FFFFFF` | Text on primary |
| `--color-on-primary-muted` | `#CBD5E1` | Muted text on deep slate |
| `--color-on-primary-tint` | `rgb(255 255 255 / 0.2)` | Badge tint on active primary buttons |
| `--color-accent` | `#1E40AF` | Matches primary stamp blue |
| `--color-accent-strong` | `#1E3A8A` | Strong accent |
| `--color-accent-on-primary` | `#93C5FD` | Light blue highlight on dark surface |

Every text colour meets WCAG AA (at least 4.5:1) on the backgrounds it is used on.

### Status colours

| Status | Text and border | Border accent | Tint background | Mark |
| --- | --- | --- | --- | --- |
| Wajib | `#1E40AF` | `#BFDBFE` | `#EFF6FF` | Filled seal (a dot inside a ring) |
| Tidak wajib | `#15803D` | `#BBF7D0` | `#F0FDF4` | Empty ring |
| Belum dapat ditentukan | `#B45309` | `#FDE68A` | `#FFFBEB` | Broken (dashed) ring |
| Error (input and API errors only) | `#B91C1C` | `#FECACA` | `#FEF2F2` | `CircleAlert` |

Every text colour above meets WCAG AA contrast (at least 4.5:1) on both white and its own tint. Status is never shown by colour alone: the stamp always carries the word, and the three marks differ in shape.

A required document is not a problem; it is an instruction, so it uses stamp blue (`#1E40AF`). Errors use red (`#B91C1C`) and always come with the `CircleAlert` icon and a sentence, so they are never confused with Wajib.

## Typography

| Role | Typeface | Why |
| --- | --- | --- |
| Interface, headings, stamps, and body text | Plus Jakarta Sans (variable) | Clean modern UI sans-serif; clear at small sizes and handles long Indonesian words well |
| Regulation citations and quoted rule text | Source Serif 4 (variable) | Gives citations the register of quoted law and separates "what the rule says" from interface text |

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
| `--text-xs` | 13 / 18 px | 500–700 | Stamp label, eyebrows, metadata, micro-tags |
| `--text-sm` | 14 / 20 px | 400–600 | Hints, citations, captions, nav links |
| `--text-base` | 16 / 25 px | 400–600 | Body, inputs, buttons |
| `--text-lg` | 18 / 27 px | 600–700 | Card titles, group headings |
| `--text-xl` | 22 / 30 px | 700 | Scale values, sheet headings |
| `--text-2xl` | 28 / 36 px | 600–800 | Step titles, section headings, summary figures |
| `--text-3xl` | 36 / 44 px | 600–700 | Large section headings |
| `--text-display` | clamp(2.125rem, 1.4rem + 2.6vw, 3.25rem) / 1.12 | 800 | Hero title only |

Rules:

- Sentence case for headings, buttons, labels, and stamps.
- Eyebrow lines above section titles ("Cara kerja", "Transparansi", "Cakupan", "Rujukan") are left-aligned sans-serif labels in `--color-primary`, letter-spaced 0.08em.
- Body text stays under 70 characters per line. Serif citations get a line height of 1.6.
- Numbers in the ledger, step indices, counts, and money fields use `font-variant-numeric: tabular-nums` so amounts line up.

## Spacing, radius, and borders

Spacing uses a 4 px base (`--space-1` through `--space-9`).

Radius follows hierarchy instead of one value everywhere:

| Token | Value | Use |
| --- | --- | --- |
| `--radius-stamp` | 5 px | Status stamps, count chips, version micro-tags |
| `--radius-control` | 6 px | Inputs, buttons, segmented controls, filter/preset buttons, ledger index cards |
| `--radius-panel` | 10 px | Sheets, hero preview ledger, missing-info panel, demo bar |

Structure comes from crisp `1px` `--color-line` borders, subtle surface alternation (`canvas` vs `paper`), and deliberate spacing. Sheets sit on the page with a subtle `--shadow-sheet`; the mobile sticky action bar uses `--shadow-raised`. Rows inside a sheet never have shadows.

## Layout

LEGALIN has three pages, reached from the header and by URL hash so the browser's back button works: **Beranda** (`#/`), **Pemeriksaan** (`#/periksa`), and **Bandingkan** (`#/bandingkan`). All pages share one unified `--content-max` (`1200px`) vertical container rail with `padding-inline: var(--space-5)`.

**Beranda** alternates `paper` and `canvas` bands, all left-aligned with zero ornamental dividers:

1. **Header**: sticky opaque white bar (`--color-paper`) with the stamp icon mark, "LEGALIN" wordmark + tagline, and `44px` tall nav links (`aria-current="page"` tinted blue).
2. **Hero**: two-column desktop split on `--color-paper`. Left: eyebrow pill, display title (`Kewajiban Perizinan` / `Usaha Makanan & Minuman`), lead, "Mulai pemeriksaan" + "Bandingkan dua profil" actions, and live metadata stats (`jumlah_fakta` from `GET /api/health`, source count, 3 statuses). Right: an example civic ledger preview showing all three stamps and a footer link into `#/periksa`.
3. **Cara kerja** (`canvas`): three hairline-ruled editorial columns (`01`, `02`, `03` top rules, no outer card boxes).
4. **Tiga status** (`paper`): three hairline-ruled columns showing `StatusStamp` and plain-Indonesian definitions.
5. **Cakupan** (`canvas`): four numbered ledger index blocks (`01`–`04`) with document micro-tags.
6. **Dasar hukum** (`paper`): a hairline-ruled two-column regulation register (`Source Serif 4` document title paired with its scope).
7. **Ajakan** (`canvas`): a single contained paper sheet leading to `#/periksa`.
8. **Footer**: crisp paper band with disclaimer and course attribution.

**Pemeriksaan** and **Bandingkan** open with a short white `PageHeader` (breadcrumb, title, one-line lead), followed by the unified `1200px` work area.

```
Pemeriksaan, while answering (960 px and wider)
┌──────────────────────────────────────────────────────────┐
│ ⌸ LEGALIN               Beranda  Pemeriksaan  Bandingkan │
├──────────────────────────────────────────────────────────┤
│ Beranda › Pemeriksaan                                    │ page header
│ Pemeriksaan kewajiban perizinan                          │
├──────────────────────────────────────────────────────────┤
│ Skenario demo: [Warung 56102] [Data Kurang] ...  [Reset] │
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

The step sheet takes the remaining width and the answers summary is 320 px, sticky at `top: var(--header-offset)`. On the result step the summary goes away and the result takes up to 960 px, centred.

**Mobile (below 640 px):** one column. The answers summary is hidden below 960 px (the stepper is enough); "Kembali" and "Lanjut" stay in a sticky bar at the bottom of the step sheet; summary counters stack below 480 px and spread into 3 columns above 480 px; ledger rows move the stamp under the document name.

The ledger groups documents by category, in this order: Perizinan berusaha, Persyaratan dasar, Perizinan pendukung (PB UMKU), Sertifikat halal. Within each group, Wajib rows come first, then Belum dapat ditentukan, then Tidak wajib. Rows are numbered 01, 02, … down the whole list.

## Components

### Status stamp

A crisp rectangular stamp badge—readable at small sizes and consistent with `1px`/`1.5px` ledger borders.

| Property | Value |
| --- | --- |
| Frame | `1.5px solid currentColor`, `--radius-stamp` (`5px`), subtle status tint wash (`--status-*-tint`) |
| Text | Plus Jakarta Sans, `--text-xs`, weight `700`, sentence case (`Wajib`, `Tidak wajib`, `Belum dapat ditentukan`) |
| Mark | An 11 px SVG mark before the word: filled seal (`Wajib`), empty ring (`Tidak wajib`), or broken dashed ring (`Belum dapat ditentukan`) |
| Accessibility | Rendered as text; the mark is `aria-hidden`. Meets WCAG AA contrast on both white and its own tint |

### Demo scenario bars (`CheckPage` & `CompareView`)

Both interactive pages include a quiet top bar with realistic one-click scenarios (`Skenario demo:` / `Skenario perbandingan:`) using `44px` tall `--radius-control` buttons with `aria-pressed` active state and a single-line summary (`ringkas`) shown below when active. Clicking any manual edit clears the active preset marker. On `CompareView`, triggering a comparison scrolls smoothly to the results block.

### Answers summary (`RingkasanProfil`)

Beside the step sheet: "Ringkasan jawaban", with clean hairline-separated sections (Kegiatan, Skala usaha, Pertanyaan, Tanggal pemeriksaan) and "Ubah" links back to each step. Unfilled values read "Belum diisi" or "Belum tahu"; a stamp-blue bar shows how many questions are answered.

### Stepper

Four numbered circles joined by a line: Kegiatan, Skala usaha, Pertanyaan, Hasil. The current step is a filled `--color-primary` circle with a soft blue halo; finished steps are tinted blue with a check mark and can be pressed to go back; later steps are outlined. The current item has `aria-current="step"`.

### Step sheet (`Wizard`)

One step at a time on a white sheet: "Langkah 2 dari 4" in `--color-primary`, the step's question as a sans-serif title, one line of help, the fields, then "Kembali" (secondary, left arrow) and "Lanjut" (primary, right arrow) on the last line. The last input step's button is "Periksa kewajiban" with a search icon. Moving to a step moves focus to its title.

### Result header & ledger (`ResultsView`, `LedgerRow`, `ReasonChain`, `Citation`)

The result opens with a clean white summary sheet (`Hasil pemeriksaan`, check date, "Ubah jawaban" and "Bandingkan" buttons), followed by three status counters with status-colored borders/tints and left accent rules, and scale/activity facts with expandable `Source Serif 4` citations.

Below the optional missing-information panel (`LengkapiData`), the documents sheet provides:
- `44px` rectangular status filter buttons (`Semua`, `Wajib`, `Belum dapat ditentukan`, `Tidak wajib`) with tabular counts, plus a `"Buka semua alasan"` / `"Tutup semua alasan"` bulk toggle for rapid inspection or live demos.
- Category-grouped `LedgerRow` disclosures (01, 02, …) that reveal missing data callouts and ordered `ReasonChain` steps with clickable `Source Serif 4` citations backed by `GET /api/sumber/{id}`.

### Missing-information panel (`LengkapiData`)

Between the summary and the documents, only when something is missing. Amber tint with a `--status-belum-border` border and 4 px amber left rule, the title "Lengkapi agar semua status dapat ditentukan", and each missing item once, on a white card with a rectangular badge "Menentukan N dokumen" (`--radius-stamp`) and the inline input. One button, "Perbarui hasil", re-runs the check without leaving the result.

### Tri-state question & Money input

- `TriStateQuestion`: three `44px` segments ("Ya", "Tidak", "Belum tahu" default `null`) plus an expandable "Selengkapnya" block styled in `Source Serif 4` with a left rule.
- `MoneyInput`: fixed "Rp" prefix inside the field, dot-grouped `tabular-nums` formatting (`200.000.000`), integer value stored without separators, empty means `null`.

### KBLI picker & Side-by-side ProfileForm

- `KbliPicker`: version switch (KBLI 2025 default or KBLI 2020), search box + scrollable list, up to five removable activities with version micro-tags, and inline radio follow-up when a KBLI 2025 code has `pola: "pecah"` (`44px` rows).
- `ProfileForm` (used on `CompareView`): clearly partitioned into Kegiatan, Skala usaha, and Pertanyaan sections separated by `1px` hairlines so side-by-side comparison stays easy to scan.

### Buttons

| Variant | Look | Use |
| --- | --- | --- |
| Primary / Accent | `--color-primary` fill, white text | Main action: "Mulai pemeriksaan", "Lanjut", "Periksa kewajiban", "Perbarui hasil", "Bandingkan" |
| Secondary / Ghost light | White fill, `--color-line-strong` border, ink text | "Kembali", "Ubah jawaban", "Bandingkan dua profil", "Ubah kegiatan" |
| Text | No border, primary text, underline on hover | Inline links |

All primary/secondary buttons enforce `min-height: 44px`. Direction uses lucide icons (`ArrowLeft`, `ArrowRight`), never arrow characters in button text.

### Notices

- **Disclaimer**, at the foot of `CheckPage` results and in the footer: "LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi DPMPTSP setempat."
- **Error banner**, at the top of the step sheet when the API returns an error, in error colours (`--status-error` / `--status-error-tint`) with the API's `pesan`.

## Motion

Motion only answers a user's action. The reason chain expands smoothly, moving between steps scrolls smoothly to the check section, and running a comparison scrolls smoothly to the diff result. No entrance animations on rows or sections. With `prefers-reduced-motion: reduce`, all transitions are off and scrolling jumps.

## Accessibility

- WCAG 2.1 AA as the floor.
- Visible focus on every interactive element: 2 px `--color-primary` outline, offset 2 px.
- Full keyboard flow: Tab through steps, Enter to advance/submit, Enter or Space to toggle ledger disclosures or filters; moving steps focuses the step heading.
- Dynamic regions use `aria-live="polite"` and screen-reader count summaries ("15 dokumen diperiksa: 3 wajib, 4 belum dapat ditentukan.").
- Interactive touch targets (`Button`, nav links, preset buttons, filter buttons, tri-state options, radio rows) are at least `44 px` tall.
- `<html lang="id">` and `aria-describedby` linked form errors.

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

`web/src/styles/tokens.css` holds the full set:

```css
:root {
  --color-ink: #18181b;
  --color-ink-muted: #52525b;
  --color-canvas: #f8f8f6;
  --color-paper: #ffffff;
  --color-surface: #f1f1ee;
  --color-line: #e4e4e7;
  --color-line-strong: #d4d4d8;

  --color-primary: #1e40af;
  --color-primary-strong: #1e3a8a;
  --color-primary-deep: #0f172a;
  --color-on-primary: #ffffff;
  --color-on-primary-muted: #cbd5e1;

  --color-accent: #1e40af;
  --color-accent-strong: #1e3a8a;
  --color-accent-on-primary: #93c5fd;

  --status-wajib: #1e40af;
  --status-wajib-tint: #eff6ff;
  --status-wajib-border: #bfdbfe;
  --status-tidak: #15803d;
  --status-tidak-tint: #f0fdf4;
  --status-tidak-border: #bbf7d0;
  --status-belum: #b45309;
  --status-belum-tint: #fffbeb;
  --status-belum-border: #fde68a;
  --status-error: #b91c1c;
  --status-error-tint: #fef2f2;
  --status-error-border: #fecaca;
  --color-on-primary-tint: rgb(255 255 255 / 0.2);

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
  --text-display: clamp(2.125rem, 1.4rem + 2.6vw, 3.25rem);
  --leading-display: 1.12;

  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-3: 0.75rem;
  --space-4: 1rem;
  --space-5: 1.5rem;
  --space-6: 2rem;
  --space-7: 3rem;
  --space-8: 4rem;
  --space-9: 5rem;

  --radius-stamp: 5px;
  --radius-control: 6px;
  --radius-panel: 10px;

  --shadow-sheet: 0 1px 2px rgb(24 24 27 / 0.04);
  --shadow-raised: 0 4px 14px rgb(24 24 27 / 0.1);
  --focus-ring: 2px solid var(--color-primary);

  --content-max: 1200px;
  --reading-max: 820px;
  --header-offset: 4.75rem;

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
