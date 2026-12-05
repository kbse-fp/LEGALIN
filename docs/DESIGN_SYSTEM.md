# Design System

LEGALIN's users are owners of warung, kafe, catering, and bakery businesses who want a straight answer to "which permits do I need?" Most will use a phone, and few know the regulations. The interface borrows from the thing they already know from permit offices: a stamped document. Each permit gets a status stamp, and the reasons behind it read like the margin notes of a careful clerk, citing the exact article.

The stamp is the one memorable element. Everything around it stays plain, quiet, and easy to read.

## Principles

1. **The answer comes first.** The results open with the documents and their statuses. Explanations are one tap away, never in the way.
2. **Unknown is an honest answer.** Every yes/no question offers "Belum tahu", and the interface treats "Belum dapat ditentukan" as a normal status with a clear next step, not as an error.
3. **Every claim shows its source.** A status without a citation is a bug. Citations use the serif face so they read as quoted law.
4. **Colour carries meaning, never decoration.** The three status colours and the error colour are the only strong colours on the page.
5. **Plain Indonesian.** The interface speaks to the owner, not to a lawyer. Regulation terms appear with their full name the first time.

## Language

The interface is in Bahasa Indonesia. This document is in English for the team, with interface copy quoted in Indonesian.

## Colour

| Token | Hex | Use |
| --- | --- | --- |
| `--color-ink` | `#1A2233` | Body text, headings |
| `--color-ink-muted` | `#5B6475` | Secondary text, hints, metadata |
| `--color-paper` | `#FFFFFF` | Page background, inputs |
| `--color-surface` | `#F4F6F9` | Form panel, ledger header, code areas |
| `--color-line` | `#D5DAE3` | Borders and dividers |
| `--color-primary` | `#2B4C9B` | Primary buttons, links, focus ring; also the Wajib stamp |
| `--color-primary-strong` | `#1F3A7A` | Primary button hover and pressed |

The primary blue is named after the ink of official stamps and materai. It is the only brand colour.

### Status colours

| Status | Text and border | Tint background | Icon (lucide) |
| --- | --- | --- | --- |
| Wajib | `#2B4C9B` | `#E8EEFA` | `Stamp` |
| Tidak wajib | `#276B43` | `#E6F4EC` | `Minus` |
| Belum dapat ditentukan | `#9A5B00` | `#FDF1DC` | `CircleHelp` |
| Error (input and API errors only) | `#B3261E` | `#FBEAEA` | `CircleAlert` |

Every text colour above meets WCAG AA contrast (at least 4.5:1) on both white and its own tint. Status is never shown by colour alone: the stamp always carries the word and the icon.

Red is reserved for errors. A required document is not a problem; it is an instruction, so it uses the calm primary blue.

## Typography

| Role | Typeface | Why |
| --- | --- | --- |
| Interface, headings, body | Plus Jakarta Sans (variable) | Designed for Jakarta's city identity; clear at small sizes and handles long Indonesian words well |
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
| `--text-xs` | 13 / 18 px | 500 | Stamp label, table metadata |
| `--text-sm` | 14 / 20 px | 400 | Hints, citations, captions |
| `--text-base` | 16 / 25 px | 400 | Body, inputs, buttons |
| `--text-lg` | 18 / 27 px | 600 | Document names in the ledger |
| `--text-xl` | 22 / 30 px | 700 | Section headings |
| `--text-2xl` | 28 / 36 px | 700 | Page title |

Rules:

- Sentence case everywhere: headings, buttons, labels, stamps. No all-caps labels.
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

Radius follows hierarchy instead of one value everywhere:

| Token | Value | Use |
| --- | --- | --- |
| `--radius-stamp` | 3 px | Status stamps; close to square, like a rubber stamp |
| `--radius-control` | 6 px | Inputs, buttons, segmented controls |
| `--radius-panel` | 10 px | The form panel and dialogs |

Structure comes from 1 px `--color-line` borders and spacing. Shadows are used only on dialogs and the mobile sticky action bar (`0 4px 16px rgb(26 34 51 / 0.12)`), never on cards or rows.

## Layout

Two steps on one page: the business profile, then the results ledger.

**Desktop (960 px and wider):** the form sits in a 400 px left column that stays in view while the results scroll on the right.

```
┌──────────────────────────────────────────────────────────────────┐
│ LEGALIN                                     Bandingkan profil    │
├─────────────────────┬────────────────────────────────────────────┤
│ Profil usaha        │ Hasil pemeriksaan, 30 November 2026        │
│                     │ Skala mikro, risiko menengah rendah        │
│ Kegiatan (KBLI)     │ Boleh beroperasi setelah NIB terbit dan    │
│ [56102 Warung... ▾] │ pernyataan mandiri disampaikan             │
│                     ├────────────────────────────────────────────┤
│ Modal usaha         │ Perizinan berusaha                         │
│ [Rp 200.000.000   ] │  NIB ........................ [▣ Wajib]    │
│ Hasil penjualan     │  Sertifikat Standar ......... [▣ Wajib]    │
│ [Rp 600.000.000   ] │ Persyaratan dasar                          │
│                     │  KKPR ......... [? Belum dapat ditentukan] │
│ Gedung bersama?     │   ⓘ Lengkapi: gedung bersama  Isi sekarang │
│ (Ya)(Tidak)(Belum)  │ Perizinan pendukung                        │
│                     │  Label HSP ................... [▣ Wajib]   │
│ [Periksa kewajiban] │  SLHS ................. [– Tidak wajib]    │
└─────────────────────┴────────────────────────────────────────────┘
```

**Mobile (below 640 px):** one column. The form comes first, with "Periksa kewajiban" in a sticky bar at the bottom. After checking, the page scrolls to the results, and a "Ubah profil" link returns to the form.

Content is left-aligned throughout. The ledger groups documents by category, in this order: Perizinan berusaha, Persyaratan dasar, Perizinan pendukung (PB UMKU), Sertifikat halal. Within each group, Wajib rows come first, then Belum dapat ditentukan, then Tidak wajib.

## Components

### Status stamp

The signature element. A compact label with a double border that recalls a rubber stamp.

| Property | Value |
| --- | --- |
| Shape | `border: 3px double currentColor`, `--radius-stamp`, padding 2 px 8 px |
| Text | `--text-xs`, weight 700, sentence case, letter-spacing 0.01em |
| Colour | Status text colour on its tint background |
| Content | Icon (16 px) and word: "Wajib", "Tidak wajib", "Belum dapat ditentukan" |
| Accessibility | Rendered as text, not an image; the icon is `aria-hidden` |

Stamps are not rotated or textured. The double border is enough.

### Ledger row

One row per document: name (`--text-lg`), full name or category in muted text beneath it, and the stamp on the right. The row is a disclosure button ("Lihat dasar aturan") that expands the reason chain. On mobile the stamp moves under the name.

### Reason chain

An ordered list, because the steps really are a sequence: scale, then risk, then the rule. Each step has a sentence in the sans face and its citation beneath it in Source Serif 4 at `--text-sm`, for example *PP 28/2025, Lampiran I.L No. 14*. A citation links to `GET /api/sumber/{id}` details in a small popover.

For a document required by several activities, each activity gets its own short chain under a subheading with the KBLI code and title.

### Missing information callout

Shown inside a ledger row with status Belum dapat ditentukan. A 3 px left rule in the amber status colour on the amber tint, listing each missing item as a question with an "Isi sekarang" link that scrolls to and focuses the matching form field.

### Tri-state question

A segmented control with three options: "Ya", "Tidak", "Belum tahu". "Belum tahu" is selected by default and sends `null`. Each option is at least 44 px tall. A hint line below the label explains the question in plain words.

### Money input

Label above, a fixed "Rp" prefix inside the field, digits grouped with dots as the user types (`200.000.000`), and the integer value stored without separators. Empty means unknown, not zero; the hint says "Kosongkan jika belum tahu."

### KBLI picker

A search box with a list of matching codes below it: type a code or words from the title, then press a code to add it. A switch above it selects KBLI 2025 (default) or KBLI 2020. A business can add up to five activities; each appears as a removable row. When a KBLI 2025 code maps to several Lampiran I codes, a follow-up question appears right under it as radio options ("Usaha Anda lebih mirip yang mana?").

### Buttons

| Variant | Look | Use |
| --- | --- | --- |
| Primary | `--color-primary` fill, white text | One per view: "Periksa kewajiban", "Bandingkan" |
| Secondary | White fill, `--color-line` border, ink text | "Ubah profil", "Tambah kegiatan" |
| Text | No border, primary text, underline on hover | "Lihat dasar aturan", "Isi sekarang" |

Button labels say exactly what happens. No arrows appended to labels.

### Compare view

Two result summaries side by side on desktop, stacked on mobile. Above them, a list of changed documents: name, old stamp, new stamp, and the cause in one sentence ("Skala usaha berubah dari mikro ke kecil").

### Notices

- **Disclaimer**, at the foot of every result: "LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi DPMPTSP setempat."
- **Error banner**, at the top of the form when the API returns an error, in the error colours with the API's `pesan`.

## Motion

Motion only answers a user's action. The reason chain expands over 150 ms; the page scrolls smoothly to the results after a check. No entrance animations on rows or sections. With `prefers-reduced-motion: reduce`, all transitions are off and scrolling jumps.

## Accessibility

- WCAG 2.1 AA as the floor.
- Visible focus on every interactive element: 2 px `--color-primary` outline, offset 2 px.
- The whole flow works by keyboard: Tab through the form, Enter to check, Enter or Space to expand a row.
- The results region has `aria-live="polite"` and a heading that announces the count: "15 dokumen diperiksa: 3 wajib, 4 belum dapat ditentukan."
- Touch targets are at least 44 by 44 px.
- `<html lang="id">`.
- Form errors are linked to their fields with `aria-describedby`.

## Copy guidelines

| Do | Don't |
| --- | --- |
| "Periksa kewajiban" | "Submit", "Proses" |
| "Belum dapat ditentukan. Lengkapi: modal usaha." | "Data tidak valid" |
| "Modal usaha tidak boleh bernilai negatif." | "Maaf, terjadi kesalahan!" |
| "Isi profil usaha untuk melihat dokumen yang perlu Anda miliki." | An empty white panel |
| "Persetujuan Bangunan Gedung (PBG)" on first mention | "PBG" alone on first mention |

- Address the user as "Anda".
- Format money with `Intl.NumberFormat("id-ID")`: "Rp200.000.000".
- Format dates as "30 November 2026".
- Errors say what went wrong and how to fix it. They never apologise.

## Tokens file

`web/src/styles/tokens.css`:

```css
:root {
  --color-ink: #1A2233;
  --color-ink-muted: #5B6475;
  --color-paper: #FFFFFF;
  --color-surface: #F4F6F9;
  --color-line: #D5DAE3;
  --color-primary: #2B4C9B;
  --color-primary-strong: #1F3A7A;

  --status-wajib: #2B4C9B;      --status-wajib-tint: #E8EEFA;
  --status-tidak: #276B43;      --status-tidak-tint: #E6F4EC;
  --status-belum: #9A5B00;      --status-belum-tint: #FDF1DC;
  --status-error: #B3261E;      --status-error-tint: #FBEAEA;

  --font-sans: "Plus Jakarta Sans Variable", "Segoe UI", Roboto, Arial, sans-serif;
  --font-serif: "Source Serif 4 Variable", Georgia, "Times New Roman", serif;

  --text-xs: 0.8125rem;  --leading-xs: 1.125rem;
  --text-sm: 0.875rem;   --leading-sm: 1.25rem;
  --text-base: 1rem;     --leading-base: 1.5625rem;
  --text-lg: 1.125rem;   --leading-lg: 1.6875rem;
  --text-xl: 1.375rem;   --leading-xl: 1.875rem;
  --text-2xl: 1.75rem;   --leading-2xl: 2.25rem;

  --space-1: 0.25rem; --space-2: 0.5rem; --space-3: 0.75rem; --space-4: 1rem;
  --space-5: 1.5rem;  --space-6: 2rem;   --space-7: 3rem;     --space-8: 4rem;

  --radius-stamp: 3px;
  --radius-control: 6px;
  --radius-panel: 10px;

  --shadow-raised: 0 4px 16px rgb(26 34 51 / 0.12);
  --focus-ring: 2px solid var(--color-primary);

  --bp-sm: 640px;
  --bp-lg: 960px;
}
```

CSS custom properties cannot be used inside media queries, so breakpoints in `@media` rules use the literal values 640 px and 960 px; the tokens above document them.

## Out of scope for now

- Dark mode. The tokens are structured so a dark theme can be added later by redefining them.
- An English interface.
- Printing has a simple stylesheet (form hidden, all reason chains expanded) as a roadmap "Should" item, not a separate design.
