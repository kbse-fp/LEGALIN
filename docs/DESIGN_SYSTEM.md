# Design System

LEGALIN's users are owners of warung, kafe, catering, and bakery businesses who want a straight answer to "which permits do I need?" Most will use a phone, and few know the regulations.

The look is warm and quiet, like a good coffee house: espresso and cream, large light headlines, generous space, and the product itself as the picture. Pages are built from full-width **bands** that alternate in tone (espresso, white, cream); bands, not rules or boxes, separate one part of a page from the next. The one memorable element is the status stamp, pressed like ink beside each document.

## Principles

1. **One thing at a time.** The profile is asked in short steps with a progress bar, not as one long form. Each step has one question as its title.
2. **Show the product; let pictures set the mood, not explain.** Product pictures on the home page are real LEGALIN components in an app frame. Two darkened photos (warm light, golden bokeh) sit behind dark bands, and three public-domain legal engravings (quill, scales, scroll) mark the home page steps. Nothing else: no coffee imagery, icon circles, or ornaments. Every image is listed with its licence in `web/ASSETS.md`.
3. **Tone separates, not boxes.** A part of a page is a band of one tone. Inside a band, content is arranged with space and type; a white card is used only where the user works (the step, the result, the start box).
4. **The answer comes first.** The result opens with the counts and the documents. Explanations are one tap away.
5. **Unknown is an honest answer.** Every yes/no question offers "Belum tahu". "Belum dapat ditentukan" is a normal status with a clear next step: the missing data is asked once, in one panel, right above the documents.
6. **Every claim shows its source.** A status without a citation is a bug. Citations use the serif face so they read as quoted law.
7. **Plain Indonesian.** Questions use short everyday wording; the full legal wording is one tap away under "Selengkapnya".

## Language

The interface is in Bahasa Indonesia. This document is in English for the team, with interface copy quoted in Indonesian.

## Colour

| Token | Hex | Use |
| --- | --- | --- |
| `--color-espresso` | `#17110E` | Dark bands, header, footer, page headers |
| `--color-roast` | `#2A1E18` | Tiles on espresso, the app frame chrome |
| `--color-on-dark` | `#FFFFFF` | Text on espresso |
| `--color-on-dark-muted` | `#A8968A` | Secondary text on espresso |
| `--color-latte` | `#D8C3A5` | Eyebrows and links on espresso |
| `--color-canvas` | `#F4EEE6` | Cream bands and the page behind cards |
| `--color-paper` | `#FFFFFF` | White bands, cards, inputs |
| `--color-surface` | `#EBE3D8` | Hover, light app frame chrome |
| `--color-ink` | `#1C1512` | Text on light surfaces |
| `--color-ink-muted` | `#5E534C` | Secondary text, hints |
| `--color-line` | `#DDD3C6` | Rules between rows |
| `--color-line-strong` | `#8E8378` | Rules that must be seen |
| `--color-primary` | `#6B4226` | Coffee: primary buttons, links, focus, eyebrows on light; also the Wajib stamp |
| `--color-primary-strong` | `#4E2F1B` | Primary button hover |
| `--color-accent` | `#C9965F` | Caramel: the glow, small highlights on espresso |

**The one gradient** (`--glow-coffee`) is a warm caramel light rising from the bottom of an espresso band. It is used on the home opening, the closing band, and page headers, nowhere else.

Every text colour meets WCAG AA (4.5:1) on the backgrounds it is used on.

### Status colours

| Status | Text and border | Tint background | Mark |
| --- | --- | --- | --- |
| Wajib | white on `#6B4226` (solid) | — | Full square |
| Tidak wajib | `#4F4A45` | `#ECE8E2` | Empty square |
| Belum dapat ditentukan | `#7A4F00` | `#F6EBD3` | Half-filled square |
| Error (input and API errors only) | `#A3261E` | `#F8E6E4` | `CircleAlert` |

Every text colour above meets WCAG AA contrast on its background (white on coffee 8.6:1). Status is never shown by colour alone: the stamp always carries the word, and the three marks differ in how much of the square is filled.

## Typography

| Role | Typeface | Why |
| --- | --- | --- |
| Headlines, interface, and body | Plus Jakarta Sans (variable) | Headlines are set large, at weight 400, with tight tracking (−0.035em to −0.045em); this carries the premium feel |
| Regulation citations, stamps, quoted rule text, figures in the result | Source Serif 4 (variable) | Separates "what the rule says" from interface text |

Both are self-hosted through Fontsource, so the app works offline during the demo.

### Type scale

| Token | Size / line height | Weight | Use |
| --- | --- | --- | --- |
| `--text-xs` | 13 / 18 px | 700 | Eyebrows and buttons (capitals, letter-spaced), labels |
| `--text-sm` | 14 / 20 px | 400 | Hints, citations, captions |
| `--text-base` | 16 / 25 px | 400 | Body, inputs |
| `--text-lg` | 18 / 27 px | 400 | Intros and leads |
| `--text-xl` | 22 / 30 px | 400–500 | Tile titles, group headings |
| `--text-2xl` | 28 / 36 px | 400 | Sub-headings |
| `--text-3xl` | 32 to 44 px (fluid) / 1.12 | 400 | Band titles, step titles, the result title |
| `--text-display` | 44 to 84 px (fluid) / 1.02 | 400 | The home page headline only |

Rules:

- Headlines are sentence case and end with a full stop when they are a statement ("Tiga status, tanpa tebakan.").
- Eyebrows, buttons, and navigation are small capitals with 0.08–0.1em letter-spacing. Everything else is sentence case.
- Body text stays under 70 characters per line.
- Numbers in the ledger, the counts, and money fields use tabular figures.

## Spacing, radius, and depth

Spacing uses a 4 px base, from `--space-1` (4 px) to `--space-10` (128 px). Bands use 64 px of vertical padding on small screens and 128 px from 960 px up.

| Token | Value | Use |
| --- | --- | --- |
| `--radius-stamp` | 2 px | Status stamps |
| `--radius-control` | 2 px | Buttons, inputs: square, like the reference |
| `--radius-panel` | 8 px | Cards and tiles |
| `--radius-frame` | 12 px | The app frame |

Depth: white cards on cream have a very soft shadow and no border. The app frame on espresso has a deep shadow (`--shadow-frame`). Tiles on espresso are a lighter tone (roast) with no border and no shadow. Nothing else has a shadow.

## Layout

Three pages, reached from the header and by URL hash so the browser's back button works: **Beranda** (`#/`), **Pemeriksaan** (`#/periksa`), and **Bandingkan** (`#/bandingkan`). The profile and the result survive moving between pages. Content is at most 1200 px wide.

**Header** (all pages): espresso, the letter-spaced wordmark "LEGALIN" on the left, the pages in small capitals, and a white "Mulai pemeriksaan" button on the right (hidden on Pemeriksaan itself).

**Beranda**, top to bottom:

| Band | Tone | Content |
| --- | --- | --- |
| Opening | espresso photo (warm light) + glow | Eyebrow, centred display headline, lead, the real basis ("Disusun dari 151 fakta peraturan…", from `GET /api/health`), a white and an outline button, then the app frame showing a real result |
| Langkah | espresso photo (golden bokeh) | Centred serif title "Tiga langkah, *satu jawaban.*", then three staggered step cards |
| Cara kerja | white | Split header ("Di dalam pemeriksaan"; title left, intro and button right), then two light app frames (the yes/no question, the reason chain) with captions |
| Tiga status | espresso | Split header, then three roast tiles, each a stamp, a short title, and a line |
| Cakupan | cream | Split header, then four numbered text columns (01–04), no boxes |
| Dasar hukum | white | Title left, the five regulations as a numbered list (01–05) right |
| Mulai | espresso + glow | Centred title and intro, then the white start box |

**Pemeriksaan** and **Bandingkan** open with the page header (an espresso band with the glow, breadcrumb, large light title, lead), then the work on cream:

```
Pemeriksaan, while answering (960 px and wider)
███████████████████████████████████████████████████████████████████  espresso
 BERANDA › PEMERIKSAAN
 Pemeriksaan kewajiban perizinan
 Lead …
───────────────────────────────────────────────────────────────────  cream
 ▬▬▬▬▬▬▬▬ ▬▬▬▬▬▬▬▬ ──────── ────────
 Langkah 1 ✓  Langkah 2  Langkah 3  Langkah 4
 ┌ white card ─────────────────────────┐   Ringkasan jawaban
 │ LANGKAH 2 DARI 4                    │   Kegiatan            Ubah
 │ Seberapa besar usaha Anda?          │   Skala usaha         Ubah
 │ [Rp 200.000.000               ]     │   Pertanyaan          Ubah
 │ [← KEMBALI]           [LANJUT →]    │
 └─────────────────────────────────────┘
███████████████████████████████████████████████████████████████████  footer
```

On the result step the summary goes away and the result takes the full width.

**Mobile (below 640 px):** one column; bands keep their tones; the answers summary is hidden below 960 px; "Kembali" and "Lanjut" stay in a sticky bar at the bottom of the step card. The result lays itself out for its own width (container queries), so the two results side by side on Bandingkan stack their rows instead of squeezing them.

The ledger groups documents by category, in this order: Perizinan berusaha, Persyaratan dasar, Perizinan pendukung (PB UMKU), Sertifikat halal. Within each group, Wajib rows come first, then Belum dapat ditentukan, then Tidak wajib. Rows are numbered 01, 02, … down the whole list.

## Components

### Status stamp

A square-cornered tag in the interface sans, with three levels of emphasis so the eye goes to what matters.

| Property | Value |
| --- | --- |
| Shape | 28 px tall, padding 4 px 10 px 4 px 9 px, radius 2 px (square, like the buttons) |
| Text | Plus Jakarta Sans, `--text-sm`, weight 600, sentence case: "Wajib", "Belum dapat ditentukan", "Tidak wajib" |
| Mark | A 9 px sharp square in the text colour before the word, filled to show how settled the obligation is: full (Wajib), half (Belum dapat ditentukan), empty (Tidak wajib). No ticks or icon library |
| Wajib | Solid coffee with white text and mark: the one status that should stand out |
| Belum dapat ditentukan | Amber tint, amber text, a thin amber border |
| Tidak wajib | Pale grey tint, grey text, a grey border: legible on light and espresso, but quiet |
| Accessibility | Rendered as text; the mark is `aria-hidden`; status is never carried by colour alone |

Stamps are not rotated or textured.

### Band

A full-width part of a page in one tone (`light`, `cream`, `dark`, `black`), optionally with the coffee glow. Its header is either **split** (eyebrow and title on the left; intro and an action on the right, from 960 px) or **centred**. Titles are `--text-3xl` (or `--text-display` for the home opening), weight 400, tight tracking. Bands are the only separators between parts of a page.

Two options, for dark tones only:

- **Photo** (`gambar="/images/…"`): the photo covers the band under an espresso wash (70 % at the top, 42 % in the middle, 75 % at the bottom), so white text keeps AA contrast. Use at most two photo bands per page.
- **Serif** (`serif`): the title is set in Source Serif 4, weight 400; words wrapped in `<em>` become italic caramel accents. Used for one headline per page at most, so it stays special.

### Step cards

`LangkahKartu`, on the home page under the opening: three white cards (radius 4 px, a deep soft shadow) on the bokeh photo band, staggered downwards from 960 px (the second card 48 px lower, the third 96 px) and stacked on smaller screens. Each card has an engraving, a serif title with one italic coffee word, one line of text, and a round arrow link (a 56 × 34 px pill with a caramel border that fills coffee on hover). The cards are an ordered list; each title carries a visually hidden "Langkah N:".

The engravings are Pearson Scott Foresman line art (public domain), stored as black-on-transparent WebP and used as a CSS `mask` filled with `--color-accent`, so their colour follows the tokens.

### App frame

`BingkaiAplikasi`: a window with a 38 px chrome bar (three dots and an address pill, such as "legalin · hasil pemeriksaan") around real LEGALIN components, used as the pictures on the home page. `dark` chrome on espresso with a deep shadow, `light` chrome on white. The content can be cropped to a height and fades out at the bottom. It is `inert` and `aria-hidden`; a caption describes it for screen readers. The examples show the API.md example (a micro warung makan) and are labelled as examples.

### Page header

The top of Pemeriksaan and Bandingkan: an espresso band continuing the site header, with a softer coffee glow, the breadcrumb in small capitals (latte links), the title at 40–64 px weight 400, and one line of lead.

### Footer

Espresso. On the left the wordmark and the tagline "Kepastian izin untuk usaha makanan dan minuman." in large light type; then link columns (Halaman, Dasar hukum, Tentang) with white headings and muted links; then a bottom row with the disclaimer on the left and "© 2026 LEGALIN" on the right, under a faint rule that spans the text column.

### Start box

The white card on the home page's closing band: "LANGKAH 1 DARI 4", "Mulai dari kegiatan usaha Anda", the KBLI picker, and one full-width button. With an activity chosen it reads "Lanjut ke skala usaha" and opens the check at step 2; otherwise "Mulai pemeriksaan" opens it at step 1.

### Stepper

A segmented bar, one segment per step: a 4 px rule on top (coffee when done, ink when current, light when later), then "Langkah 1 ✓" and the step name. Finished steps can be pressed to go back. The current item has `aria-current="step"`.

### Step card (wizard)

One step at a time on a white card with a soft shadow: "Langkah 2 dari 4" in coffee, the step's question as a large light title, one line of help, the fields, then "Kembali" (secondary) and "Lanjut" (primary). The last input step's button is "Periksa kewajiban". Moving to a step moves focus to its title. Step 1 requires at least one activity; everything else may be left unknown.

### Answers summary

Beside the step card, as notes rather than a card: an ink rule, "Ringkasan jawaban", then one part per step separated by light rules, each with an underlined "Ubah" link. Unfilled values read "Belum diisi" or "Belum tahu"; a thin coffee bar shows how many questions are answered. No icons.

### Result sheet

A white card with a soft shadow: "Lembar hasil" in coffee, the title, and "Diperiksa per 7 Desember 2026" in serif italic; "Ubah jawaban" and "Bandingkan" on the right. Then the three counts as large serif numerals in the status colours, separated by vertical rules, and the facts (scale from capital, scale for halal, each activity) as a ruled list with their citations. The counts are `aria-hidden`; screen readers get the sentence "15 dokumen diperiksa: …".

### Missing-information panel

Between the result sheet and the documents, only when something is missing. Amber tint with an amber left rule, the title "Lengkapi agar semua status dapat ditentukan", and each missing item once, on a white card with a badge "Menentukan N dokumen" and the right control. One button, "Perbarui hasil", re-runs the check without leaving the result.

### Status filter

Underlined tabs above the document list: "Semua", "Wajib", "Belum dapat ditentukan", "Tidak wajib", each with its count. The pressed one is in ink with a coffee underline (`aria-pressed="true"`).

### Ledger row

One row per document: a coffee two-digit number, the name, a one-line note ("2 dasar aturan", "Menunggu 1 data", or the first note), and the stamp on the right. The row is a disclosure button that unfolds the missing data (if any) and the reason chain. When the result is narrow the stamp moves under the name.

### Reason chain

On the cream colour with a 2 px caramel left rule. An ordered list: scale, then risk, then the rule. Each step has a sentence in the sans face and its citation beneath it in Source Serif 4, for example *PP 28/2025, Lampiran I.L No. 14*. A citation opens its register details from `GET /api/sumber/{id}`.

### Tri-state question

A short everyday question as the legend, one hint line, then a segmented control: "Ya", "Tidak", "Belum tahu". "Belum tahu" is selected by default and sends `null`. Each option is at least 44 px tall; the selected one is filled coffee. "Selengkapnya" folds out the full question from the knowledge base in the serif.

### Money input

Label above, a fixed "Rp" prefix inside the field, digits grouped with dots as the user types (`200.000.000`), and the integer value stored without separators. Empty means unknown, not zero; the hint says "Kosongkan jika belum tahu."

### KBLI picker

A search box with a list of matching codes below it: type a code or words from the title, then press a code to add it. A switch above it selects KBLI 2025 (default) or KBLI 2020. A business can add up to five activities; each appears as a removable row. When a KBLI 2025 code maps to several Lampiran I codes, a follow-up question appears right under it ("Usaha Anda lebih mirip yang mana?").

### Buttons

Square (2 px radius), 48 px tall, small capitals with 0.08em letter-spacing.

| Variant | Look | Use |
| --- | --- | --- |
| Primary | Coffee fill, white text | One per view on light: "Lanjut", "Periksa kewajiban", "Perbarui hasil" |
| Secondary | Ink outline; fills ink on hover | "Kembali", "Ubah jawaban", "Bandingkan" |
| Light | White fill, espresso text; latte on hover | The main action on espresso: "Mulai pemeriksaan" |
| Outline light | Light outline on espresso | A second action on espresso: "Bandingkan dua profil" |
| Text | Coffee, underlined, sentence case | Inline links |

An action that opens another page is a link styled as a button (`ButtonLink`). Direction is shown with an icon (lucide `ArrowLeft`, `ArrowRight`), never with arrow characters in the text.

### Compare view

The Bandingkan page: the page header, then two white profile cards side by side on desktop, stacked on mobile; then a card listing the changed documents (name, old stamp, new stamp, and the cause in one sentence); then both result sheets and lists side by side, each laying itself out for its own width.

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

`web/src/styles/tokens.css` holds the full set; the colour tokens and the glow are listed above. The rest:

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
  --text-3xl: clamp(2rem, 1.5rem + 1.6vw, 2.75rem);
  --leading-3xl: 1.12;
  --text-display: clamp(2.75rem, 1.4rem + 4.6vw, 5.25rem);
  --leading-display: 1.02;
  --tracking-tight: -0.035em;

  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-3: 0.75rem;
  --space-4: 1rem;
  --space-5: 1.5rem;
  --space-6: 2rem;
  --space-7: 3rem;
  --space-8: 4rem;
  --space-9: 6rem;
  --space-10: 8rem;

  --radius-stamp: 2px;
  --radius-control: 2px;
  --radius-panel: 8px;
  --radius-frame: 12px;

  --shadow-raised: 0 4px 16px rgb(23 17 14 / 0.16);
  --shadow-frame: 0 30px 80px rgb(0 0 0 / 0.45);
  --focus-ring: 2px solid var(--color-primary);

  --content-max: 1200px;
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
