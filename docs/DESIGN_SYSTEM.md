# Design System

LEGALIN's users are owners of warung, kafe, catering, and bakery businesses who want a straight answer to "which permits do I need?" Most will use a phone, and few know the regulations. The interface borrows from the thing they already know from permit offices: a stamped document. Each permit gets a status stamp, and the reasons behind it read like the margin notes of a careful clerk, citing the exact article.

The look is that of a well-kept legal document: navy ink on cream paper, serif titles like the headings of a regulation, thin gold rules as ornaments, and results laid out on a white sheet. The stamp stays the one element that carries the answer; everything around it stays quiet and easy to read.

## Principles

1. **The answer comes first.** The results open with the documents and their statuses. Explanations are one tap away, never in the way.
2. **Unknown is an honest answer.** Every yes/no question offers "Belum tahu", and the interface treats "Belum dapat ditentukan" as a normal status with a clear next step, not as an error.
3. **Every claim shows its source.** A status without a citation is a bug. Citations use the serif face so they read as quoted law.
4. **Colour carries meaning; gold only decorates.** The three status colours and the error colour are the only colours that carry information. Navy is the brand and the primary action. Gold appears only as ornament (rules, dividers, icons on navy) and never as the only sign of anything.
5. **Plain Indonesian.** The interface speaks to the owner, not to a lawyer. Regulation terms appear with their full name the first time.

## Language

The interface is in Bahasa Indonesia. This document is in English for the team, with interface copy quoted in Indonesian.

## Colour

| Token | Hex | Use |
| --- | --- | --- |
| `--color-ink` | `#1B2333` | Body text |
| `--color-ink-muted` | `#5A6172` | Secondary text, hints, metadata |
| `--color-canvas` | `#F7F3EA` | Page background (cream paper) |
| `--color-paper` | `#FFFFFF` | Sheets (form, results, cards) and inputs |
| `--color-surface` | `#EFE8D9` | Hover and quiet panels |
| `--color-line` | `#E0D7C4` | Borders and dividers |
| `--color-line-strong` | `#C9BDA3` | Stronger dividers |
| `--color-primary` | `#1F2E4D` | Header, headings, primary buttons, links, focus ring; also the Wajib stamp |
| `--color-primary-strong` | `#142039` | Primary button hover and pressed; footer |
| `--color-on-primary` | `#FFFFFF` | Text on navy |
| `--color-on-primary-muted` | `#E9E3D3` | Secondary text on navy |
| `--color-accent` | `#A8823A` | Gold ornaments: top rules of sheets, dividers, the header underline |
| `--color-accent-strong` | `#7A5A1E` | Gold text on cream (eyebrow lines, icons) |
| `--color-accent-on-primary` | `#D9B970` | Gold on navy (logo mark, active view underline) |

Navy is the brand colour, after the ink of official documents. Gold is used the way a printed regulation uses rules and ornaments: sparingly, and never to carry meaning. Every text colour meets WCAG AA (4.5:1) on the backgrounds it is used on; gold ornaments meet 3:1 against the cream page.

### Status colours

| Status | Text and border | Tint background | Icon (lucide) |
| --- | --- | --- | --- |
| Wajib | `#1F2E4D` | `#E4E9F2` | `Stamp` |
| Tidak wajib | `#256641` | `#E3F1E8` | `Minus` |
| Belum dapat ditentukan | `#874F00` | `#FAEBD3` | `CircleHelp` |
| Error (input and API errors only) | `#A3241C` | `#F8E6E4` | `CircleAlert` |

Every text colour above meets WCAG AA contrast (at least 4.5:1) on both white and its own tint. Status is never shown by colour alone: the stamp always carries the word and the icon.

Red is reserved for errors. A required document is not a problem; it is an instruction, so it uses the calm primary navy.

## Typography

| Role | Typeface | Why |
| --- | --- | --- |
| Interface and body text | Plus Jakarta Sans (variable) | Designed for Jakarta's city identity; clear at small sizes and handles long Indonesian words well |
| Headings, the brand name, summary numbers, regulation citations, and quoted rule text | Source Serif 4 (variable) | Gives titles and citations the register of a legal document and separates "what the rule says" from interface text |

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
| `--text-2xl` | 28 / 36 px | 650 | Section title, summary numbers |
| `--text-display` | 32 to 52 px (fluid) / 1.12 | 600 | Hero title and compare page title only |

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

Structure comes from 1 px `--color-line` borders and spacing. Sheets (the form, the results, cards in the hero and legal basis) sit on the cream page with a soft `--shadow-sheet` and a 3 px top rule: gold for input and reference sheets, navy for results. Dialogs and the mobile sticky action bar use the stronger `--shadow-raised`. Rows inside a sheet never have shadows.

## Layout

The check page has four bands: a navy header with the brand and the two views (Pemeriksaan, Bandingkan profil) with a gold underline; a hero that says what LEGALIN does, the three steps, and a sample result; the workspace with the profile sheet and the results sheet; and the legal basis list, followed by a navy footer with the disclaimer. The content is at most 1200 px wide and centred.

**Desktop (960 px and wider):** the form sheet sits in a 400 px left column that stays in view while the results sheet scrolls on the right. The diagram below shows the workspace band.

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

### Header and views

Navy bar with a gold bottom rule. Left: a round logo mark (lucide `Scale` in gold) and "LEGALIN" in the serif with a one-line tagline. Right: the views as buttons; the current one has `aria-current="page"` and a gold underline.

### Hero

Eyebrow line in `--color-accent-strong`, the title in `--text-display` serif, a gold ornament (a thin rule with a small diamond), a lead paragraph, and the three steps (Isi profil usaha, Periksa kewajiban, Telusuri dasarnya), each with a navy circle icon. On wide screens a sample result sheet sits on the right, labelled "Contoh hasil pemeriksaan" so it is never mistaken for an answer. The background has faint gold ruled lines, like ledger paper.

### Summary numbers

At the top of the results sheet: three tiles, one per status, in the order Wajib, Belum dapat ditentukan, Tidak wajib. Each shows the count in the serif at `--text-2xl` and the status word, in the status colour on its tint with a 3 px left rule. The tiles repeat the sentence that screen readers get ("15 dokumen diperiksa: …"), so they are `aria-hidden`.

### Legal basis

Under the workspace: the regulations the knowledge base reads, as cards with a gold left rule, the document name in the serif and what it is used for beneath it. Names are written exactly as in `kb/sources.pl`.

### Ledger row

One row per document: name (`--text-lg`), full name or category in muted text beneath it, and the stamp on the right. The row is a disclosure button ("Lihat dasar aturan") that expands the reason chain. On mobile the stamp moves under the name.

### Reason chain

Shown on the cream page colour with a 2 px gold left rule. An ordered list, because the steps really are a sequence: scale, then risk, then the rule. Each step has a sentence in the sans face and its citation beneath it in Source Serif 4 at `--text-sm`, for example *PP 28/2025, Lampiran I.L No. 14*. A citation links to `GET /api/sumber/{id}` details in a small popover.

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

- **Disclaimer**, at the foot of every result and in the footer: "LEGALIN membantu memahami kewajiban perizinan. Untuk pengajuan, gunakan OSS atau hubungi DPMPTSP setempat."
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

`web/src/styles/tokens.css` holds the full set; the colour, shadow, and display-size tokens are listed above. The rest:

```css
:root {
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

  --shadow-sheet: 0 1px 2px rgb(27 35 51 / 0.06), 0 8px 24px rgb(27 35 51 / 0.06);
  --shadow-raised: 0 4px 16px rgb(27 35 51 / 0.12);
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
