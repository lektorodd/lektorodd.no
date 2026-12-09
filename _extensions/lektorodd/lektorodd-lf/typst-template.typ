// Lektorodd-lf: PDF-mal for løysingsforslag på lektorodd.no, i Lektorodd Fjord
// Kvit og roleg side. Side 1 har sandfarga toppband med svakt petrol-rutenett,
// ordmerket «lektorodd», tittel og éi metalinje. Petrol er grunntonen.
// Figtree (titlar), Inter (tekst), IBM Plex Mono (kode og meta). Fontane ligg i fonts/.

#let lo = (
  bg: rgb("#FFFFFF"),
  subtle: rgb("#EFF3F5"),
  sand: rgb("#F4EFE6"),
  grid: rgb("#E2DFD6"),             // tynne grå liner på sand, som på nett
  border: rgb("#E2E6E9"),
  border-strong: rgb("#C9CFD3"),
  ink: rgb("#1E2A2E"),
  ink-strong: rgb("#0E1B1F"),
  muted: rgb("#5A6870"),
  accent: rgb("#0F5E63"),           // petrol
  accent-soft: rgb("#E6F4F5"),
  link: rgb("#055156"),
  mark: rgb("#89AEB0"),             // petrol-300 (molte krasja med sandbandet)
  havbla: rgb("#1F6FB2"), havbla-soft: rgb("#E9F4FF"),
  tare: rgb("#2F7434"), tare-soft: rgb("#E8F9E8"),
  molte-text: rgb("#9C5800"), molte: rgb("#E8913A"), molte-soft: rgb("#FFF4EA"),
  tyttebaer: rgb("#B8304A"), tyttebaer-soft: rgb("#FFEEEE"),
)

#let lo-display = ("Figtree", "Inter")
#let lo-sans = ("Inter",)
#let lo-mono = ("IBM Plex Mono",)

// Ordmerket er logoen: «lektorodd» i Figtree 700
#let lo-ordmerke(size) = text(font: lo-display, weight: 700, size: size, fill: lo.ink-strong, tracking: -0.02em)[lektorodd]

// ── Markering ────────────────────────────────────────────────
// [ord]{.mark} gir lys petrol bak ordet, [ord]{.u} strek under (sjå lf.lua).
// Bruk markering éin gong per dokument, helst i tittelen.
#let lo-mark(body) = box(
  fill: lo.mark, radius: 3pt, inset: (x: 0.2em), outset: (y: 0.12em),
  text(fill: lo.ink-strong, body),
)

#let lo-u(body) = underline(
  stroke: (paint: lo.mark, thickness: 0.22em, cap: "butt"),
  offset: 0.06em,
  evade: false,
  background: true,
  body,
)

// ── Kodeblokk: lys grå flate, hårstrek, 4 pt hjørne ──────────
#let lo-codeblock(body) = block(
  width: 100%,
  fill: lo.subtle,
  stroke: 0.75pt + lo.border,
  radius: 4pt,
  inset: 10pt,
  above: 1.1em,
  below: 1.1em,
  {
    set text(font: lo-mono, size: 8.5pt, fill: lo.ink, features: (calt: 0, liga: 0))
    set par(justify: false, leading: 0.62em)
    body
  },
)

// Quarto lagar kodeblokker med språk via Skylighting(). Vi byter ut blokka
// og gjer linjenummera dempa grå, som på nettsida.
#let Skylighting(fill: none, number: false, start: 1, sourcelines) = {
  let blocks = []
  let lnum = start - 1
  for ln in sourcelines {
    if number {
      lnum = lnum + 1
      blocks = blocks + box(
        width: if start + sourcelines.len() > 999 { 30pt } else { 24pt },
        text(fill: lo.muted, size: 7pt, [ #lnum ]),
      )
    }
    blocks = blocks + ln + EndLine()
  }
  lo-codeblock({
    show raw: it => text(font: lo-mono, size: 8.5pt, features: (calt: 0, liga: 0), it.text)
    blocks
  })
}

// ── Merknadsboksar ───────────────────────────────────────────
// Kvit boks med farga venstrekant og tittelrad i lys tint. Teiknet i sirkelen
// seier typen: i (note, petrol), ✓ (tip, tare), ! (important, havblå;
// warning, molte), × (caution, tyttebær).
#let lo-callout-label = state("lo-callout-label", none)

#let lo-callout-status(icon_color) = {
  if icon_color == rgb("#00A047") {
    (lo.tare, lo.tare-soft, "✓")
  } else if icon_color == rgb("#CC1914") {
    (lo.havbla, lo.havbla-soft, "!")
  } else if icon_color == rgb("#EB9113") {
    (lo.molte-text, lo.molte-soft, "!")
  } else if icon_color == rgb("#FC5300") {
    (lo.tyttebaer, lo.tyttebaer-soft, "×")
  } else {
    (lo.accent, lo.accent-soft, "i")
  }
}

#let callout(
  body: [],
  title: "Callout",
  background_color: none,
  icon: none,
  icon_color: black,
  body_background_color: none,
) = {
  let (status, soft, glyph) = lo-callout-status(icon_color)
  let head = {
    if icon != none {
      box(
        width: 4mm,
        height: 4mm,
        radius: 50%,
        stroke: 0.9pt + status,
        baseline: 0.8mm,
        align(center + horizon, text(font: lo-mono, weight: "semibold", size: if glyph == "×" { 8pt } else { 6.5pt }, fill: status, top-edge: "x-height", bottom-edge: "baseline", glyph)),
      )
      h(6pt)
    }
    text(font: lo-display, weight: 700, size: 10.5pt, fill: lo.ink-strong, {
      context {
        let prefix = lo-callout-label.get()
        if prefix != none {
          prefix
          if not empty(title) [: ]
        }
      }
      title
    })
  }
  block(
    width: 100%,
    breakable: true,
    fill: lo.bg,
    stroke: (left: 3pt + status, rest: 0.75pt + lo.border),
    radius: 8pt,
    clip: true,
    above: 1em,
    below: 1em,
    {
      set text(fill: lo.ink)
      set par(justify: false)
      block(width: 100%, fill: soft, inset: (x: 10pt, y: 6pt), above: 0pt, below: 0pt, breakable: false, sticky: true, head)
      if body != [] { block(width: 100%, inset: (x: 10pt, y: 8pt), above: 0pt, below: 0pt, body) }
    },
  )
}

// Rutepapir: tynne grå liner, 18 pt rute (24 px på nett). Flisa har ingen
// eigen botn, så skøytane mellom flisene viser sand og ikkje kvitt.
#let lo-rutepapir = tiling(size: (18pt, 18pt))[
  #place(line(start: (0pt, 0pt), end: (18pt, 0pt), stroke: 0.4pt + lo.grid))
  #place(line(start: (0pt, 0pt), end: (0pt, 18pt), stroke: 0.4pt + lo.grid))
]

// Plain tekst frå innhald (til å dele «Del 1: utan hjelpemiddel»)
#let lo-tekst(c) = {
  if type(c) == str { c }
  else if c.has("text") { c.text }
  else if c.has("children") { c.children.map(lo-tekst).join("") }
  else if c.has("body") { lo-tekst(c.body) }
  else if c.has("child") { lo-tekst(c.child) }
  else if c == [ ] { " " }
  else { "" }
}

#let lf(
  title: none,
  subtitle: none,
  authors: none,
  date: none,
  abstract: none,
  abstract-title: none,
  cols: 1,
  margin: (x: 2.2cm, top: 2cm, bottom: 2.2cm),
  paper: "a4",
  lang: "nn",
  region: "NO",
  font: lo-sans,
  fontsize: 10.5pt,
  heading-family: lo-display,
  heading-weight: 700,
  heading-style: "normal",
  heading-decoration: none,
  heading-color: lo.ink-strong,
  heading-line-height: 0.65em,
  codefont: lo-mono,
  sectionnumbering: none,
  pagenumbering: "1 / 1",
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  doc,
) = {
  let mx = if type(margin) == dictionary and "x" in margin { margin.x } else { 2.2cm }
  let mtop = if type(margin) == dictionary and "top" in margin { margin.top }
    else if type(margin) == dictionary and "y" in margin { margin.y } else { 2cm }

  set page(
    paper: paper,
    margin: margin,
    footer: context [
      #set text(font: codefont, size: 7.5pt, fill: lo.muted)
      #line(length: 100%, stroke: 0.5pt + lo.border-strong)
      #v(3pt)
      // Side 1 har ordmerket i toppbandet. Resten av sidene har det nedst til høgre.
      #let side = counter(page).display(pagenumbering, both: true)
      #if counter(page).get().first() == 1 {
        grid(
          columns: (1fr, auto),
          align(left + horizon)[#if title != none { lo-tekst(title).replace("\u{a0}", "") } #h(6pt) lektorodd.no/lf],
          align(right + horizon, side),
        )
      } else {
        grid(
          columns: (1fr, auto, 1fr),
          align(left + horizon)[#if title != none { lo-tekst(title).replace("\u{a0}", "") } #h(6pt) lektorodd.no/lf],
          align(center + horizon, side),
          align(right + horizon, lo-ordmerke(9pt)),
        )
      }
    ],
  )

  // Venstrejustert brødtekst med god luft
  set par(justify: false, leading: 0.8em, spacing: 1.35em)
  set text(lang: lang, region: region, font: font, size: fontsize, fill: lo.ink, hyphenate: true)

  // Lister med dempa punkt
  set list(indent: 0.4em, body-indent: 0.7em, spacing: 0.95em, marker: (text(fill: lo.muted)[•], text(fill: lo.muted)[–]))
  set enum(indent: 0.4em, body-indent: 0.7em, spacing: 0.95em)

  // Kryssreferanse-callouts kjem som figur; legg «Merknad 1:» framføre tittelen
  show figure: it => {
    if type(it.kind) != str or not it.kind.starts-with("quarto-callout-") {
      return it
    }
    lo-callout-label.update([#it.supplement #it.counter.display(it.numbering)])
    align(left, it.body)
    lo-callout-label.update(none)
  }

  // ── Delskilje: «# Del 1 ...» (sjå lf.lua) ───────────────────
  show heading.where(level: 1): it => {
    let t = lo-tekst(it.body)
    let i = t.position(": ")
    let nr = if i == none { t } else { t.slice(0, i) }
    let rest = if i == none { none } else { t.slice(i + 2) }
    // Roleg overskrift som på nettsida. Sideskiftet før Del 2 kjem frå lf.lua.
    block(width: 100%, above: 1.8em, below: 1.1em, breakable: false, sticky: true)[
      #set par(justify: false)
      #text(font: heading-family, weight: 700, size: 20pt, fill: lo.ink-strong, tracking: -0.02em)[#nr#if rest != none [:]]
      #if rest != none [
        #text(font: heading-family, weight: 600, size: 20pt, fill: lo.muted, tracking: -0.02em)[#rest]
      ]
    ]
  }

  // ── Oppgåve: tynn linje under, som på nettsida ─────────────
  show heading.where(level: 2): it => block(above: 1.7em, below: 0.9em, breakable: false, sticky: true)[
    #set par(justify: false, leading: 0.3em)
    #text(font: heading-family, weight: 700, size: 14pt, fill: lo.ink-strong, tracking: -0.01em)[#it.body]
    #v(0.4em, weak: true)
    #line(length: 100%, stroke: 0.5pt + lo.border-strong)
  ]

  show heading.where(level: 3): it => block(above: 1.3em, below: 0.75em, breakable: false, sticky: true)[
    #set par(justify: false)
    #text(font: heading-family, weight: 700, size: 11.5pt, fill: lo.ink-strong, tracking: -0.01em)[#it.body]
  ]

  show heading.where(level: 4): it => block(above: 1.1em, below: 0.5em)[
    #text(font: font, weight: 700, size: fontsize, fill: lo.ink)[#it.body]
  ]

  // ── Kode ───────────────────────────────────────────────────
  // Utan ligaturar, så >= og != står slik elevane skriv dei
  show raw: set text(font: codefont, features: (calt: 0), ligatures: false)
  show raw.where(block: true): set text(size: 8.5pt, fill: lo.ink)
  // Kodeblokker utan språk (t.d. utskrift) får same boks som Skylighting-blokkene
  show raw.where(block: true): it => lo-codeblock(it)
  // Innebygd kode: lys boks. Lange bitar må kunne bryte linja og får difor
  // ei samanhengande flate utan boks.
  show raw.where(block: false): it => {
    set text(size: 0.86em, fill: lo.ink-strong)
    if it.text.len() <= 38 {
      box(fill: lo.subtle, inset: (x: 3pt), outset: (y: 3pt), radius: 4pt, it)
    } else {
      highlight(fill: lo.subtle, radius: 0pt, top-edge: "ascender", bottom-edge: "descender", it)
    }
  }

  // Linjenummer på Python-kode (ikkje på utskrifta frå koden), som på nettsida
  show raw.where(block: true, lang: "python"): it => {
    show raw.line: l => {
      box(width: 1.6em, align(right, text(fill: lo.muted, size: 7pt)[#l.number]))
      h(0.9em)
      l.body
    }
    it
  }

  show link: it => {
    set text(fill: lo.link)
    if type(it.dest) == str { underline(offset: 1.6pt, stroke: 0.5pt + lo.link, it) } else { it }
  }

  // ── Toppband på side 1: sand med rutepapir, ordmerke, tittel og metalinje ──
  // Resten av dokumentet er kvitt og roleg.
  if title != none {
    pad(x: -mx, top: -mtop)[
      #block(width: 100%, fill: lo.sand, stroke: (bottom: 0.75pt + lo.border))[
      #block(width: 100%, fill: lo-rutepapir, inset: (x: mx, top: 1.3cm, bottom: 0.9cm), above: 0pt, below: 0pt)[
        #place(top + right, dy: -0.3cm, lo-ordmerke(14pt))
        #set par(justify: false, leading: 0.45em)
        #text(font: heading-family, weight: 700, size: 26pt, fill: lo.ink-strong, tracking: -0.03em)[#title]
        #if subtitle != none {
          v(-2pt)
          text(font: font, size: 13pt, fill: lo.muted)[#subtitle]
        }
        #v(10pt)
        #set text(font: codefont, size: 8pt, fill: lo.muted)
        #let meta = ()
        #if authors != none { for a in authors { meta.push(a.name) } }
        #if date != none { meta.push(date) }
        #meta.push[lektorodd.no/lf]
        // Komma mellom felta (ikkje midtprikk eller strek)
        #meta.join(", ")
      ]
      ]
    ]
    v(0.6cm)
  }

  if toc {
    let title = if toc_title == none { auto } else { toc_title }
    block(above: 0em, below: 2em)[#outline(title: title, depth: toc_depth, indent: toc_indent)]
  }

  if cols == 1 { doc } else { columns(cols, doc) }
}

// ── Tabellar ────────────────────────────────────────────────
// Fyller breidda. Overskriftsrada i Inter halvfeit på lys grå flate.
#set table(inset: 6pt, stroke: 0.5pt + lo.border-strong)
#show table: set text(size: 9.5pt)
#show table: it => {
  let has-header = it.children.any(c => c.func() == table.header)
  if it.at("label", default: none) == <lo-table-done> {
    show table.cell.where(y: 0): set text(weight: 600, fill: lo.ink-strong) if has-header
    it
  } else {
    // Byggjer tabellen på nytt éin gong: full breidd og farga overskriftsrad
    let fields = it.fields()
    let children = fields.remove("children")
    let cols = it.columns
    let n = if type(cols) == int { cols } else if type(cols) == array { cols.len() } else { 1 }
    let all-auto = if type(cols) == int { true } else if type(cols) == array { cols.all(c => c == auto) } else { false }
    if all-auto and n > 1 { fields.columns = (1fr,) * n }
    if has-header { fields.fill = (x, y) => if y == 0 { lo.subtle } else { none } }
    [#table(..fields, ..children)<lo-table-done>]
  }
}
