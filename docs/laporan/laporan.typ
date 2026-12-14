// Laporan Final Project RSBP: LEGALIN
// Converted 1:1 from "Laporan FP RSBP - Legalin.docx". Text, run formatting,
// paragraph indents/spacing, list labels, tables, images and equations follow
// the docx exactly. The helpers below emulate Word's layout rules so the page
// looks the same:
//   - line pitch = line-spacing factor x the font's line height (hhea metrics),
//     with the text at the top of the line and the extra space below it;
//   - space between paragraphs is max(space after, space before);
//   - justified lines may shrink word spaces (smart justify);
//   - widow/orphan control is on;
//   - default tab stops every 0.5 in from the left margin;
//   - list labels are fixed text computed from the docx numbering definitions.
// The table of contents and the lists of figures/tables keep the docx entries
// and formatting; only their page numbers are computed live by Typst.
// Lines starting with "// KOMENTAR WORD" are the reviewer comments that were
// attached to the docx; they are not printed.
//
// Build: typst compile laporan.typ   (from this folder; images/ is next to it)
// Fonts: Times New Roman, Arial and Courier New must be installed, or the
// line breaks and page breaks will differ.

#set document(title: "Laporan Final Project RSBP: LEGALIN")
#set page(paper: "us-letter", margin: 1in)
#set text(font: "Arial", size: 11pt, lang: "id", hyphenate: false, ligatures: false,
  kerning: false)
#set smartquote(enabled: false)
#set par(linebreaks: "simple", spacing: 0pt, leading: 0pt)
#set block(spacing: 0pt)
#show heading: set block(above: 0pt, below: 0pt)
#show heading: it => block(height: 0pt, width: 0pt)

#let MARGIN = 72pt
#let DEFTAB = 36pt

// A tab character. stops: the paragraph's custom stops, ((pos, kind, leader), ...).
#let tab(stops: ()) = context {
  let x = here().position().x - MARGIN
  let s = stops.find(s => s.at(0) > x + 0.01pt and s.at(1) == "left")
  let p = if s != none { s.at(0) } else { (calc.floor(x / DEFTAB + 0.0001) + 1) * DEFTAB }
  h(p - x)
}
// A right-aligned tab stop with a dot leader (table of contents).
#let dotleader = box(width: 1fr, repeat[.])

// One Word paragraph.
#let P(
  l: 0pt, r: 0pt, fi: 0pt, hg: 0pt, al: "left", bf: 0pt, af: 0pt,
  pitch: 13.8pt, top: 11.26pt, sg: 13.8pt, cell: false, shade: none, sticky: false, keep: false,
  font: "Arial", size: 11pt, w: "regular", st: "normal", col: black, u: false,
  lbl: none, ljc: "left", lsuff: "tab", empty: false, hd: none,
  body,
) = {
  // The extra space of a spaced line (pitch - single) sits below the text.
  // Between lines it is leading; after the last line it is strong spacing,
  // so it may run past the page bottom like in the docx rendering. Shaded
  // paragraphs and table cells keep it inside the line box.
  let extra = pitch - sg
  let inside = cell or shade != none or extra < 0pt
  set text(font: font, size: size, weight: w, style: st, fill: col,
    top-edge: top, bottom-edge: if inside { top - pitch } else { top - sg })
  // Justified lines may shrink word spaces (Word / LibreOffice "smart
  // justify"). Typst's greedy breaker only checks natural width, so the
  // natural space is set to the minimum and justification stretches it.
  set text(spacing: if al == "both" { 75% } else { 100% })
  set par(justify: al == "both", leading: if inside { 0pt } else { extra }, spacing: 0pt,
    first-line-indent: (amount: fi, all: true), hanging-indent: hg)
  let a = if al == "center" { center } else if al == "right" { right } else { left }
  // Typst ignores the first-line indent of centred/right lines; Word does not.
  let lpad = l - hg
  if al in ("center", "right") and fi != 0pt { lpad += fi }
  let content = if empty { sym.zws } else { body }
  if u { content = underline(content) }
  if lbl != none {
    let start = l - hg
    let lab = context {
      let lw = measure(lbl).width
      if lsuff == "space" { lbl + " " }
      else if lsuff == "nothing" { lbl }
      else if ljc == "right" {
        // label ends at the number position, then a tab to the hanging indent
        h(-lw)
        box(width: lw + hg, lbl)
      } else if lw < hg - 0.01pt {
        box(width: hg, lbl)
      } else {
        let stop = (calc.floor((start + lw) / DEFTAB + 0.0001) + 1) * DEFTAB
        box(width: stop - start, lbl)
      }
    }
    content = lab + content
  }
  let inner = block(width: 100%, fill: shade, breakable: not keep, align(a, par(content)))
  // Space between two paragraphs is max(after, before), as the docx renders
  // (Typst collapses block spacing the same way); it is dropped at page breaks.
  block(width: 100%, sticky: sticky, breakable: not keep, above: bf, below: af, {
    hd
    pad(left: lpad, right: r, inner)
  })
  if not inside and extra > 0pt { v(extra) }
}

// Page break (a w:br of type page).
#let PB = pagebreak()

// Equations: Word's display equations are centred in the paragraph.
#let MATHD(body) = box(width: 100%, align(center, body))
#let MATHI(body) = body

// Live page numbers for the table of contents and lists of figures/tables.
#let hpage(i) = context {
  let hs = query(heading)
  if i < hs.len() { str(hs.at(i).location().page()) } else { "?" }
}
#let cpage(kind, i) = context {
  let ms = query(<caption-mark>).filter(m => m.value.at(0) == kind)
  if i < ms.len() { str(ms.at(i).location().page()) } else { "?" }
}
#let wrapref(..args, body) = text(..args, body)

// A floating picture anchored to a paragraph, aligned to the margin.
#let ANCHOR(dy: 0in, h: 0in, side: "left", above: 0pt, minh: 0pt, body) = block(
  width: 100%, height: above + calc.max(dy + h, minh), sticky: true,
  place(if side == "right" { right } else if side == "center" { center } else { left },
    dy: above + dy, body),
)

// Start on a new page unless the probe (+ extra) fits in the space left.
#let NEEDSPACE(ind: 0pt, extra: 0pt, probe) = context {
  let h = measure(pad(left: ind, probe), width: page.width - 2 * MARGIN).height + extra
  block(breakable: false, height: h, width: 100%)
  v(-h)
}

// Table placement: left indent from the margin.
#let TABLE(ind: 0pt, float: false, body) = {
  pad(left: ind, body)
}
// Minimum row height ("at least"), as Word's w:trHeight.
#let CELLMIN(minh, va, body) = grid(columns: (0pt, 1fr), align: (left, va), box(height: minh), body)

// ===================== isi dokumen (hasil konversi dari .docx) =====================

#P(al: "center", af: 4pt, pitch: 21.158pt, top: 14.938pt, sg: 18.398pt, font: "Times New Roman", size: 16pt, w: "bold", empty: true)[]
#P(al: "center", af: 4pt, pitch: 21.158pt, top: 14.938pt, sg: 18.398pt, font: "Times New Roman", size: 16pt, w: "bold", st: "italic")[#text(style: "normal")[#"LAPORAN ";];FINAL PROJECT]
#P(al: "center", pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold")[Rekayasa Sistem Berbasis Pengetahuan (C)]
#P(al: "center", pitch: 17.191pt, top: 12.137pt, sg: 14.949pt, font: "Times New Roman", size: 13pt, empty: true)[]
#P(al: "center", pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt)[“LEGALIN: Aplikasi Web Berbasis Pengetahuan untuk Menentukan Kewajiban Perizinan Berusaha UMKM Makanan dan Minuman”]
#P(pitch: 17.191pt, top: 12.137pt, sg: 14.949pt, font: "Times New Roman", size: 13pt, empty: true)[]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold")[Dosen Pengampu:]
#P(al: "center", af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Shintami Chusnul Hidayati, S.Kom., M.Sc., Ph.D.]
#P(al: "center", af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#linebreak();#box(image("images/image1.png", width: 2.2723in, height: 2.2723in));]
#P(af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold")[Disusun oleh:]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold", empty: true)[]
#P(fi: 99.2pt, bf: 0.35pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Acquirell Kriswanto#tab();#tab();#tab();5025241035]
#P(l: 63.2pt, fi: 36pt, bf: 0.35pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Muhammad Quthbi Danish Abqori#tab();5025241036]
#P(fi: 99.2pt, bf: 0.35pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Dimas Setiaji#tab();#tab();#tab();#tab();5025241056]
#P(fi: 99.2pt, bf: 0.35pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Isabella Sienna Sulisthio#tab();#tab();5025241199]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(al: "center", af: 8pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold")[DEPARTEMEN TEKNIK INFORMATIKA]
#P(al: "center", af: 8pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold")[FAKULTAS TEKNOLOGI ELEKTRO DAN INFORMATIKA CERDAS]
#P(al: "center", af: 8pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold")[INSTITUT TEKNOLOGI SEPULUH NOPEMBER]
#P(al: "center", af: 8pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold")[SURABAYA]
#P(al: "center", af: 8pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold")[2026]
#P(al: "center", af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", hd: [#heading(level: 1, outlined: false)[DAFTAR ISI] <_Toc247968409>])[DAFTAR ISI]
#P(bf: 12pt, af: 8pt, pitch: 2.635pt, top: 1.941pt, sg: 2.441pt, font: "Calibri", size: 2pt, col: rgb("#365F91"), empty: true)[]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968409>)[DAFTAR ISI];#dotleader;#wrapref()[#hpage(0)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968410>)[DAFTAR GAMBAR];#dotleader;#wrapref()[#hpage(1)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968411>)[DAFTAR TABEL];#dotleader;#wrapref()[#hpage(2)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968412>)[1\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968412>)[Analisis Domain Masalah];#dotleader;#wrapref()[#hpage(3)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968413>)[a.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968413>)[Latar Belakang];#dotleader;#wrapref()[#hpage(4)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968414>)[b.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968414>)[Identifikasi Masalah];#dotleader;#wrapref()[#hpage(5)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968415>)[c.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968415>)[Rumusan Masalah];#dotleader;#wrapref()[#hpage(6)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968416>)[d.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968416>)[Tujuan Pengembangan];#dotleader;#wrapref()[#hpage(7)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968417>)[e.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968417>)[Manfaat Pengembangan];#dotleader;#wrapref()[#hpage(8)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968418>)[f.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968418>)[Ruang Lingkup dan Batasan Masalah];#dotleader;#wrapref()[#hpage(9)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968419>)[2\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968419>)[Sumber Pengetahuan (];#link(<_Toc247968419>)[#text(style: "italic")[Knowledge Sources];];#link(<_Toc247968419>)[)];#dotleader;#wrapref()[#hpage(10)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968420>)[3\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968420>)[Basis Pengetahuan (];#link(<_Toc247968420>)[#text(style: "italic")[Knowledge Base];];#link(<_Toc247968420>)[)];#dotleader;#wrapref()[#hpage(11)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968421>)[4\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968421>)[Competency Questions (CQs)];#dotleader;#wrapref()[#hpage(12)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968422>)[5\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968422>)[Akuisisi Pengetahuan];#dotleader;#wrapref()[#hpage(13)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968423>)[a.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968423>)[Proses Akuisisi Pengetahuan];#dotleader;#wrapref()[#hpage(14)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968424>)[b.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968424>)[Cakupan Data KBLI dan Persyaratan Perizinan];#dotleader;#wrapref()[#hpage(15)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968425>)[c.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968425>)[Penyesuaian Kode KBLI 2020 ke KBLI 2025];#dotleader;#wrapref()[#hpage(16)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968426>)[d.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968426>)[Rekapitulasi Hasil Akuisisi Basis Pengetahuan];#dotleader;#wrapref()[#hpage(17)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968427>)[6\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968427>)[Representasi Pengetahuan dan Implementasi Penalaran];#dotleader;#wrapref()[#hpage(18)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968428>)[a.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968428>)[Pendekatan Representasi dan Skema Predikat];#dotleader;#wrapref()[#hpage(19)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968429>)[b.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968429>)[Fakta Basis Pengetahuan dan Aturan Inferensi];#dotleader;#wrapref()[#hpage(20)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968430>)[c.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968430>)[Penentuan Tiga Status, Mekanisme Penjelasan dan Perbandingan Profil];#dotleader;#wrapref()[#hpage(21)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968431>)[7\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968431>)[Implementasi Sistem Web];#dotleader;#wrapref()[#hpage(22)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968432>)[a.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968432>)[Penghubung Basis Pengetahuan dan Web];#dotleader;#wrapref()[#hpage(23)];#h(0.5pt);]
#P(l: 11pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968433>)[b.];#tab(stops: ((36pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968433>)[Tampilan Aplikasi];#dotleader;#wrapref()[#hpage(24)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968434>)[8\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968434>)[Pengujian dan Evaluasi];#dotleader;#wrapref()[#hpage(25)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968435>)[9\.];#tab(stops: ((24pt, "left", none), (467.5pt, "right", "dot"),));#link(<_Toc247968435>)[Kesimpulan];#dotleader;#wrapref()[#hpage(26)];#h(0.5pt);]
#P(af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968436>)[DAFTAR PUSTAKA];#dotleader;#wrapref()[#hpage(27)];#h(0.5pt);]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, w: "bold", empty: true)[]
#P(al: "center", af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", hd: [#heading(level: 1, outlined: false)[DAFTAR GAMBAR] <_Toc247968410>])[DAFTAR GAMBAR]
#P(pitch: 14.546pt, top: 10.318pt, sg: 12.649pt, empty: true)[]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967793>)[#text(weight: "bold")[Gambar 1.];];#link(<_Toc247967793>)[#" Alur Pemetaan Kode KBLI, Penentuan Skala Usaha, dan Tingkat Risiko";];#dotleader;#wrapref(font: "Arial")[#cpage("Gambar", 0)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967794>)[#text(weight: "bold")[Gambar 2.];];#link(<_Toc247967794>)[#" Alur Inferensi Kewajiban Perizinan dan Penentuan Status Dokumen";];#dotleader;#wrapref()[#cpage("Gambar", 1)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967795>)[#text(weight: "bold")[Gambar 3.];];#link(<_Toc247967795>)[#" Alur Penentuan Status Kewajiban untuk Satu Dokumen";];#dotleader;#wrapref()[#cpage("Gambar", 2)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967796>)[#text(weight: "bold")[Gambar 4.];];#link(<_Toc247967796>)[#" Halaman Beranda LEGALIN";];#dotleader;#wrapref()[#cpage("Gambar", 3)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967797>)[#text(weight: "bold")[Gambar 5];];#link(<_Toc247967797>)[. Langkah pertanyaan singkat pada Halaman Pemeriksaan];#dotleader;#wrapref()[#cpage("Gambar", 4)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967798>)[#text(weight: "bold")[Gambar 6.];];#link(<_Toc247967798>)[#" Ringkasan Hasil Pemeriksaan untuk Warung Makan Skala Mikro";];#dotleader;#wrapref()[#cpage("Gambar", 5)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967799>)[#text(weight: "bold")[Gambar 7.];];#link(<_Toc247967799>)[#" Tampilan Dasar Aturan untuk Dokumen NIB";];#dotleader;#wrapref()[#cpage("Gambar", 6)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247967800>)[#text(weight: "bold")[Gambar 8.];];#link(<_Toc247967800>)[#" Daftar Dokumen yang Berubah Status pada Halaman Bandingkan";];#dotleader;#wrapref()[#cpage("Gambar", 7)];#h(0.5pt);]
#P(al: "both", af: 8pt, pitch: 24.148pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", empty: true)[]
#P(al: "center", af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", hd: [#heading(level: 1, outlined: false)[DAFTAR TABEL] <_Toc247968411>])[DAFTAR TABEL]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968371>)[#text(weight: "bold")[Tabel 1.];];#link(<_Toc247968371>)[#" Dokumen Sumber Pengetahuan Sistem LEGALIN";];#dotleader;#wrapref()[#cpage("Tabel", 0)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968372>)[#text(weight: "bold")[Tabel 2.];];#link(<_Toc247968372>)[#" KBLI, Skala, Tingkat Risiko, dan PB UMKU dalam Cakupan Sistem LEGALIN";];#dotleader;#wrapref()[#cpage("Tabel", 1)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968373>)[#text(weight: "bold")[Tabel 3.];];#link(<_Toc247968373>)[#" Pemetaan Kode KBLI 2025 terhadap Kode KBLI 2020 pada Lampiran I PP Nomor 28 Tahun 2025";];#dotleader;#wrapref()[#cpage("Tabel", 2)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968374>)[#text(weight: "bold")[Tabel 4];];#link(<_Toc247968374>)[. Jumlah fakta dalam Basis Pengetahuan LEGALIN];#dotleader;#wrapref()[#cpage("Tabel", 3)];#h(0.5pt);]
#P(pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#link(<_Toc247968375>)[#text(weight: "bold")[Tabel 5.];];#link(<_Toc247968375>)[#" Predikat Fakta Domain dalam Basis Pengetahuan";];#dotleader;#wrapref()[#cpage("Tabel", 4)];#h(0.5pt);]
#P(pitch: 18.973pt, top: 10.318pt, sg: 12.649pt, empty: true)[]
#pagebreak()  // paragraf ini hanya berisi pemisah halaman
#P(l: 36pt, hg: 18pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [1\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Analisis Domain Masalah] <_Toc247968412>])[Analisis Domain Masalah]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [a.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Latar Belakang] <_Toc247968413>])[Latar Belakang]
#P(l: 72pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#tab();#"Setiap kegiatan usaha yang dijalankan di Indonesia diwajibkan memiliki Perizinan Berusaha (PB) sebagai bentuk pemenuhan legalitas usaha. Sejak tahun 2021, perizinan berusaha diselenggarakan melalui sistem ";#text(style: "italic")[#"Online Single Submission ";];(OSS) dengan menerapkan pendekatan berbasis risiko (#text(style: "italic")[risk-based approach];). Penerapan Perizinan Berusaha Berbasis Risiko (PBBR) saat ini diatur dalam Peraturan Pemerintah (PP) Nomor 28 Tahun 2025 tentang Penyelenggaraan Perizinan Berusaha Berbasis Risiko, yang mencabut keberlakuan PP Nomor 5 Tahun 2021. Melalui peraturan tersebut, dokumen perizinan yang wajib dimiliki pelaku usaha serta waktu diperbolehkannya kegiatan operasional ditentukan secara langsung oleh tingkat risiko kegiatan usaha yang dibagi ke dalam empat tingkatan, yaitu:]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [a)], ljc: "left", lsuff: "tab")[Rendah:]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [i)], ljc: "right", lsuff: "tab")[Pelaku usaha perlu memiliki NIB (Nomor Induk Berusaha).]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [ii)], ljc: "right", lsuff: "tab")[Usaha dapat mulai beroperasi setelah NIB terbit.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [b)], ljc: "left", lsuff: "tab")[Menengah Rendah:]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [i)], ljc: "right", lsuff: "tab")[Pelaku usaha perlu memiliki NIB dan Sertifikat Standar.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [ii)], ljc: "right", lsuff: "tab")[Sertifikat Standar berupa pernyataan mandiri pelaku usaha untuk memenuhi standar usaha.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [iii)], ljc: "right", lsuff: "tab")[Usaha dapat mulai beroperasi setelah NIB terbit dan pernyataan mandiri disampaikan melalui OSS.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [c)], ljc: "left", lsuff: "tab")[Menengah Tinggi:]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [i)], ljc: "right", lsuff: "tab")[Pelaku usaha perlu memiliki NIB dan Sertifikat Standar.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [ii)], ljc: "right", lsuff: "tab")[Sertifikat Standar harus diverifikasi oleh pemerintah atau pihak yang berwenang.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [iii)], ljc: "right", lsuff: "tab")[Usaha dapat mulai beroperasi setelah NIB terbit dan Sertifikat Standar terverifikasi.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [d)], ljc: "left", lsuff: "tab")[Tinggi:]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [i)], ljc: "right", lsuff: "tab")[Pelaku usaha perlu memiliki NIB dan izin.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [ii)], ljc: "right", lsuff: "tab")[Izin diterbitkan setelah persyaratan yang ditentukan dipenuhi.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [iii)], ljc: "right", lsuff: "tab")[Usaha dapat mulai beroperasi setelah NIB dan izin diterbitkan.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Dalam mekanisme PBBR, pelaku usaha tidak dapat menetapkan sendiri tingkat risiko atas aktivitas ekonominya. Tingkat risiko ditentukan berdasarkan kombinasi kode Klasifikasi Baku Lapangan Usaha Indonesia (KBLI) dan skala usaha, yaitu mikro, kecil, menengah, atau besar. Penentuan skala usaha mengacu pada kriteria dalam PP Nomor 7 Tahun 2021, yaitu modal usaha untuk pendirian atau pendaftaran kegiatan usaha dan hasil penjualan tahunan untuk pemberian kemudahan, perlindungan, dan pemberdayaan. Selain PB berdasarkan tingkat risiko, UMKM di bidang makanan dan minuman juga dapat memiliki kewajiban tambahan berupa persyaratan dasar, PB UMKU, dan sertifikasi halal. Persyaratan dasar terdiri atas Kesesuaian Kegiatan Pemanfaatan Ruang (KKPR), persetujuan lingkungan, Persetujuan Bangunan Gedung (PBG), dan Sertifikat Laik Fungsi (SLF). PB UMKU (Perizinan Berusaha untuk Menunjang Kegiatan Usaha) merupakan perizinan tambahan untuk menunjang kegiatan operasional atau komersial tertentu, misalnya Sertifikat Laik Higiene Sanitasi (SLHS), Label Higiene Sanitasi Pangan (HSP), atau Sertifikat Pemenuhan Komitmen Produksi Pangan Olahan Industri Rumah Tangga (SPP-IRT).]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Kompleksitas tersebut bertambah seiring dengan perubahan regulasi. Pembaruan KBLI 2025 melalui Peraturan BPS Nomor 7 Tahun 2025 mengubah pengelompokan sejumlah kegiatan usaha, termasuk penyediaan makanan. Kegiatan yang sebelumnya terbagi dalam beberapa kode, seperti restoran, #box[warung/rumah]; makan, dan penyediaan makanan keliling, dikelompokkan ulang menjadi kode 56101 untuk penyediaan makanan di bangunan tetap dan 56102 untuk bangunan tidak tetap. Di sisi lain, Lampiran I PP Nomor 28 Tahun 2025 masih menggunakan kode KBLI 2020 sehingga kode yang sama dapat memiliki arti berbeda. Selain itu, PP Nomor 42 Tahun 2024 menetapkan bahwa masa penahapan kewajiban bersertifikat halal untuk produk makanan dan minuman berakhir pada 17 Oktober 2024 bagi usaha menengah dan besar. Bagi usaha mikro dan kecil, masa penahapan yang semula berakhir 17 Oktober 2026 diperpanjang hingga 17 Oktober 2028 melalui PP Nomor 40 Tahun 2026 yang ditetapkan pada 14 Oktober 2026. Khusus produk jasa untuk makanan dan minuman, seperti layanan restoran dan jasa boga, PP tersebut menetapkan bahwa kewajiban bersertifikat halal baru dimulai pada 18 Oktober 2028. Perubahan tersebut, ditambah dengan berlakunya PP Nomor 28 Tahun 2025, menuntut pelaku usaha untuk memastikan bahwa informasi perizinan yang digunakan telah sesuai dengan ketentuan terbaru.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Untuk mengetahui kewajiban perizinannya, pelaku usaha harus menelusuri berbagai ketentuan, mulai dari penentuan KBLI dan skala usaha hingga pemeriksaan tingkat risiko, persyaratan dasar, dan PB UMKU. Proses tersebut rawan kesalahan, terutama apabila informasi usaha yang digunakan keliru. OSS sendiri lebih berfokus pada proses pengajuan perizinan dan belum sepenuhnya menjelaskan dasar penetapan kewajiban. Layanan pencarian KBLI pun hanya membantu menemukan klasifikasi kegiatan usaha dan belum mencakup penentuan keseluruhan kewajiban perizinan.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Permasalahan juga muncul ketika informasi usaha yang dimiliki pelaku UMKM belum lengkap. Sebagai contoh, ketidaktersediaan data modal usaha dapat menghambat penentuan skala dan tingkat risiko usaha. Tanpa penanganan yang tepat, kondisi tersebut dapat menyebabkan pengguna menganggap suatu dokumen tidak wajib dipenuhi, padahal kewajibannya belum dapat dipastikan. Untuk menjawab permasalahan tersebut, dikembangkan LEGALIN (Layanan Evaluasi Golongan Aturan Legalitas Izin Niaga), yaitu sistem berbasis pengetahuan (#text(style: "italic")[Knowledge-Based System];) yang dirancang untuk menentukan kewajiban perizinan UMKM makanan dan minuman berdasarkan aturan yang berlaku. Sistem ini juga dirancang untuk memberikan penjelasan berupa dasar aturan dan membedakan tiga status kewajiban, yaitu:]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\)], ljc: "left", lsuff: "tab")[Wajib, yaitu dokumen harus dimiliki oleh pelaku usaha karena terdapat aturan yang mewajibkannya. Sistem akan menampilkan aturan dan pasal yang menjadi dasar kewajiban tersebut.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\)], ljc: "left", lsuff: "tab")[Tidak Wajib, yaitu dokumen tidak perlu dimiliki karena seluruh informasi yang dibutuhkan sudah tersedia dan tidak ada aturan yang mewajibkannya.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\)], ljc: "left", lsuff: "tab")[Belum Dapat Ditentukan (Data Belum Tersedia), yaitu sistem belum dapat menentukan apakah dokumen wajib dimiliki karena masih ada informasi yang belum diisi, seperti modal usaha atau status izin gedung bersama. Sistem akan menunjukkan informasi apa saja yang perlu dilengkapi.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [b.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Identifikasi Masalah] <_Toc247968414>])[Identifikasi Masalah]
#P(l: 72pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Berdasarkan uraian pada latar belakang, terdapat empat hambatan utama dalam menentukan kewajiban perizinan UMKM makanan dan minuman:]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[Rantai aturan perizinan yang panjang dan saling bergantung. Penentuan kewajiban perizinan harus melalui beberapa tahapan, yaitu pemilihan KBLI, penentuan skala usaha dan tingkat risiko, serta pemeriksaan persyaratan dasar dan PB UMKU.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[Perubahan regulasi berlangsung cepat. Perubahan ketentuan PBBR, pembaruan KBLI 2025, dan penyesuaian jadwal kewajiban halal menyebabkan informasi perizinan yang beredar berpotensi tidak lagi sesuai dengan aturan terbaru.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[Keterbatasan penjelasan pada sistem yang tersedia. OSS dan layanan pencarian KBLI belum sepenuhnya memberikan penjelasan mengenai dasar penentuan kewajiban perizinan.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [4\.], ljc: "left", lsuff: "tab")[Data usaha yang belum lengkap. Informasi detail usaha yang belum tersedia, seperti modal usaha atau status izin gedung bersama, dapat menghambat penentuan kewajiban perizinan dan berisiko disalahartikan sebagai kondisi tidak wajib.]
#P(l: 108pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, hg: 18pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [c.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Rumusan Masalah] <_Toc247968415>])[Rumusan Masalah]
#P(l: 72pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Berdasarkan permasalahan di atas, rumusan masalah dalam proyek ini adalah sebagai berikut.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[Bagaimana memodelkan KBLI, skala usaha, tingkat risiko, jenis perizinan, persyaratan dasar, PB UMKU, dan jadwal kewajiban halal dari PP Nomor 28 Tahun 2025 serta regulasi terkait ke dalam representasi logika formal?]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[Bagaimana merancang mekanisme inferensi untuk menentukan kewajiban perizinan berdasarkan profil usaha serta memberikan penjelasan mengenai aturan yang mendasari hasilnya?]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[Bagaimana membedakan status kewajiban Wajib, Tidak Wajib, dan Belum Dapat Ditentukan?]
#P(l: 72pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[#tab();]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [d.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Tujuan Pengembangan] <_Toc247968416>])[Tujuan Pengembangan]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Tujuan pengembangan LEGALIN adalah membangun sistem berbasis pengetahuan yang dapat membantu menentukan kewajiban perizinan berusaha bagi UMKM makanan dan minuman berdasarkan ketentuan dalam PP Nomor 28 Tahun 2025 dan regulasi terkait lainnya. Tujuan tersebut dicapai dengan merepresentasikan aturan perizinan berusaha UMKM sebagai pengetahuan formal, mengembangkan mekanisme penalaran berbasis pengetahuan, serta menyajikan kesimpulan yang dapat dijelaskan berdasarkan aturan dan sumber regulasi yang berlaku.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, hg: 18pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [e.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Manfaat Pengembangan] <_Toc247968417>])[Manfaat Pengembangan]
#P(l: 72pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#tab();Pengembangan sistem LEGALIN diharapkan memberikan manfaat sebagai berikut.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[Membantu pelaku UMKM memahami kewajiban perizinan usaha makanan dan minuman, termasuk dokumen yang perlu dimiliki beserta aturan yang mendasarinya, sebelum mengajukan perizinan melalui OSS.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[Membantu pelaku UMKM mengurangi kesalahan dalam menentukan kewajiban perizinan dengan menunjukkan data yang belum tersedia serta menyesuaikan hasil dengan perubahan ketentuan regulasi.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[Menjadi contoh penerapan sistem berbasis pengetahuan untuk menyelesaikan permasalahan di bidang regulasi perizinan berusaha.]
#P(l: 108pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, hg: 18pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [f.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Ruang Lingkup dan Batasan Masalah] <_Toc247968418>])[Ruang Lingkup dan Batasan Masalah]
#P(l: 72pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#tab();Agar pengembangan sistem LEGALIN tetap terarah dan terukur, proyek akhir ini menetapkan ruang lingkup dan batasan masalah sebagai berikut.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[Sistem LEGALIN hanya mencakup perizinan berusaha untuk UMKM di bidang penyediaan makanan dan minuman (kelompok KBLI 56 pada sektor pariwisata) serta beberapa industri pangan olahan pada sektor perindustrian, seperti industri roti dan kue. Kegiatan yang berkaitan dengan minuman beralkohol, seperti bar dan kelab malam, serta perizinan untuk bidang usaha lainnya tidak dibahas dalam sistem ini.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[Pemodelan persyaratan dasar KKPR hanya mencakup penentuan apakah persyaratan tersebut wajib dipenuhi oleh suatu usaha. Sistem tidak memeriksa kesesuaian lokasi usaha terhadap rencana tata ruang daerah sehingga hasil penentuan KKPR tetap memerlukan verifikasi oleh pihak berwenang di daerah.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[Sistem LEGALIN dikembangkan sebagai alat bantu untuk memahami dan menentukan kewajiban perizinan berusaha, bukan sebagai pengganti layanan OSS maupun konsultasi resmi dengan Dinas Penanaman Modal dan Pelayanan Terpadu Satu Pintu (DPMPTSP) setempat.]
#P(l: 108pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [2\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Sumber Pengetahuan (Knowledge Sources)] <_Toc247968419>])[Sumber Pengetahuan (#text(style: "italic")[Knowledge Sources];)]
#P(l: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#tab();Fakta dan aturan dalam basis pengetahuan sistem LEGALIN bersumber dari dokumen regulasi resmi yang menjadi acuan penyelenggaraan perizinan berusaha di Indonesia. Setiap aturan dalam sistem dilengkapi informasi sumbernya, seperti nama dokumen, nomor pasal, atau bagian lampiran yang menjadi dasar aturan tersebut. Dengan demikian, pengguna dapat mengetahui dasar regulasi dari setiap hasil penalaran sistem. Dokumen yang menjadi sumber pengetahuan sistem LEGALIN disajikan pada tabel berikut.]
#P(l: 36pt, al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247968371>#text(weight: "bold")[#"Tabel ";];#metadata(("Tabel", 0))<caption-mark>#text(weight: "bold")[1.];#" Dokumen Sumber Pengetahuan Sistem LEGALIN";]
#NEEDSPACE(ind: 27pt, extra: 14.546pt)[#table(columns: (24pt, 122.25pt, 148.5pt, 145.5pt), stroke: none, inset: 0pt, align: left + top,
  table.header(repeat: true,
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[No]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Dokumen Sumber]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Informasi yang Diambil]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Peran dalam Sistem]
]
  ],
  ),
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[1]
  ],
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP Nomor 28 Tahun 2025 tentang Penyelenggaraan Perizinan Berusaha Berbasis Risiko]
  ],
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Empat tingkat risiko dan jenis PB untuk setiap tingkat (Pasal 128 dan Pasal 130 sampai 133), persyaratan dasar berupa KKPR, persetujuan lingkungan, PBG, dan SLF (Pasal 12), tingkat risiko dan PB UMKU per KBLI dan skala usaha (Lampiran I), serta persyaratan PB UMKU seperti SLHS dan SPP-IRT (Lampiran II).]
  ],
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menjadi acuan utama dalam menentukan tingkat risiko usaha, jenis dokumen PB wajib, status operasional usaha, persyaratan dasar, dan kewajiban PB UMKU.]
  ],
)]
#TABLE(ind: 27pt, float: true)[#table(columns: (24pt, 122.25pt, 148.5pt, 145.5pt), stroke: none, inset: 0pt, align: left + top,
  table.header(repeat: true,
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[No]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Dokumen Sumber]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Informasi yang Diambil]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 2.25pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 1.125pt, right: 0pt))[
#CELLMIN(16.375pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Peran dalam Sistem]
]
  ],
  ),
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[1]
  ],
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP Nomor 28 Tahun 2025 tentang Penyelenggaraan Perizinan Berusaha Berbasis Risiko]
  ],
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Empat tingkat risiko dan jenis PB untuk setiap tingkat (Pasal 128 dan Pasal 130 sampai 133), persyaratan dasar berupa KKPR, persetujuan lingkungan, PBG, dan SLF (Pasal 12), tingkat risiko dan PB UMKU per KBLI dan skala usaha (Lampiran I), serta persyaratan PB UMKU seperti SLHS dan SPP-IRT (Lampiran II).]
  ],
  table.cell(align: horizon, stroke: (top: 2.25pt + rgb("#000000")), inset: (top: 1.125pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menjadi acuan utama dalam menentukan tingkat risiko usaha, jenis dokumen PB wajib, status operasional usaha, persyaratan dasar, dan kewajiban PB UMKU.]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[2]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP Nomor 7 Tahun 2021 tentang Kemudahan, Pelindungan, dan Pemberdayaan Koperasi dan Usaha Mikro, Kecil, dan Menengah]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Batas modal usaha (tidak termasuk tanah dan bangunan) dan batas hasil penjualan tahunan untuk menentukan skala usaha mikro, kecil, menengah, dan besar.]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menjadi dasar aturan klasifikasi skala usaha dari profil finansial pengguna sebelum menentukan tingkat risiko dan jadwal kewajiban halal.]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[3]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Peraturan BPS Nomor 7 Tahun 2025 tentang Klasifikasi Baku Lapangan Usaha Indonesia (KBLI 2025)]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kode, judul, dan uraian cakupan kegiatan penyediaan makanan dan minuman serta industri pangan olahan pada KBLI 2025.]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menjadi acuan kode dan judul KBLI 2025 yang dipilih pengguna. Pemetaan kode tersebut ke kode KBLI 2020 pada Lampiran I PP Nomor 28 Tahun 2025 mengikuti tabel konversi BPS (dokumen nomor 6).]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[4]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP Nomor 42 Tahun 2024 tentang Penyelenggaraan Bidang Jaminan Produk Halal sebagaimana diubah dengan PP Nomor 40 Tahun 2026]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Masa penahapan wajib bersertifikat halal untuk produk makanan dan minuman (Pasal 160) berakhir 17 Oktober 2024 bagi usaha menengah dan besar, serta 17 Oktober 2028 bagi usaha mikro dan kecil setelah perubahan melalui PP Nomor 40 Tahun 2026. Untuk produk jasa makanan dan minuman, kewajiban dimulai 18 Oktober 2028 (Pasal 160 ayat (1a)).]
  ],
  table.cell(align: horizon, inset: (top: 0pt, left: 0pt, bottom: 0pt, right: 0pt))[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menjadi acuan penalaran temporal untuk menentukan apakah suatu produk usaha sudah wajib bersertifikat halal pada tanggal pemeriksaan tertentu.]
  ],
  table.cell(align: horizon, stroke: (bottom: 1pt + rgb("#000000")), inset: (top: 0pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17.5pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[5]
]
  ],
  table.cell(align: horizon, stroke: (bottom: 1pt + rgb("#000000")), inset: (top: 0pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17.5pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Peraturan BPOM Nomor 4 Tahun 2024 tentang Pedoman Penerbitan Sertifikat Pemenuhan Komitmen Produksi Pangan Olahan Industri Rumah Tangga (mencabut Peraturan BPOM Nomor 22 Tahun 2018)]
]
  ],
  table.cell(align: horizon, stroke: (bottom: 1pt + rgb("#000000")), inset: (top: 0pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17.5pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Ketentuan penerbitan SPP-IRT (Sertifikat Pemenuhan Komitmen Produksi Pangan Olahan Industri Rumah Tangga) bagi pangan olahan yang diproduksi oleh industri rumah tangga.]
]
  ],
  table.cell(align: horizon, stroke: (bottom: 1pt + rgb("#000000")), inset: (top: 0pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17.5pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menjadi dasar penentuan kewajiban SPP-IRT (PB UMKU) bagi pangan olahan yang diproduksi oleh industri rumah tangga, yaitu KBLI 10710 skala kecil dan menengah.]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 1pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[6]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 1pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Tabel Konversi KBLI 2020–2025 (Badan Pusat Statistik, April 2026)]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 1pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Hubungan setiap kode KBLI 2025 dengan kode KBLI 2020, termasuk kode KBLI 2025 yang mencakup beberapa kode KBLI 2020, seperti 56101 dan 56102.]
]
  ],
  table.cell(align: horizon, stroke: (top: 1pt + rgb("#000000"), bottom: 1pt + rgb("#000000")), inset: (top: 0.5pt, left: 0pt, bottom: 0.5pt, right: 0pt))[
#CELLMIN(17pt, horizon)[
#P(l: 4.5pt, r: 4.5pt, al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#"Menjadi dasar pemetaan kode KBLI 2025 yang dipilih pengguna ke kode KBLI 2020 pada Lampiran I PP Nomor 28 Tahun 2025 (predikat ";#text(font: "Courier New", size: 10pt)[#box[konversi\_kbli/3];];).]
]
  ],
)]
#P(pitch: 14.546pt, top: 10.318pt, sg: 12.649pt, empty: true)[]
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [3\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Basis Pengetahuan (Knowledge Base)] <_Toc247968420>])[Basis Pengetahuan (#text(style: "italic")[Knowledge Base];)]
#P(l: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#tab();Basis pengetahuan sistem LEGALIN menyimpan informasi mengenai kode KBLI, klasifikasi skala usaha, tingkat risiko, jenis perizinan, persyaratan dasar, perizinan pendukung, dan ketentuan sertifikasi halal. Selain itu, basis pengetahuan juga menyimpan hubungan antarkonsep dan sumber regulasi yang menjadi dasar setiap aturan. Secara umum, fakta dan informasi yang dimasukkan ke dalam basis pengetahuan adalah sebagai berikut.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\)], ljc: "left", lsuff: "tab")[Kode KBLI, berisi kode dan judul KBLI kegiatan penyediaan makanan dan minuman serta industri pangan olahan sebagaimana tercantum dalam Lampiran I PP Nomor 28 Tahun 2025. Karena lampiran tersebut masih menggunakan kode KBLI 2020, basis pengetahuan juga menyimpan pemetaan dari kode KBLI 2025 ke kode yang digunakan pada lampiran.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\)], ljc: "left", lsuff: "tab")[Klasifikasi skala usaha, berisi kriteria dan batasan skala usaha mikro, kecil, menengah, dan besar berdasarkan modal usaha serta hasil penjualan tahunan sesuai PP Nomor 7 Tahun 2021.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\)], ljc: "left", lsuff: "tab")[Tingkat risiko usaha, berisi informasi tingkat risiko usaha berdasarkan kombinasi kode KBLI dan skala usaha sesuai PP Nomor 28 Tahun 2025.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [4\)], ljc: "left", lsuff: "tab")[Perizinan Berusaha, yaitu jenis dokumen perizinan yang diperlukan berdasarkan tingkat risiko usaha, termasuk ketentuan kapan usaha tersebut dapat mulai beroperasi.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [5\)], ljc: "left", lsuff: "tab")[Persyaratan dasar dan perizinan pendukung, berisi informasi mengenai kewajiban persyaratan dasar (KKPR, persetujuan lingkungan, PBG, dan SLF) dan PB UMKU (SLHS, Label HSP, dan SPP-IRT) beserta kondisi yang menyebabkan kewajiban tersebut berlaku.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [6\)], ljc: "left", lsuff: "tab")[Ketentuan sertifikasi halal, berisi informasi mengenai jadwal pemberlakuan kewajiban sertifikasi halal berdasarkan kelompok skala usaha.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [7\)], ljc: "left", lsuff: "tab")[Sumber regulasi, berisi informasi mengenai dokumen, pasal, dan bagian lampiran yang menjadi dasar setiap fakta dan aturan dalam basis pengetahuan.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [8\)], ljc: "left", lsuff: "tab")[Data profil usaha pengguna, yang digunakan sebagai kasus uji untuk memeriksa kemampuan sistem LEGALIN dalam menentukan kewajiban perizinan berdasarkan kondisi usaha.]
#P(l: 72pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [4\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Competency Questions (CQs)] <_Toc247968421>])[Competency Questions (CQs)]
#P(l: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#tab();#"Untuk memastikan bahwa basis pengetahuan sistem LEGALIN dapat menjawab berbagai kebutuhan informasi terkait perizinan berusaha UMKM makanan dan minuman, disusun sejumlah ";#text(style: "italic")[#"competency questions ";];untuk mengukur kemampuan sistem sebagai berikut.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[Dengan modal usaha atau hasil penjualan tahunan yang diberikan pengguna, usaha tersebut termasuk skala apa (mikro, kecil, menengah, atau besar)?]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[Apa tingkat risiko suatu kegiatan usaha berdasarkan kode KBLI dan skala usahanya sesuai PP Nomor 28 Tahun 2025?]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[Dokumen perizinan berusaha apa saja yang perlu dimiliki suatu usaha berdasarkan tingkat risikonya, dan kapan usaha tersebut diperbolehkan mulai beroperasi?]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [4\.], ljc: "left", lsuff: "tab")[Apabila suatu usaha menjalankan beberapa kegiatan sekaligus, bagaimana sistem menentukan dan menggabungkan seluruh kewajiban perizinan dari setiap kegiatan tersebut?]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [5\.], ljc: "left", lsuff: "tab")[Apakah suatu usaha perlu memenuhi persyaratan dasar dan memiliki perizinan pendukung, seperti KKPR, persetujuan lingkungan, PBG dan SLF, SLHS, Label Higiene Sanitasi Pangan, atau SPP-IRT?]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [6\.], ljc: "left", lsuff: "tab")[Apakah suatu usaha sudah wajib memiliki sertifikat halal pada suatu tanggal tertentu berdasarkan regulasi yang berlaku?]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [7\.], ljc: "left", lsuff: "tab")[Bagaimana LEGALIN mengonversi kode KBLI 2025 yang dimasukkan pengguna ke kode KBLI 2020 pada Lampiran I PP Nomor 28 Tahun 2025, serta menentukan informasi tambahan yang diperlukan ketika satu kode KBLI 2025 memiliki beberapa kemungkinan pemetaan kode KBLI 2020?]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [8\.], ljc: "left", lsuff: "tab")[Bagaimana sistem dapat membedakan kewajiban yang memang tidak berlaku bagi suatu usaha dengan kewajiban yang belum dapat ditentukan karena informasi usaha belum lengkap, serta informasi tambahan apa saja yang perlu dilengkapi?]
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [5\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Akuisisi Pengetahuan] <_Toc247968422>])[Akuisisi Pengetahuan]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Pengetahuan yang digunakan dalam LEGALIN diperoleh secara langsung dari dokumen regulasi resmi yang diunduh melalui JDIH BPK (peraturan.bpk.go.id), JDIH BPJPH (jdih.halal.go.id), situs BPS (bps.go.id), dan peraturan.go.id. ";]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [a.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Proses Akuisisi Pengetahuan] <_Toc247968423>])[Proses Akuisisi Pengetahuan]
#P(l: 54pt, fi: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Dokumen regulasi tersebut kemudian diproses melalui beberapa tahapan untuk memperoleh informasi yang relevan dengan kebutuhan basis pengetahuan LEGALIN. Adapun tahapan yang dilakukan adalah sebagai berikut.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[Dokumen regulasi dalam format PDF terlebih dahulu dikonversi menjadi teks. Selanjutnya, bagian yang relevan diidentifikasi melalui pencarian kata kunci, seperti kode KBLI dan nomor pasal.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[Pasal maupun bagian lampiran yang berkaitan dengan kebutuhan sistem diperiksa, kemudian informasi yang diperoleh direpresentasikan sebagai fakta Prolog.]
#P(l: 72pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[Setiap fakta dilengkapi dengan ID sumber (source ID) sebagai penanda asal informasi. Sebagai contoh, lamp\_IL\_14 merujuk pada Lampiran I.L Nomor 14 PP Nomor 28 Tahun 2025. Seluruh ID tersebut didokumentasikan dalam register sumber (#text(font: "Courier New", size: 10pt)[sources.csv];) yang memuat URL dokumen, tanggal akses, serta catatan hasil verifikasi.]
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [b.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Cakupan Data KBLI dan Persyaratan Perizinan] <_Toc247968424>])[Cakupan Data KBLI dan Persyaratan Perizinan]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Salah satu sumber utama pengetahuan perizinan dalam LEGALIN adalah Lampiran I PP Nomor 28 Tahun 2025, yang memuat ketentuan perizinan berusaha berdasarkan sektor dan kegiatan usaha. Cakupan LEGALIN meliputi kegiatan penyediaan makanan dan minuman pada Lampiran I.L sektor pariwisata serta kegiatan industri pangan olahan pada Lampiran I.F sektor perindustrian. Data KBLI beserta skala usaha, tingkat risiko, dan PB UMKU yang digunakan sebagai dasar penentuan kewajiban perizinan ditunjukkan pada Tabel 2. ";]
#P(l: 36pt, fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247968372>#text(weight: "bold")[#"Tabel ";];#metadata(("Tabel", 1))<caption-mark>#text(weight: "bold")[2.];#" KBLI, Skala, Tingkat Risiko, dan PB UMKU dalam Cakupan Sistem LEGALIN";]
#TABLE(ind: 63.5pt, float: false)[#table(columns: (42.55pt, 92.1pt, 63.8pt, 63.8pt, 81.5pt, 67.35pt), stroke: none, inset: 0pt, align: left + top,
  table.header(repeat: true,
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[KBLI]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Judul]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Skala usaha]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Tingkat risiko]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[PB UMKU]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Lampiran]
]
  ],
  ),
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56101]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Restoran]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[SLHS, Sertifikasi NKV]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 13]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kecil, Menengah, Besar]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Tinggi]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[SLHS, SKPL, Sertifikasi NKV]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56102]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#box[Warung/Rumah]; Makan]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro, Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 14]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56103]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kedai Makanan]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 15]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[SLHS]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56104]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Penyediaan Makanan #box[Keliling/Tempat]; Tidak Tetap]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro, Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 16]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56109]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Restoran dan Penyediaan Makanan Keliling Lainnya]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro, Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 17]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56210]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#"Jasa Boga untuk Suatu ";#text(style: "italic")[Event];#" Tertentu";]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro, Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 18]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah, Besar]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Tinggi]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[SLHS]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56290]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Penyediaan Jasa Boga Periode Tertentu]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro, Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 19]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah, Besar]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Tinggi]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[SLHS]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56303]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Rumah #box[Minum/Kafe];]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP, SKPL]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 22]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kecil, Menengah, Besar]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[SLHS, SKPL]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56304]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kedai Minuman]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro, Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 23]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56306]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Penyediaan Minuman #box[Keliling/Tempat]; Tidak Tetap]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Mikro, Kecil]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[HSP]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.L No. 24]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10710]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Industri Produk Roti dan Kue]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kecil, Menengah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[SPP-IRT dan PB UMKU pangan olahan]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.F No. 57]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Besar]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Tinggi]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU pangan olahan]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10750]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Industri Makanan dan Masakan Olahan]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kecil, Menengah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU pangan olahan]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.F No. 68]
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Besar]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Tinggi]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU pangan olahan]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10792]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Industri Kue Basah]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kecil, Menengah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU pangan olahan]
]
  ],
  table.cell(rowspan: 2, align: horizon, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[I.F No. 78]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[#" ";]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Besar]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Menengah Rendah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU pangan olahan]
]
  ],
)]
#P(af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#" ";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Berdasarkan data pada Tabel 2, terdapat beberapa karakteristik cakupan KBLI yang diterapkan dalam pemodelan basis pengetahuan LEGALIN. Pertama, beberapa KBLI hanya mencakup skala usaha tertentu. Sebagai contoh, KBLI 56102 #box[(Warung/Rumah]; Makan) hanya mencantumkan skala mikro dan kecil. Kedua, KBLI pada sektor perindustrian hanya mencakup skala kecil, menengah, dan besar sehingga kombinasi dengan skala usaha mikro tidak tersedia dalam Lampiran I. LEGALIN tidak memperkirakan tingkat risiko untuk kombinasi yang tidak tercantum tersebut. Oleh karena itu, kewajiban perizinan yang penentuannya bergantung pada tingkat risiko diberi status Belum Dapat Ditentukan, disertai alasan bahwa kombinasi KBLI dan skala usaha tidak ditemukan dalam Lampiran I. Pengguna juga diminta memeriksa kembali KBLI yang dipilih.]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Selain itu, beberapa PB UMKU hanya diwajibkan apabila persyaratan tertentu terpenuhi. Sebagai contoh, SKPL (Surat Keterangan Penjualan Langsung Minuman Beralkohol) hanya relevan bagi usaha yang menjual minuman beralkohol, sedangkan SPP-IRT (Sertifikat Pemenuhan Komitmen Produksi Pangan Olahan Industri Rumah Tangga) berlaku untuk pangan olahan yang diproduksi oleh industri rumah tangga. Penentuan kedua PB UMKU tersebut mengacu pada parameter dalam Lampiran II PP Nomor 28 Tahun 2025.]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [c.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Penyesuaian Kode KBLI 2020 ke KBLI 2025] <_Toc247968425>])[Penyesuaian Kode KBLI 2020 ke KBLI 2025]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Lampiran I PP Nomor 28 Tahun 2025 masih menggunakan kode KBLI 2020, sedangkan Peraturan BPS Nomor 7 Tahun 2025 telah menetapkan KBLI 2025 dengan perubahan pada pengelompokan kegiatan usaha. Salah satu perubahan terdapat pada subgolongan 5610 yang dalam KBLI 2025 dikelompokkan ulang menjadi dua kode, yaitu 56101 (Aktivitas Penyediaan Makanan di Bangunan Tetap), yang mencakup restoran, rumah makan, dan kantin, serta 56102 (Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap), yang mencakup warung tenda, gerobak dorong, ";#text(style: "italic")[food truck];, dan stan makanan. Perubahan ini menyebabkan perbedaan arti kode 56102 antara kedua versi KBLI, yaitu #box[Warung/Rumah]; Makan pada KBLI 2020 dan Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap pada KBLI 2025.]
#P(l: 72pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247968373>#text(weight: "bold")[#"Tabel ";];#metadata(("Tabel", 2))<caption-mark>#text(weight: "bold")[3.];#" Pemetaan Kode KBLI 2025 terhadap Kode KBLI 2020 pada Lampiran I PP Nomor 28 Tahun 2025";]
#TABLE(ind: 67.5pt, float: false)[#table(columns: (49.5pt, 144.95pt, 141.75pt, 68.8pt), stroke: none, inset: 0pt, align: left + top,
  table.header(repeat: true,
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[KBLI 2025]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Judul KBLI 2025]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Kode pada Lampiran I (KBLI 2020)]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.625pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Pola Perubahan]
]
  ],
  ),
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56101]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Aktivitas Penyediaan Makanan di Bangunan Tetap]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56101 Restoran; 56102 #box[Warung/Rumah]; Makan; 56109 Restoran dan Penyediaan Makanan Keliling lainnya]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[pecah]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(38.6875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56102]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(38.6875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(38.6875pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56103 Kedai Makanan; 56104 Penyediaan Makanan #box[Keliling/Tempat]; Tidak Tetap; 56109 Restoran dan Penyediaan Makanan Keliling lainnya]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(38.6875pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[pecah]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56210]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Aktivitas Jasa Boga untuk Acara Tertentu]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56210]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56290]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Aktivitas Penyediaan Jasa Boga Lainnya]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56290]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56303]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Aktivitas Rumah #box[Minum/Kafe];]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56303]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56304]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Aktivitas Kedai Minuman]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56304]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56306]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Aktivitas Penyediaan Minuman #box[Keliling/Tempat]; Tidak Tetap]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[56306]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(37.9375pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10710]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Industri Produk Bakeri]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10710 Industri Produk Roti dan Kue]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10750]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Industri Makanan dan Masakan Olahan]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10750]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10792]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Industri Kue Basah]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[10792]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "center", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[satu\_satu]
]
  ],
)]
#P(af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#" ";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Peraturan BPS Nomor 7 Tahun 2025 tidak memuat tabel konversi kode KBLI. Oleh karena itu, pemetaan pada Tabel 3 mengacu pada Tabel Konversi KBLI 2020–2025 yang dirilis BPS pada April 2026. Berdasarkan tabel tersebut, kode 56101 dan 56102 pada KBLI 2025 masing-masing mencakup beberapa kode dari KBLI 2020. Salah satunya adalah kode 56109 (Restoran dan Penyediaan Makanan Keliling Lainnya) pada KBLI 2020 yang tercantum dalam pemetaan kedua kode tersebut. LEGALIN juga tetap mengenali kode KBLI 2020, seperti 56103 (Kedai Makanan), untuk mengakomodasi pengguna yang masih menggunakan klasifikasi sebelumnya. Hal ini sejalan dengan Pasal 5 Peraturan BPS Nomor 7 Tahun 2025 yang memberikan batas waktu penyesuaian KBLI paling lambat enam bulan sejak peraturan diundangkan. Dengan demikian, LEGALIN menerapkan pendekatan ganda, yaitu menggunakan KBLI 2020 sebagai acuan ketentuan perizinan dalam Lampiran I PP Nomor 28 Tahun 2025 dan KBLI 2025 untuk mengakomodasi klasifikasi kegiatan usaha terbaru.]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [d.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Rekapitulasi Hasil Akuisisi Basis Pengetahuan] <_Toc247968426>])[Rekapitulasi Hasil Akuisisi Basis Pengetahuan]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Seluruh fakta yang telah disusun kemudian diverifikasi berdasarkan register sumber (#text(font: "Courier New", size: 10pt)[sources.csv];) untuk memastikan setiap fakta memiliki rujukan regulasi yang sesuai. Dari proses tersebut, diperoleh 151 fakta regulasi yang dikelompokkan berdasarkan jenis pengetahuan dan sumbernya, sebagaimana ditunjukkan pada Tabel 4. Jumlah ini tidak mencakup empat fakta #text(font: "Courier New", size: 10pt)[#box[mulai\_operasi/2];]; (PP 28/2025 Pasal 130 sampai 133), yang hanya dipakai untuk menampilkan kapan usaha boleh mulai beroperasi, serta fakta pendukung #text(font: "Courier New", size: 10pt)[#box[butuh\_info/2];]; dan #text(font: "Courier New", size: 10pt)[#box[sumber/3];];.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 36pt, fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247968374>#text(weight: "bold")[#"Tabel ";];#metadata(("Tabel", 3))<caption-mark>#text(weight: "bold")[4];. Jumlah fakta dalam Basis Pengetahuan LEGALIN]
#TABLE(ind: 70.65pt, float: false)[#table(columns: (191.35pt, 156.8pt, 48.7pt), stroke: none, inset: 0pt, align: left + top,
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, horizon)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Kelompok Fakta]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, horizon)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Sumber]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, horizon)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Jumlah]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(44.85pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[KBLI dalam cakupan sistem (13 kode pada Lampiran I dan 10 kode KBLI 2025)]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(44.85pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Lampiran I.L dan I.F, Peraturan BPS #box[7/2025];]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(44.85pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[23]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(18.9pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Tingkat risiko per KBLI dan skala (risiko\_kbli)]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(18.9pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Lampiran I.L dan I.F]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(18.9pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[37]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU per KBLI dan skala (pb\_umku), di luar yang bersyarat]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Lampiran I.L dan I.F]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[41]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU bersyarat (SKPL, SPP-IRT)]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Lampiran I dan II]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[6]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Pemetaan KBLI 2025 ke kode pada Lampiran I (konversi\_kbli)]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Tabel Konversi KBLI 2020-2025 (BPS, 2026)]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[14]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Ambang skala usaha]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[7/2021]; Pasal 35]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[8]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Dokumen PB per tingkat risiko (izin\_risiko)]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Pasal 130 sampai 133]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(25.75pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[7]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Persyaratan dasar]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Pasal 12]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[4]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Jadwal halal]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[42/2024]; Pasal 160 sebagaimana diubah dengan PP #box[40/2026];]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[4]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Jadwal halal produk jasa dan kelompok jasa (jadwal\_halal\_jasa, kelompok\_jasa)]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[42/2024]; Pasal 160 ayat (1a) sebagaimana diubah dengan PP #box[40/2026;]; PP #box[28/2025]; Pasal 13]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(13pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[7]
]
  ],
  table.cell(colspan: 2, align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(11pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Total]
]
  ],
  table.cell(align: top, stroke: (top: 0.5pt + rgb("#000000"), left: 0.5pt + rgb("#000000"), bottom: 0.5pt + rgb("#000000"), right: 0.5pt + rgb("#000000")), inset: (top: 3.25pt, left: 5pt, bottom: 3.25pt, right: 5pt))[
#CELLMIN(11pt, top)[
#P(al: "center", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[151]
]
  ],
)]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [6\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Representasi Pengetahuan dan Implementasi Penalaran] <_Toc247968427>])[Representasi Pengetahuan dan Implementasi Penalaran]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Pengetahuan regulasi hasil akuisisi pada Bab 5 direpresentasikan ke dalam fakta dan aturan SWI-Prolog sebagai dasar penalaran sistem LEGALIN. Representasi tersebut mencakup skema predikat, aturan inferensi kewajiban perizinan, penentuan tiga status, mekanisme penjelasan, dan perbandingan profil usaha.]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [a.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Pendekatan Representasi dan Skema Predikat] <_Toc247968428>])[Pendekatan Representasi dan Skema Predikat]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Pengetahuan dalam LEGALIN disusun menggunakan fakta dan aturan logika dalam SWI-Prolog. Pendekatan ini dipilih karena ketentuan perizinan berusaha pada dasarnya menghubungkan kondisi profil usaha tertentu dengan kewajiban dokumen yang harus dipenuhi, sekaligus menuntut agar setiap kesimpulan dapat ditelusuri kembali ke pasal atau lampiran regulasi yang menjadi dasarnya.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Secara struktur berkas, basis pengetahuan memisahkan data domain statis dari data kasus pengguna:]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[#"Fakta domain statis disimpan pada direktori ";#text(font: "Courier New", size: 10pt)[#box[kb/domain\/\*.pl];];#text(size: 10pt)[#" ";];#"dan ";#text(font: "Courier New", size: 10pt)[#box[kb/sources.pl];];#", dengan validasi nilai sah setiap kategori (seperti versi KBLI, skala, tingkat risiko, dan kelompok kegiatan) melalui predikat ";#text(font: "Courier New", size: 10pt)[#box[allowed/2];];#text(size: 10pt)[#" ";];#"pada ";#text(font: "Courier New", size: 10pt)[#box[kb/schema.pl];];.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[Fakta kasus pengguna dikelola secara dinamis (#text(font: "Courier New", size: 10pt)[thread\_local];#") pada ";#text(font: "Courier New", size: 10pt)[#box[kb/case.pl];];#text(size: 10pt)[#" ";];agar setiap request reasoning dari pengguna terisolasi.]
#P(l: 72pt, fi: 36pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Setiap informasi dalam basis pengetahuan LEGALIN direpresentasikan menggunakan predikat yang menggambarkan fakta dan hubungan antarinformasi. Setiap predikat memiliki sejumlah argumen dengan fungsi tertentu, seperti menyimpan data KBLI, menentukan tingkat risiko, mengidentifikasi persyaratan perizinan, hingga mencatat dasar regulasi yang digunakan. Tabel 5 menyajikan daftar predikat yang digunakan dalam basis pengetahuan, beserta arti setiap argumen dan sumber pengetahuan yang menjadi acuannya.]
#P(l: 36pt, fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247968375>#text(weight: "bold")[#"Tabel ";];#metadata(("Tabel", 4))<caption-mark>#text(weight: "bold")[5.];#" Predikat Fakta Domain dalam Basis Pengetahuan";]
#TABLE(ind: 70.6pt, float: false)[#table(columns: (120.5pt, 155.9pt, 120.5pt), stroke: none, inset: 0pt, align: left + top,
  table.header(repeat: true,
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(12.875pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Predikat]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(12.875pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Arti]
]
  ],
  table.cell(fill: rgb("#D9D9D9"), align: horizon, stroke: (top: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3.3125pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(12.875pt, horizon)[
#P(al: "center", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt, w: "bold")[Sumber]
]
  ],
  ),
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[kbli(Versi, Kode, Judul, Kelompok)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Versi KBLI, kode, judul kegiatan usaha, dan kelompoknya]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Lampiran I; Peraturan BPS #box[7/2025];]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(38.6875pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[k];#box[o];#box[n];#box[v];#box[e];#box[r];#box[s];#box[i];#box[\_];#box[k];#box[b];#box[l];#box[i];#box[(];#box[K];#box[o];#box[d];#box[e];#box[2];#box[0];#box[2];#box[5];#box[,]; KodeLampiran, Pola)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(38.6875pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Pemetaan kode KBLI 2025 ke kode KBLI 2020 pada Lampiran I beserta pola perubahannya]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(38.6875pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Tabel Konversi KBLI 2020-2025]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[a];#box[m];#box[b];#box[a];#box[n];#box[g];#box[\_];#box[s];#box[k];#box[a];#box[l];#box[a];#box[(];#box[K];#box[r];#box[i];#box[t];#box[e];#box[r];#box[i];#box[a];#box[,]; Skala, Batas)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Batas modal usaha dan hasil penjualan tahunan berdasarkan skala usaha]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[7/2021]; Pasal 35]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[risiko\_kbli(Kode, Skala, Risiko, Ref)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Tingkat risiko berdasarkan kombinasi kode KBLI 2020 dan skala usaha]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Lampiran I]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[i];#box[z];#box[i];#box[n];#box[\_];#box[r];#box[i];#box[s];#box[i];#box[k];#box[o];#box[(];#box[R];#box[i];#box[s];#box[i];#box[k];#box[o];#box[,]; Dokumen)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Dokumen PB yang diperlukan berdasarkan tingkat risiko]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Pasal 130 sampai 133]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[m];#box[u];#box[l];#box[a];#box[i];#box[\_];#box[o];#box[p];#box[e];#box[r];#box[a];#box[s];#box[i];#box[(];#box[R];#box[i];#box[s];#box[i];#box[k];#box[o];#box[,]; Syarat)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Persyaratan untuk memulai kegiatan operasional berdasarkan tingkat risiko]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Pasal 130 sampai 133]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[pb\_umku(Kode, Skala, Dokumen, Ref)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU berdasarkan kode KBLI 2020 dan skala usaha]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Lampiran I]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(34.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[p];#box[b];#box[\_];#box[u];#box[m];#box[k];#box[u];#box[\_];#box[b];#box[e];#box[r];#box[s];#box[y];#box[a];#box[r];#box[a];#box[t];#box[(];#box[K];#box[o];#box[d];#box[e];#box[,]; Skala, Dokumen, Kondisi, Ref)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(34.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PB UMKU yang diwajibkan apabila kondisi tertentu terpenuhi]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(34.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Lampiran I dan II]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[p];#box[e];#box[r];#box[s];#box[y];#box[a];#box[r];#box[a];#box[t];#box[a];#box[n];#box[\_];#box[d];#box[a];#box[s];#box[a];#box[r];#box[(];#box[D];#box[o];#box[k];#box[u];#box[m];#box[e];#box[n];#box[)];]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Jenis persyaratan dasar, meliputi KKPR, PL, PBG, dan SLF]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Pasal 12]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[j];#box[a];#box[d];#box[w];#box[a];#box[l];#box[\_];#box[h];#box[a];#box[l];#box[a];#box[l];#box[(];#box[S];#box[k];#box[a];#box[l];#box[a];#box[,]; AkhirPenahapan, Ref)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Batas akhir masa penahapan kewajiban sertifikasi halal berdasarkan skala usaha]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[42/2024]; Pasal 160 sebagaimana diubah dengan PP #box[40/2026];]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[j];#box[a];#box[d];#box[w];#box[a];#box[l];#box[\_];#box[h];#box[a];#box[l];#box[a];#box[l];#box[\_];#box[j];#box[a];#box[s];#box[a];#box[(];#box[S];#box[k];#box[a];#box[l];#box[a];#box[,]; AkhirPenahapan, Ref)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Batas akhir masa penahapan kewajiban sertifikasi halal untuk pelaku usaha jasa pada kelompok KBLI 56]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[42/2024]; Pasal 160 ayat (1a) dan (2) sebagaimana diubah dengan PP #box[40/2026];]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[k];#box[e];#box[l];#box[o];#box[m];#box[p];#box[o];#box[k];#box[\_];#box[j];#box[a];#box[s];#box[a];#box[(];#box[K];#box[e];#box[l];#box[o];#box[m];#box[p];#box[o];#box[k];#box[)];]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Kelompok kegiatan usaha jasa yang mencakup penyediaan makanan, penyediaan minuman, dan jasa boga]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[PP #box[28/2025]; Pasal 13; PP #box[42/2024]; Pasal 160 ayat (1a)]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[#box[b];#box[u];#box[t];#box[u];#box[h];#box[\_];#box[i];#box[n];#box[f];#box[o];#box[(];#box[D];#box[o];#box[k];#box[u];#box[m];#box[e];#box[n];#box[,]; DaftarAtribut)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Daftar atribut usaha yang perlu diketahui untuk menentukan status kewajiban suatu dokumen]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(25.9375pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Dirancang tim]
]
  ],
  table.cell(align: top, stroke: (left: 0.625pt + rgb("#000000"), bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "both", pitch: 13.027pt, top: 8.325pt, sg: 11.328pt, cell: true, font: "Courier New", size: 10pt)[sumber(Id, Dokumen, Pasal)]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Identitas dan rincian rujukan regulasi yang menjadi dasar suatu ketentuan]
]
  ],
  table.cell(align: top, stroke: (bottom: 0.625pt + rgb("#000000"), right: 0.625pt + rgb("#000000")), inset: (top: 3pt, left: 5pt, bottom: 3.3125pt, right: 5pt))[
#CELLMIN(13.1875pt, top)[
#P(al: "both", pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, cell: true, font: "Times New Roman", size: 12pt)[Semua dokumen sumber]
]
  ],
)]
#P(af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#" ";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Data profil usaha yang diberikan oleh pengguna pada ";#text(font: "Courier New", size: 10pt)[#box[kb/case.pl];];#text(size: 10pt)[#" ";];#"disimpan menggunakan lima predikat dinamis, yaitu ";#text(font: "Courier New", size: 10pt)[kbli\_pengguna(Usaha, Versi, Kode)];#" untuk mencatat kode KBLI yang dipilih, ";#text(font: "Courier New", size: 10pt)[modal(Usaha, Nilai)];#" untuk menyimpan nilai modal, ";#text(font: "Courier New", size: 10pt)[omzet(Usaha, Nilai)];#" untuk mencatat omzet, ";#text(font: "Courier New", size: 10pt)[jawaban(Usaha, Atribut, Nilai)];#" untuk menyimpan jawaban atas pertanyaan terkait kondisi usaha, serta ";#text(font: "Courier New", size: 10pt)[tanggal\_periksa(Tanggal)];#" untuk menyimpan tanggal pemeriksaan yang dipakai aturan sertifikasi halal. Nilai pada predikat ";#text(font: "Courier New", size: 10pt)[#box[jawaban/3];];#" berupa ";#text(font: "Courier New", size: 10pt)[#"ya ";];#"atau ";#text(font: "Courier New", size: 10pt)[tidak];#", misalnya untuk menunjukkan apakah lokasi usaha berada di gedung bersama yang pengelolanya telah memiliki persyaratan dasar. Atribut yang belum dijawab oleh pengguna tidak disimpan sebagai fakta dalam basis pengetahuan. Dengan demikian, tidak adanya fakta untuk suatu atribut menunjukkan bahwa informasinya belum diketahui, bukan berarti jawabannya adalah ";#text(font: "Courier New", size: 10pt)[tidak];. Kondisi ini menjadi salah satu dasar bagi LEGALIN untuk menetapkan status “Belum Dapat Ditentukan” apabila informasi tersebut diperlukan dalam proses penentuan kewajiban suatu dokumen.]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [b.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Fakta Basis Pengetahuan dan Aturan Inferensi] <_Toc247968429>])[Fakta Basis Pengetahuan dan Aturan Inferensi]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Aturan inferensi dalam LEGALIN disusun secara bertahap mengikuti alur penentuan kewajiban, mulai dari pemetaan KBLI, identifikasi skala usaha dan tingkat risiko, hingga penetapan status kewajiban dan pengecualian dokumen. Berikut disajikan beberapa contoh fakta yang digunakan dalam basis pengetahuan berdasarkan ketentuan regulasi terkait. Kode Program 1 memperlihatkan contoh ringkas fakta regulasi pada ";#text(font: "Courier New", size: 10pt)[#box[kb/domain\/\*.pl];];#". Setiap fakta regulasi dilengkapi argumen referensi (seperti ";#text(font: "Courier New", size: 10pt)[lamp\_IL\_14];#text(size: 10pt)[#" ";];#"atau ";#text(font: "Courier New", size: 10pt)[pp42\_ps160\_1a\_2026];#") yang merujuk pada ";#text(font: "Courier New", size: 10pt)[#box[sumber/3];];#" sehingga setiap hasil penalaran selalu dapat ditelusuri ke pasalnya.";]
#P(l: 36pt, fi: 36pt, al: "center", bf: 6pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#text(weight: "bold")[#"Kode Program 1. ";];Contoh Fakta Basis Pengetahuan (#text(font: "Courier New", size: 10pt)[#box[kb/domain\/\*.pl];];)]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% KBLI & pemetaan KBLI 2025 ke kode Lampiran I (KBLI 2020)]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[kbli(kbli2020, '56102', #box['Warung/Rumah]; Makan', penyediaan\_makanan).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[kbli(kbli2025, '56102', 'Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap', penyediaan\_makanan).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[konversi\_kbli('56101', '56102', pecah).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[konversi\_kbli('56303', '56303', satu\_satu).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% Tingkat risiko, dokumen PB, PB UMKU, persyaratan dasar, dan jadwal halal]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[risiko\_kbli('56102', mikro, menengah\_rendah, lamp\_IL\_14).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[izin\_risiko(menengah\_rendah, sertifikat\_standar\_pernyataan\_mandiri).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[pb\_umku('56102', mikro, hsp, lamp\_IL\_14).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[pb\_umku\_bersyarat('56303', \_, skpl, menjual\_minuman\_beralkohol, lamp\_IL\_22).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[persyaratan\_dasar(kkpr).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"jadwal_halal(mikro,         date(2028,10,17), pp42_ps160_perubahan_2026).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[jadwal\_halal\_jasa(menengah, date(2028,10,17), pp42\_ps160\_1a\_2026).]
#P(af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#" ";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Tahap penentuan skala usaha memisahkan penyimpanan ambang batas regulasi (#text(font: "Courier New", size: 10pt)[#box[kb/domain/skala.pl];];) dari aturan inferensinya (#text(font: "Courier New", size: 10pt)[#box[kb/rules/skala.pl];];), sebagaimana ditunjukkan pada Kode Program 2.]
#P(l: 72pt, al: "center", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Courier New", size: 10pt)[#text(font: "Times New Roman", size: 12pt, weight: "bold")[#"Kode Program 2. ";];#text(font: "Times New Roman", size: 12pt)[#"Aturan Penentuan Skala Usaha ";];#linebreak();#text(font: "Times New Roman", size: 12pt)[(];#box[kb/rules/skala.pl]; #text(font: "Times New Roman", size: 12pt)[#"dan ";];#box[kb/domain/skala.pl];#text(font: "Times New Roman", size: 12pt)[)];]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% Fakta ambang batas inklusif dalam rupiah (PP #box[7/2021]; Pasal 35 ayat 3 & 5)]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"ambang_skala(modal, mikro,     1000000000).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"ambang_skala(modal, kecil,     5000000000).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[ambang\_skala(modal, menengah, 10000000000).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"ambang_skala(modal, besar,    tak_terbatas).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"ambang_skala(omzet, mikro,     2000000000).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"ambang_skala(omzet, kecil,     15000000000).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[ambang\_skala(omzet, menengah, 50000000000).]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"ambang_skala(omzet, besar,    tak_terbatas).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% Aturan inferensi skala usaha (PP #box[7/2021]; Pasal 35 ayat 2 & 4)]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"skala_usaha(U, Skala) :-";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    modal(U, Nilai),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_modal(Nilai, Skala).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"skala_kemudahan(U, Skala) :-";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    omzet(U, Nilai),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_omzet(Nilai, Skala).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#" ";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"skala_modal(Nilai, Skala) :-";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_kriteria(modal, Nilai, Skala).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"skala_omzet(Nilai, Skala) :-";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_kriteria(omzet, Nilai, Skala).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[skala\_kriteria(Kriteria, Nilai, Skala) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    integer(Nilai),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    Nilai >= 0,";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    (   ambang_skala(Kriteria, mikro, B1), Nilai =< B1 -> Skala = mikro";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   ambang_skala(Kriteria, kecil, B2), Nilai =< B2 -> Skala = kecil";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   ambang_skala(Kriteria, menengah, B3), Nilai =< B3 -> Skala = menengah";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   Skala = besar";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ).";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Sesuai PP Nomor 7 Tahun 2021 Pasal 35, ";#text(font: "Courier New", size: 10pt)[#box[skala\_usaha/2];];#text(size: 10pt)[#" ";];#"menggunakan ";#text(font: "Courier New", size: 10pt)[#box[modal/2];];#text(size: 10pt)[#" ";];#"sebagai dasar penentuan tingkat risiko, sedangkan ";#text(font: "Courier New", size: 10pt)[#box[skala\_kemudahan/2];];#text(size: 10pt)[#" ";];#"menggunakan ";#text(font: "Courier New", size: 10pt)[#box[omzet/2];];#" sebagai dasar penentuan jadwal kewajiban sertifikasi halal. Predikat ";#text(font: "Courier New", size: 10pt)[#box[skala\_kriteria/3];];#text(size: 10pt)[#" ";];#"memastikan masukan berupa bilangan bulat non-negatif lalu membandingkannya secara berurutan terhadap fakta ";#text(font: "Courier New", size: 10pt)[#box[ambang\_skala/3];];. Apabila pengguna belum mengisi modal atau omzet, predikat terkait gagal dievaluasi, yang kemudian menjadi dasar penetapan status "Belum Dapat Ditentukan" apabila informasi tersebut diperlukan. Pemisahan nilai ambang ke dalam fakta juga memungkinkan pembaruan batas regulasi dilakukan tanpa mengubah aturan inferensi.]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Selanjutnya, Kode Program 3 memperlihatkan aturan inferensi utama untuk pemetaan kegiatan, penentuan tingkat risiko, kewajiban dokumen, pengecualian, dan sertifikasi halal.]
#P(l: 36pt, fi: 36pt, al: "center", bf: 6pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#text(weight: "bold")[#"Kode Program 3. ";];#"Aturan Inferensi Kewajiban Perizinan ";#text(font: "Courier New", size: 10pt)[#box[(kb/rules/)];];]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% Pemetaan kegiatan KBLI #box[2020/2025]; ke kode Lampiran I #box[(kb/rules/kegiatan.pl)];]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[kegiatan(U, Kode) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kbli_pengguna(U, kbli2020, Kode).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[kegiatan(U, KodeLampiran) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kbli_pengguna(U, kbli2025, Kode25),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    konversi_kbli(Kode25, KodeLampiran, satu_satu).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[kegiatan(U, KodeLampiran) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kbli_pengguna(U, kbli2025, Kode25),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    konversi_kbli(Kode25, _, pecah),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    jawaban(U, pilih_kbli(Kode25), KodeLampiran),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    konversi_kbli(Kode25, KodeLampiran, pecah).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[kombinasi\_tidak\_tercantum(U, Kode, Skala) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kegiatan(U, Kode),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_usaha(U, Skala),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    \\+ risiko_kbli(Kode, Skala, _, _).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% Penentuan tingkat risiko per kegiatan dan skala #box[(kb/rules/risiko.pl)];]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[risiko\_kegiatan(U, Kode, Risiko, Ref) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kegiatan(U, Kode),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_usaha(U, Skala),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    risiko_kbli(Kode, Skala, Risiko, Ref).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% 1. Perizinan Berusaha Berbasis Risiko #box[(kb/rules/kewajiban.pl]; — PP #box[28/2025]; Pasal 130-133)]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[wajib\_karena(U, D, aturan(Ref, via\_risiko(Kode, Risiko))) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    risiko_kegiatan(U, Kode, Risiko, Ref),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    izin_risiko(Risiko, D).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% 2. Persyaratan Dasar & pengecualian gedung bersama (PP #box[28/2025]; Pasal 12-13)]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[wajib\_karena(U, D, aturan(pp28\_ps13, persyaratan\_dasar(Kode))) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    persyaratan_dasar(D),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kegiatan(U, Kode),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    (   kode_jasa(Kode)";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ->  jawaban(U, gedung_bersama_berizin, tidak)";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   true";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[dikecualikan(U, D, pengecualian(pp28\_ps13, gedung\_bersama\_berizin)) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    persyaratan_dasar(D),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    semua_kegiatan_jasa(U),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    jawaban(U, gedung_bersama_berizin, ya).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% 3. PB UMKU Tetap dan Bersyarat (Lampiran I & II)]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[wajib\_karena(U, D, aturan(Ref, pb\_umku(Kode, Skala))) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kegiatan(U, Kode),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_usaha(U, Skala),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    pb_umku(Kode, Skala, D, Ref).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[wajib\_karena(U, D, aturan(Ref, pb\_umku\_bersyarat(Kode, Skala, Kondisi))) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kegiatan(U, Kode),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_usaha(U, Skala),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    pb_umku_bersyarat(Kode, Skala, D, Kondisi, Ref),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    jawaban(U, Kondisi, ya).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[% 4. Kewajiban Sertifikat Halal menurut tanggal periksa #box[(kb/rules/halal.pl)];]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[jadwal\_kegiatan(U, Kode, Skala, Akhir, Ref) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kegiatan(U, Kode),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    skala_kemudahan(U, Skala),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    (   kode_jasa(Kode)";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ->  jadwal_halal_jasa(Skala, Akhir, Ref)";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   jadwal_halal(Skala, Akhir, Ref)";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ).";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[wajib\_karena(U, sertifikat\_halal, aturan(Ref, halal(Kode, Skala, Akhir))) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    jawaban(U, produk_wajib_halal, ya),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    tanggal_periksa(Tgl),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    jadwal_kegiatan(U, Kode, Skala, Akhir, Ref),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    Tgl @> Akhir.";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[belum\_berlaku(U, Akhir, Ref) :\-]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    jawaban(U, produk_wajib_halal, ya),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    tanggal_periksa(Tgl),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    findall(A-R, jadwal_kegiatan(U, _, _, A, R), Jadwal),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    Jadwal \\== [],";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    \\+ ( member(A-_, Jadwal), Tgl @> A ),";]
#P(l: 72pt, pitch: 11.725pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    msort(Jadwal, [Akhir-Ref|_]).";]
#P(af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
// KOMENTAR WORD (* SIEN *, 2026-12-11): Start perbaiki dari sini dari agy
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Kode Program 3 memperlihatkan aturan inferensi utama dalam LEGALIN untuk menentukan kewajiban dan pengecualian dokumen perizinan berdasarkan informasi usaha dan ketentuan regulasi. Aturan tersebut dikelompokkan ke dalam empat bagian berdasarkan tahapan penalarannya, yaitu:]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[#"Pemetaan Kegiatan dan Penentuan Risiko ";#text(font: "Courier New", size: 10pt)[#box[(kegiatan/2,]; #box[kombinasi\_tidak\_tercantum/3,]; ];#"dan ";#text(font: "Courier New", size: 10pt)[#box[risiko\_kegiatan/4)];];#": Melakukan pemetaan kode KBLI 2020 dan KBLI 2025 yang memiliki hubungan ";#text(font: "Courier New", size: 10pt)[satu-satu];#text(size: 10pt)[#" ";];#"secara langsung. Sementara itu, kode KBLI 2025 dengan pola pemecahan memerlukan klarifikasi melalui ";#text(font: "Courier New", size: 10pt)[pilih\_kbli(Kode25)];#text(size: 10pt)[#" ";];untuk menentukan jenis kegiatan usaha yang sesuai. Sebagai contoh, kode 56101 (bangunan tetap) perlu diklarifikasi apakah kegiatan usaha termasuk restoran (56101), #box[warung/rumah]; makan (56102), atau kegiatan lainnya (56109). Apabila kombinasi kode KBLI dan skala usaha tidak ditemukan dalam Lampiran I, predikat #text(font: "Courier New", size: 10pt)[#box[kombinasi\_tidak\_tercantum/3];];#text(size: 10pt)[#" ";];menandai kondisi tersebut agar LEGALIN tidak menetapkan risiko berdasarkan asumsi.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[#"Perizinan Berusaha dan PB UMKU ";#text(font: "Courier New", size: 10pt)[#box[(wajib\_karena/3)];];: Menentukan dokumen Perizinan Berusaha (PB), meliputi NIB, Sertifikat Standar, dan Izin, berdasarkan tingkat risiko kegiatan usaha (#text(font: "Courier New", size: 10pt)[#box[izin\_risiko/2];];). Selain itu, menentukan kewajiban PB UMKU berdasarkan kode KBLI dan skala usaha, baik yang berlaku secara langsung (#text(font: "Courier New", size: 10pt)[#box[pb\_umku/4];];) maupun yang bergantung pada kondisi tertentu berdasarkan jawaban pengguna (#text(font: "Courier New", size: 10pt)[#box[pb\_umku\_bersyarat/5];];).]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[#"Persyaratan Dasar dan Pengecualian Gedung Bersama ";#text(font: "Courier New", size: 10pt)[#box[(wajib\_karena/3]; ];#"dan ";#text(font: "Courier New", size: 10pt)[#box[dikecualikan/3):]; ];#"Menentukan kewajiban pemenuhan persyaratan dasar yang meliputi KKPR, Persetujuan Lingkungan, PBG, dan SLF. Penentuan ini juga mempertimbangkan pengecualian berdasarkan Pasal 13 PP Nomor 28 Tahun 2025 bagi kegiatan usaha jasa yang berlokasi di gedung bersama. Untuk menerapkan pengecualian tersebut, LEGALIN memeriksa pengelompokan kegiatan usaha melalui fakta ";#text(font: "Courier New", size: 10pt)[#box[kelompok\_jasa/1];];#text(size: 10pt)[#" ";];#"dan ";#text(font: "Courier New", size: 10pt)[predikat #box[kode\_jasa/1];];, serta memastikan bahwa seluruh kegiatan usaha termasuk kelompok jasa (#text(font: "Courier New", size: 10pt)[#box[semua\_kegiatan\_jasa/1];];#") dan pengguna menyatakan bahwa gedung bersama tersebut telah memiliki persyaratan dasar melalui jawaban ";#text(font: "Courier New", size: 10pt)[ya];#" pada ";#text(font: "Courier New", size: 10pt)[gedung\_bersama\_berizin];.]
#P(l: 144pt, hg: 18pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [4\.], ljc: "left", lsuff: "tab")[Penentuan Kewajiban Sertifikasi Halal#text(weight: "bold")[#" ";];#text(font: "Courier New", size: 10pt)[#box[(jadwal\_kegiatan/5,]; #box[wajib\_karena/3,]; ];dan#text(weight: "bold")[#" ";];#text(font: "Courier New", size: 10pt)[#box[belum\_berlaku/3):]; ];Menentukan kewajiban sertifikasi halal berdasarkan skala usaha yang dihitung dari omzet (#text(font: "Courier New", size: 10pt)[#box[skala\_kemudahan/2];];) serta tanggal pemeriksaan (#text(font: "Courier New", size: 10pt)[#box[tanggal\_periksa/1];];#"). Penentuan jadwal juga membedakan kegiatan jasa pada KBLI 56 dan kegiatan industri pada KBLI 10 dengan menggunakan fakta ";#text(font: "Courier New", size: 10pt)[#box[jadwal\_halal\_jasa/3];];#" dan ";#text(font: "Courier New", size: 10pt)[#box[jadwal\_halal/3];];#". Sertifikasi halal dinyatakan wajib apabila tanggal pemeriksaan telah melewati batas akhir masa penahapan. Sebaliknya, apabila seluruh kegiatan usaha masih berada dalam masa penahapan, predikat ";#text(font: "Courier New", size: 10pt)[#box[belum\_berlaku/3];];#" digunakan untuk memperoleh tanggal berakhirnya masa penahapan yang menjadi dasar penjelasan kepada pengguna.";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Untuk usaha yang menjalankan beberapa kegiatan sekaligus (CQ 4), LEGALIN mengevaluasi setiap kegiatan secara terpisah lalu menggabungkan seluruh kewajiban dokumennya melalui operasi gabungan himpunan:]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 21.094pt, top: 11.399pt, sg: 14.062pt, font: "Cambria Math", size: 12pt)[#MATHD[$ W(U)=attach(class("normal", ⋃), br: k∈K(U), tr: #none)W(U,k) $];]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Pada persamaan tersebut, ";#MATHI[$K(U)$];#" merupakan himpunan seluruh kegiatan yang dijalankan oleh usaha ";#MATHI[$U$];#", sedangkan ";#MATHI[$W(U,k)$];#" adalah himpunan dokumen yang wajib dimiliki usaha ";#MATHI[$U$];#" karena kegiatan ";#MATHI[$k$];. Dokumen yang diwajibkan oleh lebih dari satu kegiatan dicatat sekali dengan seluruh daftar alasannya.]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Gambar 1 dan 2 merangkum rantai penalaran pada Kode Program 2 dan Kode Program 3. Gambar 1 menunjukkan tahap pemetaan kode KBLI, skala usaha, dan tingkat risiko, sedangkan Gambar 2 menunjukkan inferensi kewajiban dari lima sumber aturan hingga penerusan ke predikat ";#text(font: "Courier New", size: 10pt)[#box[status/4];];.]
#P(al: "center", bf: 6pt, pitch: 12.649pt, top: 10.318pt, sg: 12.649pt, sticky: true)[#box(image("images/image2.png", width: 2.1250in, height: 8.0729in));]
#P(al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967793>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 0))<caption-mark>#text(weight: "bold")[1.];#" Alur Pemetaan Kode KBLI, Penentuan Skala Usaha, dan Tingkat Risiko";]
#P(l: 36pt, fi: 36pt, al: "center", bf: 6pt, pitch: 12.649pt, top: 10.318pt, sg: 12.649pt, sticky: true)[#box(image("images/image3.png", width: 5.6634in, height: 4.5833in));]
#P(fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967794>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 1))<caption-mark>#text(weight: "bold")[2.];#" Alur Inferensi Kewajiban Perizinan dan Penentuan Status Dokumen";]
#P(l: 18pt, fi: 36pt, al: "center", af: 6pt, pitch: 15.984pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, hg: 18pt, bf: 6pt, af: 4pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, sticky: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [c.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Penentuan Tiga Status, Mekanisme Penjelasan dan Perbandingan Profil] <_Toc247968430>])[Penentuan Tiga Status, Mekanisme Penjelasan dan Perbandingan Profil]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Karena Prolog menerapkan asumsi dunia tertutup (#text(style: "italic")[closed-world assumption];#") melalui ";#text(style: "italic")[negation as failure];#", aturan kewajiban yang gagal dibuktikan tidak dapat langsung disimpulkan sebagai \"Tidak Wajib\" apabila informasi usaha belum lengkap. Oleh karena itu, predikat ";#text(font: "Courier New", size: 10pt)[#box[status/4];];#text(size: 10pt)[#" ";];mengevaluasi setiap pasangan usaha dan dokumen (15 dokumen). Aturannya ditulis agar ketiga status saling lepas dan lengkap, dengan urutan prioritas sebagai berikut.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[#text(font: "Courier New", size: 10pt)[Wajib];#": Ditetapkan apabila sedikitnya satu klausa ";#text(font: "Courier New", size: 10pt)[#box[wajib\_karena/3];];#text(size: 10pt)[#" ";];terpenuhi, yaitu seluruh premis aturan kewajiban telah terbukti. Status ini tetap berlaku meskipun masih terdapat atribut lain yang belum diketahui. LEGALIN menampilkan seluruh alasan kewajiban beserta rujukan pasal yang mendasarinya.]
#P(l: 144pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[#text(font: "Courier New", size: 10pt)[Belum Dapat Ditentukan];: Ditetapkan apabila belum ada aturan kewajiban yang terbukti, tetapi masih terdapat atribut relevan yang belum diketahui (#text(font: "Courier New", size: 10pt)[#box[info\_kurang/3];];#"), sebagaimana tercatat dalam ";#text(font: "Courier New", size: 10pt)[#box[butuh\_info/2];];, atau kombinasi KBLI dan skala usaha tidak ditemukan dalam Lampiran I. Atribut yang dapat diminta adalah pilihan kode untuk KBLI 2025 berpola pecah (#text(font: "Courier New", size: 10pt)[pilih\_kbli];), modal untuk menentukan skala usaha (#text(font: "Courier New", size: 10pt)[skala];), omzet untuk menentukan jadwal sertifikasi halal (#text(font: "Courier New", size: 10pt)[skala\_kemudahan];), status izin gedung bersama (#text(font: "Courier New", size: 10pt)[#box[gedung\_bersama\_berizin];];), kewajiban halal produk (#text(font: "Courier New", size: 10pt)[#box[produk\_wajib\_halal];];#"), serta kondisi pemicu PB UMKU bersyarat yang relevan dengan kegiatan usaha. Predikat ";#text(font: "Courier New", size: 10pt)[#box[atribut\_relevan/3];];#text(size: 10pt)[#" ";];memastikan pengguna hanya dimintai informasi yang berkaitan dengan usahanya, misalnya usaha roti tidak perlu menjawab pertanyaan mengenai penjualan minuman beralkohol. Dalam kondisi ini, LEGALIN menampilkan informasi yang masih diperlukan atau alasan ketidakpastian.]
#P(l: 144pt, hg: 18pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[#text(font: "Courier New", size: 10pt)[Tidak Wajib];#": Ditetapkan apabila tidak ada aturan kewajiban yang terbukti dan seluruh atribut relevan telah diketahui. Pada kondisi ini, asumsi dunia tertutup dapat diterapkan. Jika status tidak wajib berasal dari ketentuan pengecualian, seperti Pasal 13 PP Nomor 28 Tahun 2025 atau masa penahapan sertifikasi halal berdasarkan ";#text(font: "Courier New", size: 10pt)[#box[belum\_berlaku/3];];, LEGALIN turut menampilkan dasar pengecualian tersebut sebagai penjelasan kepada pengguna.]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Gambar 3 menunjukkan urutan pemeriksaan tersebut untuk satu dokumen, dan Kode Program 4 menunjukkan implementasinya pada modul ";#text(font: "Courier New", size: 10pt)[#box[kb/rules/status.pl];];.]
#P(al: "center", bf: 6pt, pitch: 12.649pt, top: 10.318pt, sg: 12.649pt, sticky: true)[#box(image("images/image4.png", width: 3.7083in, height: 8.7292in));]
#P(al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967795>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 2))<caption-mark>#text(weight: "bold")[3.];#" Alur Penentuan Status Kewajiban untuk Satu Dokumen";]
#P(l: 36pt, fi: 36pt, al: "center", bf: 6pt, af: 5pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#text(weight: "bold")[Kode Program 4.];#" Aturan Penentuan Tiga Status (";#text(font: "Courier New", size: 10pt)[#box[kb/rules/status.pl];];)]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[status(U, D, Status, Detail) :\-]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    status_(U, D, Status0, Detail0),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    !,";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    Status = Status0,";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    Detail = Detail0.";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[status\_(U, D, wajib, Alasan) :\-]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    findall(A, wajib_karena(U, D, A), Alasan0),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    Alasan0 \\== [],";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    !,";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    sort(Alasan0, Alasan).";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[status\_(U, D, belum\_dapat\_ditentukan, Kurang) :\-]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    info_kurang(U, D, Kurang),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    Kurang \\== [],";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    !.";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[status\_(U, D, belum\_dapat\_ditentukan, \[kombinasi\_tidak\_tercantum(Kode, Skala)\]) :\-]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    kombinasi_tidak_tercantum(U, Kode, Skala),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    butuh_info(D, Atributs),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    memberchk(skala, Atributs),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    !.";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[status\_(U, D, tidak\_wajib, Alasan) :\-]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    (   dikecualikan(U, D, Alasan) -> true";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   D == sertifikat_halal,";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"        belum_berlaku(U, Akhir, Ref) -> Alasan = belum_berlaku(Ref, Akhir)";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   Alasan = tidak_ada_aturan_pemicu";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ).";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt, empty: true)[]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[info\_kurang(U, D, Kurang) :\-]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    butuh_info(D, DaftarAtribut),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    findall(Attr,";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"            ( member(Attr, DaftarAtribut),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"              atribut_relevan(U, D, Attr),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"              \\+ diketahui(U, Attr)";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"            ),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"            Kurang0),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    (   memberchk(kegiatan, DaftarAtribut),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"        perlu_pilih_kbli(U, Kode25)";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ->  append(Kurang0, [pilih_kbli(Kode25)], Kurang1)";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ;   Kurang1 = Kurang0";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    ),";]
#P(l: 72pt, pitch: 11.002pt, top: 7.493pt, sg: 10.195pt, shade: rgb("#F2F2F2"), font: "Courier New", size: 9pt)[#"    sort(Kurang1, Kurang).";]
#P(af: 6pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#" ";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Mekanisme pada Kode Program 4 menerapkan tiga kemungkinan status kewajiban dokumen, yaitu ";#text(font: "Courier New", size: 10pt)[wajib];#" apabila telah terbukti memenuhi aturan kewajiban, ";#text(font: "Courier New", size: 10pt)[#"tidak wajib ";];#"apabila seluruh atribut relevan telah diketahui dan tidak ditemukan kewajiban, serta ";#text(font: "Courier New", size: 10pt)[belum dapat ditentukan];#text(size: 10pt)[#" ";];apabila masih terdapat informasi relevan yang belum tersedia. Pembagian status ini mencegah kesimpulan yang keliru ketika informasi dari pengguna belum lengkap.]
// KOMENTAR WORD (* SIEN *, 2026-12-12): maksud
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Setiap hasil dari ";#text(font: "Courier New", size: 10pt)[#box[status/4];];#text(size: 10pt)[#" ";];#"kemudian diproses oleh modul ";#text(font: "Courier New", size: 10pt)[#box[kb/explain.pl];];#text(size: 10pt)[#" ";];#"menggunakan predikat ";#text(font: "Courier New", size: 10pt)[#box[penjelasan/3];];#text(size: 10pt)[#" ";];#"untuk menghasilkan uraian tahapan penalaran yang mudah dibaca yang dilengkapi dengan sumber regulasi dan rujukan pasal dari ";#text(font: "Courier New", size: 10pt)[#box[sumber/3];];#" ";(misalnya skala modal berdasarkan PP #box[7/2021]; Pasal 35 ayat (3), tingkat risiko dari Lampiran I, dan kewajiban NIB untuk risiko menengah rendah berdasarkan PP #box[28/2025]; Pasal 131 ayat (1)). Selain itu, modul #text(font: "Courier New", size: 10pt)[#box[kb/rules/bandingkan.pl];];#text(size: 10pt)[#" ";];#"menyediakan predikat ";#text(font: "Courier New", size: 10pt)[#box[bandingkan/3];];#text(size: 10pt)[#" ";];#"untuk melakukan analisis ";#text(style: "italic")[what-if];#" dengan membandingkan hasil ";#text(font: "Courier New", size: 10pt)[#box[status/4];];#" dari dua profil usaha, yaitu sebelum dan sesudah perubahan. Hasil perbandingan menunjukkan dokumen yang mengalami perubahan status beserta faktor penyebabnya, seperti perubahan skala usaha atau penambahan informasi mengenai kondisi gedung bersama.";]
#P(al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [7\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Implementasi Sistem Web] <_Toc247968431>])[Implementasi Sistem Web]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Arsitektur aplikasi web LEGALIN dibagi menjadi dua komponen utama. Komponen ";#text(style: "italic")[backend];#" dibangun menggunakan server SWI-Prolog yang memuat basis pengetahuan, mengeksekusi mesin penalaran, dan menyediakan antarmuka REST API berformat JSON. Komponen ";#text(style: "italic")[frontend];#" dibangun dengan React (TypeScript dan Vite) yang dapat diakses pengguna melalui browser. Sistem LEGALIN tidak memerlukan basis data terpisah karena seluruh fakta regulasi dimuat langsung dari ";#text(style: "italic")[file];#" Prolog saat server dijalankan.";]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [a.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Penghubung Basis Pengetahuan dan Web] <_Toc247968432>])[Penghubung Basis Pengetahuan dan Web]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Seluruh interaksi antara ";#text(style: "italic")[frontend];#" dan mesin penalaran Prolog dilakukan melalui REST API, tanpa pemanggilan predikat secara langsung dari sisi klien. Saat pengguna menekan tombol “Periksa kewajiban”, alur pemrosesan berjalan dalam lima tahap berikut:";]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [1\.], ljc: "left", lsuff: "tab")[#text(style: "italic")[Frontend];#" mengirimkan data profil usaha dalam format JSON ke ";#text(style: "italic")[endpoint];#" ";#text(font: "Courier New", size: 10pt)[POST #box[\/api/evaluasi];];, meliputi kode KBLI, modal usaha, hasil penjualan tahunan, jawaban atas pertanyaan kondisi usaha, dan tanggal pemeriksaan.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [2\.], ljc: "left", lsuff: "tab")[#text(style: "italic")[Server];#" memeriksa kelengkapan dan memvalidasi isi JSON tersebut. Apabila ditemukan adanya data yang tidak valid, ";#text(style: "italic")[server];#" akan mengembalikan kode status HTTP 400 disertai nama ";#text(style: "italic")[field];#" yang bermasalah.";]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [3\.], ljc: "left", lsuff: "tab")[#"Data yang valid diubah menjadi fakta sementara, seperti ";#text(font: "Courier New", size: 10pt)[#box[modal/2];];#", ";#text(font: "Courier New", size: 10pt)[#box[omzet/2];];#", dan ";#text(font: "Courier New", size: 10pt)[#box[jawaban/3];];, lalu dimasukkan ke memori kerja (#text(style: "italic")[working memory];#") menggunakan ";#text(font: "Courier New", size: 10pt)[assert];#". Karena fakta tersebut bersifat ";#text(font: "Courier New", size: 10pt)[thread\_local];, setiap permintaan (#text(style: "italic")[request];) diproses secara terisolasi tanpa saling memengaruhi antarpengguna.]
#P(l: 108pt, hg: 18pt, al: "both", pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [4\.], ljc: "left", lsuff: "tab")[#text(style: "italic")[Server];#" mengeksekusi predikat ";#text(font: "Courier New", size: 10pt)[#box[status/4];];#" dan ";#text(font: "Courier New", size: 10pt)[#box[penjelasan/3];];#" terhadap 15 dokumen perizinan target, kemudian menyusun hasilnya kembali dalam format respons JSON.";]
#P(l: 108pt, hg: 18pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, lbl: [5\.], ljc: "left", lsuff: "tab")[#"Fakta sementara dari profil pengguna otomatis dibersihkan kembali melalui ";#text(font: "Courier New", size: 10pt)[#box[setup\_call\_cleanup/3];];#text(size: 10pt)[#" ";];setelah respons selesai disusun, sehingga memori kerja tetap bersih untuk permintaan berikutnya meskipun terjadi kegagalan proses.]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Selain evaluasi profil, ";#text(style: "italic")[server];#" juga menyediakan ";#text(style: "italic")[endpoint];#" ";#text(font: "Courier New", size: 10pt)[POST #box[\/api/bandingkan];];#" untuk membandingkan dua skenario profil usaha, serta ";#text(font: "Courier New", size: 10pt)[GET #box[\/api/kbli];];#", ";#text(font: "Courier New", size: 10pt)[GET #box[\/api/pertanyaan];];#", dan ";#text(font: "Courier New", size: 10pt)[GET #box[\/api/sumber/{id}];];#" sebagai data rujukan. Daftar KBLI dan teks pertanyaan pada formulir diperoleh langsung dari basis pengetahuan melalui ";#text(style: "italic")[endpoint];#" tersebut, sehingga tidak perlu didefinisikan ulang di ";#text(style: "italic")[frontend];. Dengan demikian, setiap perubahan pada fakta dalam basis pengetahuan akan otomatis tercermin pada tampilan web.]
#P(l: 72pt, hg: 18pt, pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, sticky: true, keep: true, font: "Times New Roman", size: 12pt, w: "bold", lbl: [b.], ljc: "left", lsuff: "tab", hd: [#heading(level: 2, outlined: false)[Tampilan Aplikasi] <_Toc247968433>])[Tampilan Aplikasi]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Aplikasi LEGALIN terdiri atas tiga halaman utama, yaitu Beranda, Pemeriksaan, dan Bandingkan. Contoh berikut menggunakan studi kasus profil warung makan (KBLI 2020 56102) dengan modal usaha Rp200 juta, hasil penjualan tahunan Rp600 juta, produk wajib bersertifikat halal, dan pertanyaan mengenai gedung bersama yang sengaja dijawab “Belum tahu”.]
// gambar mengambang (wrapSquare, rata kanan margin); paragraf jangkarnya hanya berisi baris kosong
#ANCHOR(dy: 0.0688in, h: 3.1583in, side: "right", above: 6pt, minh: 25.298pt)[#image("images/image5.png", width: 5.4792in, height: 3.1583in)]
#P(l: 36pt, fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967796>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 3))<caption-mark>#text(weight: "bold")[4.];#" Halaman Beranda LEGALIN";]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Halaman Pemeriksaan terdiri atas empat langkah, yaitu memilih kegiatan usaha (KBLI), mengisi modal dan hasil penjualan tahunan, menjawab pertanyaan singkat mengenai kondisi usaha, dan melihat hasil #box[pemeriksaan/evaluasi.]; Setiap pertanyaan memiliki pilihan jawaban “Ya”, “Tidak”, dan “Belum tahu”. Jawaban “Belum tahu” inilah yang dapat menghasilkan status Belum Dapat Ditentukan. ]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 18.973pt, top: 10.318pt, sg: 12.649pt, sticky: true)[#box(image("images/image6.png", width: 5.4752in, height: 3.1683in));]
#P(l: 36pt, fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967797>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 4))<caption-mark>#text(weight: "bold")[5];. Langkah pertanyaan singkat pada Halaman Pemeriksaan]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Pada halaman hasil, sistem merangkum distribusi jumlah dokumen untuk ketiga status beserta skala usaha, dan tingkat risiko lengkap dengan rujukan pasalnya. Pada studi kasus ini, diperoleh 3 dokumen Wajib, 4 dokumen Belum Dapat Ditentukan, dan 8 dokumen Tidak Wajib. Keempat dokumen yang belum ditentukan tersebut adalah persyaratan dasar (KKPR, Persetujuan Lingkungan, PBG, dan SLF) karena pertanyaan mengenai gedung bersama belum dijawab. Di bawah ringkasan tersebut, sistem menampilkan kotak “Lengkapi agar semua status dapat ditentukan” agar pengguna dapat langsung melengkapi data yang kurang. ";]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 18.973pt, top: 10.318pt, sg: 12.649pt, sticky: true)[#box(image("images/image7.png", width: 5.5304in, height: 3.8885in));]
#P(l: 36pt, fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967798>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 5))<caption-mark>#text(weight: "bold")[6.];#" Ringkasan Hasil Pemeriksaan untuk Warung Makan Skala Mikro";]
#P(al: "center", bf: 6pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Pengguna dapat membuka setiap baris dokumen untuk melihat penjelasan dasar aturannya. Gambar 7 memperlihatkan tiga tahapan alasan yang mendasari status Wajib pada NIB: penentuan usaha skala mikro berdasarkan modal usaha (PP Nomor 7 Tahun 2021 Pasal 35 ayat (3)), penetapan tingkat risiko menengah rendah untuk KBLI 56102 skala mikro (PP Nomor 28 Tahun 2025 Lampiran I.L Nomor 14), dan ketentuan wajib NIB bagi tingkat risiko menengah rendah (PP Nomor 28 Tahun 2025 Pasal 131 ayat (1)). ";]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 18.973pt, top: 10.318pt, sg: 12.649pt, sticky: true)[#box(image("images/image8.png", width: 5.4884in, height: 3.2516in));]
#P(al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967799>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 6))<caption-mark>#text(weight: "bold")[7.];#" Tampilan Dasar Aturan untuk Dokumen NIB";]
#P(al: "center", bf: 6pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(l: 72pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Halaman Bandingkan digunakan untuk analisis ";#text(style: "italic")[#"what-if ";];antara dua profil usaha. Pada Gambar 8, profil “Sesudah” mempertahankan seluruh data profil awal kecuali pertanyaan gedung bersama yang dijawab “Tidak”. Perubahan satu jawaban tersebut membuat keempat persyaratan dasar bergeser statusnya dari Belum Dapat Ditentukan menjadi Wajib.]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 18.973pt, top: 10.318pt, sg: 12.649pt, sticky: true)[#box(image("images/image9.png", width: 5.5391in, height: 3.0686in));]
#P(l: 36pt, fi: 36pt, al: "center", af: 10pt, pitch: 13.799pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#metadata(none)<_Toc247967800>#text(weight: "bold")[#"Gambar ";];#metadata(("Gambar", 7))<caption-mark>#text(weight: "bold")[8.];#" Daftar Dokumen yang Berubah Status pada Halaman Bandingkan";]
// KOMENTAR WORD (* SIEN *, 2026-12-12): Sisa ini yg belom dirubah dari docs
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [8\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Pengujian dan Evaluasi] <_Toc247968434>])[Pengujian dan Evaluasi]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Pengujian dilakukan dengan ";#text(font: "Courier New", size: 10pt)[plunit];#", kerangka kerja pengujian unit (";#text(style: "italic")[unit testing];#") bawaan SWI-Prolog. Ada 74 kelompok uji: 20 untuk integritas fakta (misalnya memastikan setiap fakta memiliki ID sumber yang terdaftar), 16 untuk aturan penalaran, 32 untuk respons API, dan 6 untuk kasus uji. Semuanya lulus. Kedelapan ";#text(style: "italic")[competency question];#" juga sudah memiliki kueri pada berkas ";#text(font: "Courier New", size: 10pt)[#box[tests/cq\_queries.pl];];#", dan kedelapannya berhasil dijalankan.";]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Evaluasi memakai 24 kasus uji (";#text(style: "italic")[test case];#") berbasis profil usaha, misalnya warung mikro, restoran di mal yang menjual minuman beralkohol, industri roti skala besar, dan kode KBLI 2025 berpola pecah yang belum dipilih padanannya. Status yang diharapkan untuk ke-15 dokumen pada setiap kasus dihitung secara manual dari fakta domain, bukan dengan menjalankan aturan, sehingga ada 360 keputusan yang dapat dicocokkan. Sistem menjawab ke-360 keputusan tersebut dengan benar. Pada ";#text(style: "italic")[confusion matrix];#" tiga status, 150 dokumen Wajib, 50 dokumen Belum Dapat Ditentukan, dan 160 dokumen Tidak Wajib seluruhnya jatuh pada kelas yang benar.";]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Ukuran yang paling diperhatikan adalah kesalahan berbahaya, yaitu status Tidak Wajib untuk dokumen yang seharusnya Wajib atau Belum Dapat Ditentukan. Kesalahan seperti ini membuat pelaku usaha merasa tidak perlu mengurus izin yang sebenarnya wajib. Jumlahnya nol. Putaran pertama evaluasi sempat menghasilkan 358 dari 360 keputusan benar. Dua kesalahannya ada pada SKPL untuk restoran mikro dan SPP-IRT untuk industri roti besar: sistem memberi status Belum Dapat Ditentukan karena menanyakan kondisi yang tidak tercantum untuk skala tersebut dalam Lampiran I. Kesalahan itu bersifat hati-hati, bukan berbahaya. Setelah predikat ";#text(font: "Courier New", size: 10pt)[#box[kondisi\_relevan/3];];#" diubah agar memeriksa baris lampiran pada skala usaha pengguna, kedua kasus tersebut menjadi benar.";]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Penjelasan juga diperiksa. Ke-63 rujukan pasal yang diharapkan muncul pada penjelasan, dan setiap langkah alasan pada 150 dokumen Wajib merujuk ke sumber yang terdaftar pada ";#text(font: "Courier New", size: 10pt)[#box[sumber/3];];#", dengan 22 sumber berbeda secara keseluruhan. Setiap kasus dijalankan sepuluh kali dan hasilnya selalu sama. Satu evaluasi membutuhkan rata-rata 1,90 ms, dan yang paling lama 4,57 ms.";]
#P(l: 36pt, hg: 25.2pt, af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", lbl: [9\.], ljc: "left", lsuff: "tab", hd: [#heading(level: 1, outlined: false)[Kesimpulan] <_Toc247968435>])[Kesimpulan]
#P(l: 36pt, fi: 36pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Basis pengetahuan LEGALIN berisi 151 fakta regulasi dari enam dokumen sumber pada Tabel 1, dan setiap fakta merujuk ke ID sumber yang tercatat dalam register. Aturan penalarannya memberi salah satu dari tiga status untuk 15 dokumen perizinan, masing-masing dengan pasal yang menjadi dasarnya, dan aplikasi web memanggil aturan tersebut melalui REST API. Pada 24 kasus uji, sistem menjawab 360 dari 360 keputusan dengan benar tanpa satu pun kesalahan berbahaya. Status Belum Dapat Ditentukan terbukti penting di sini: ketika data usaha belum lengkap, sistem meminta data yang kurang alih-alih menyatakan izin tidak wajib. Cakupannya tetap terbatas pada kegiatan dalam Tabel 2, dan hasil penentuan KKPR masih perlu diverifikasi oleh pihak berwenang di daerah.]
#pagebreak()  // paragraf ini hanya berisi pemisah halaman
#P(af: 8pt, pitch: 18.513pt, top: 13.070pt, sg: 16.099pt, font: "Times New Roman", size: 14pt, w: "bold", hd: [#heading(level: 1, outlined: false)[DAFTAR PUSTAKA] <_Toc247968436>])[DAFTAR PUSTAKA]
#P(pitch: 14.546pt, top: 10.318pt, sg: 12.649pt, empty: true)[]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Badan Pusat Statistik. (2026). ";#text(style: "italic")[Tabel Konversi KBLI 2020–2025];#". Diakses pada 30 November 2026 dari ";#link("https://www.bps.go.id/id/publication/2026/04/22/909d503355d2b7664e43dea8/tabel-konversi-kbli-2020---kbli-2025.html")[#box[https:\/\/www.bps.go.id/id/publication/2026/04/22/909d503355d2b7664e43dea8/tabel\-];#box[konversi\-];#box[kbli\-];#box[2020\-];#box[\-];#box[\-];#box[kbli\-];#box[2025\.html];];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Kementerian #box[Investasi/Badan]; Koordinasi Penanaman Modal. (t.t.). #text(style: "italic")[Online Single Submission];#" ";(OSS): Sistem Perizinan Berusaha Terintegrasi Secara Elektronik. Diakses pada 12 Desember 2026, dari #box[https:\/\/oss.go.id/id];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Legalitas.org. (2026). Jenis Risiko di OSS RBA. Diakses pada 12 Desember 2026, dari #box[https:\/\/legalitas.org/tulisan/jenis\-];#box[risiko\-];#box[di\-];#box[oss\-];#box[rba];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Peraturan Badan Pengawas Obat dan Makanan Nomor 4 Tahun 2024 tentang Pedoman Penerbitan Sertifikat Pemenuhan Komitmen Produksi Pangan Olahan Industri Rumah Tangga. Diakses pada 7 Desember 2026, dari ";#link("https://peraturan.bpk.go.id/Details/282151")[#box[https:\/\/peraturan.bpk.go.id/Details/282151];];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Peraturan Badan Pusat Statistik Nomor 7 Tahun 2025 tentang Klasifikasi Baku Lapangan Usaha Indonesia. Diakses pada 7 Desember 2026, dari ";#link("https://peraturan.go.id/files/peraturan-bps-no-7-tahun-2025.pdf")[#box[https:\/\/peraturan.go.id/files/peraturan\-];#box[bps\-];#box[no\-];#box[7\-];#box[tahun\-];#box[2025\.pdf];];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Peraturan Pemerintah Nomor 7 Tahun 2021 tentang Kemudahan, Pelindungan, dan Pemberdayaan Koperasi dan Usaha Mikro, Kecil, dan Menengah. Diakses pada 30 November 2026, dari ";#link("https://peraturan.bpk.go.id/Details/161837")[#box[https:\/\/peraturan.bpk.go.id/Details/161837];];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Peraturan Pemerintah Nomor 28 Tahun 2025 tentang Penyelenggaraan Perizinan Berusaha Berbasis Risiko. Diakses pada 30 November 2026, dari ";#link("https://peraturan.bpk.go.id/Details/319773")[#box[https:\/\/peraturan.bpk.go.id/Details/319773];];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[#"Peraturan Pemerintah Nomor 40 Tahun 2026 tentang Perubahan atas Peraturan Pemerintah Nomor 42 Tahun 2024. Diakses pada 30 November 2026, dari ";#link("https://jdih.halal.go.id/jdih/dokumen/ccbd84f4-14f5-47a6-8b91-7d6ae1333c75")[#box[https:\/\/jdih.halal.go.id/jdih/dokumen/ccbd84f4\-];#box[14f5\-];#box[47a6\-];#box[8b91\-];#box[7d6ae1333c75];];]
#P(l: 28.35pt, hg: 28.35pt, al: "both", af: 6pt, pitch: 20.698pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt)[Peraturan Pemerintah Nomor 42 Tahun 2024 tentang Penyelenggaraan Bidang Jaminan Produk Halal. Diakses pada 30 November 2026, dari #box[https:\/\/peraturan.bpk.go.id/Details/304896];]
#P(pitch: 15.869pt, top: 11.203pt, sg: 13.799pt, font: "Times New Roman", size: 12pt, empty: true)[]
#P(pitch: 14.546pt, top: 10.318pt, sg: 12.649pt, empty: true)[]
