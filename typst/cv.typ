// Timur Ganiev — CV.
// Compile from the repo root:
//   typst compile --ignore-system-fonts --font-path typst/fonts typst/cv.typ
// Content comes from resume.yml next to this file (override with
// `--input data=<path relative to this file>`).

#let data = yaml(sys.inputs.at("data", default: "resume.yml"))

// ---------------------------------------------------------------------------
// Tunables. Lengths are CSS pixels (1px = 0.75pt) so they line up with the
// old HTML/CSS template. `k` scales the sizes the way onepg's autofit did;
// raise or lower it if content grows or shrinks so the page stays full.
// ---------------------------------------------------------------------------
#let px = 0.75pt
#let k = 0.8763

#let fs = (
  base: 13 * k * px,
  name: 48 * k * px,
  section: 20 * k * px,
  heading: 16 * k * px,
  dates: 12 * k * px,
  contact: 10 * k * px,
  contact-icon: 13.6 * px,
)
#let line-height = calc.max(1.15, 1.34 * k)       // body / headings
// Bullet and summary lines measured in the Chrome PDF: whole px, not the
// 12.53px / 15.26px the CSS asked for.
#let bullet-line-height = 13 * px // bullets, education detail
#let summary-line-height = 15 * px
#let skills-line-height = 1.3
#let section-spacing = 16 * k * px
#let skills-spacing = calc.max(1, 4 * k) * px
#let entry-gap = 7 * px
// Small offsets measured against the Chrome PDF that the CSS box model alone
// does not explain (Chrome's line boxes for these rows came out taller).
#let header-extra = 2.8 * px      // below the name/contact header
#let role-header-extra = 0.8 * px // below each company/role/dates row
#let entry-extra = 0.55 * px      // between entries

#let colors = (
  body: rgb("#3b3e4a"),
  name: rgb("#151517"),
  section: rgb("#0d0e11"),
  rule: rgb("#0b0b0c"),
  company: rgb("#0f1012"),
  title: rgb("#4a4d5a"),
  muted: rgb("#5a5d6a"),
  summary: rgb("#535666"),
  bullet: rgb("#4f5260"),
  icon: rgb("#1f1f21"),
)

// Font vertical metrics (hhea ascender / descender, in em), used to turn a
// CSS line-height into Typst text edges.
#let inter = (asc: 1984 / 2048, desc: 494 / 2048)
#let poppins = (asc: 1.05, desc: 0.35)

// Text edges so each line box is `lh` × size tall, with the half-leading split
// above and below like CSS. `lh` is a ratio of the font size or a length.
#let edges(lh, m, s) = {
  let line = if type(lh) == length { lh } else { lh * s }
  let half = (line - (m.asc + m.desc) * s) / 2
  (top-edge: m.asc * s + half, bottom-edge: -(m.desc * s + half))
}

#let sans(lh: line-height, size: fs.base, ..args, body) = text(
  font: "Inter", size: size, ..edges(lh, inter, size), ..args, body,
)
#let display(lh: line-height, size: fs.base, ..args, body) = text(
  font: "Poppins", size: size, ..edges(lh, poppins, size), ..args, body,
)

#let icon(name, height, fill: colors.icon) = {
  let svg = read("icons/" + name + ".svg").replace("<path ", "<path fill=\"" + fill.to-hex() + "\" ")
  image(bytes(svg), format: "svg", height: height)
}

#let url(value) = if value.starts-with("http") { value } else { "https://" + value }
#let date-range(d) = d.start + " – " + d.end

// ---------------------------------------------------------------------------
// Page
// ---------------------------------------------------------------------------
#set document(title: data.personal.name + " Resume", author: data.personal.name)
// Chrome snapped the 10mm / 12mm margins to whole CSS px.
#set page(paper: "us-letter", margin: (x: 37 * px, y: 45 * px))
#set par(leading: 0pt, spacing: 0pt, justify: false)
#set block(spacing: 0pt)
#set text(
  font: "Inter", weight: 300, size: fs.base, fill: colors.body,
  // CSS resolves the body letter-spacing at the body size and inherits it as
  // a fixed length, so headings get the same absolute tracking.
  tracking: -0.012 * fs.base, lang: "en", ..edges(line-height, inter, fs.base),
)

// Everything sits 2px in from the right edge, like the print padding.
#let content-width = 100% - 2 * px

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------
#let contact-link(icon-name, label, target) = link(target, box(stack(
  dir: ltr,
  spacing: 0pt,
  box(width: fs.contact-icon, height: fs.contact-icon, align(center + horizon,
    icon(icon-name, fs.contact-icon))),
  h(2 * px + 6 * px),
  box(height: fs.contact-icon, align(horizon,
    sans(size: fs.contact, tracking: -0.002em, label))),
)))

#let header = {
  let p = data.personal
  let cells = (
    contact-link("envelope", p.email, "mailto:" + p.email),
    contact-link("github", p.github, url(p.github)),
    contact-link("linkedin", p.linkedin, url(p.linkedin)),
    contact-link("globe", p.personal_site, url(p.personal_site)),
  )
  let contact = context {
    // Grid of two equal columns, each as wide as the widest cell.
    let w = calc.max(..cells.map(c => measure(c).width))
    grid(columns: (w, w), column-gutter: 18 * px, row-gutter: 6 * px, ..cells)
  }
  block(width: content-width, inset: (bottom: 10 * px + header-extra), below: 4 * px, grid(
    columns: (auto, 1fr, auto),
    align: horizon,
    display(size: fs.name, weight: 600, tracking: -0.015em, fill: colors.name, p.name),
    [],
    contact,
  ))
}

// ---------------------------------------------------------------------------
// Sections and entries
// ---------------------------------------------------------------------------
#let section(title, first: false, body) = block(width: content-width, above: if first { 0pt } else { section-spacing })[
  #display(lh: 1.05, size: fs.section, weight: 600, tracking: 0.015em, fill: colors.section, title)
  // A CSS border takes up space (a Typst stroke would not), so draw the rule as a box.
  #block(above: 2 * px, width: 100%, height: 1.4 * px, fill: colors.rule)
  #block(above: 7 * px, body)
]

// Company/role/dates row: baseline-aligned, dates pushed right.
#let role-header(name, title, dates, top: 1 * px) = pad(top: top, bottom: role-header-extra, par({
  name
  h(8 * px)
  sans(lh: 1.1, size: fs.heading, weight: 500, tracking: -0.006em, fill: colors.title, title)
  h(1fr)
  // Chrome had no Inter italic loaded and slanted the upright face, so do the same.
  box(skew(ax: -14deg, origin: bottom + center, sans(lh: 1.1, size: fs.dates, weight: 400, fill: colors.muted, dates)))
}))

#let company(body, fill: colors.company) = display(lh: 1.1, size: fs.heading, weight: 600, fill: fill, body)

#let bullets(items) = pad(top: 2 * px, stack(spacing: 2 * px, ..items.map(item => {
  let d = 4.2 * px
  pad(left: 18 * px, sans(lh: bullet-line-height, fill: colors.bullet, {
    box(width: 0pt, place(
      dx: -12 * px - d / 2,
      dy: -0.273 * fs.base - d / 2,
      circle(radius: d / 2, fill: colors.bullet, stroke: none),
    ))
    item
  }))
})))

#let entries(body) = stack(spacing: entry-gap + entry-extra, ..body)

// ---------------------------------------------------------------------------
// Document
// ---------------------------------------------------------------------------
#header

#section("Summary", first: true,
  par(sans(lh: summary-line-height, fill: colors.summary, data.summary.trim())))

#section("Experience", entries(data.experience.map(job => stack(spacing: 6 * px,
  ..job.roles.map(role => {
    role-header(company(job.company), role.title, date-range(role.dates))
    bullets(role.bullets)
  }),
))))

#section("Projects", entries(data.projects.map(p => {
  let links = p.at("links", default: (:))
  let target = links.at("website", default: links.at("github", default: none))
  let name = if target == none { company(p.name) } else {
    // Linked project names inherit the body colour (`.project-name-link`).
    link(url(target), {
      company(p.name, fill: colors.body)
      " "
      h(2 * px)
      box(icon("link", 0.75 * fs.heading, fill: colors.muted))
    })
  }
  role-header(name, p.description, date-range(p.dates), top: 0pt)
  bullets(p.bullets)
})))

#section("Education", entries(data.education.map(e => {
  role-header(company(e.institution), e.degree, date-range(e.dates))
  for b in e.at("bullets", default: ()) {
    pad(top: 4 * px, par(sans(lh: bullet-line-height, fill: colors.bullet, b)))
  }
})))

#section("Skills", stack(spacing: skills-spacing, ..data.skills.map(s => grid(
  columns: (200 * px + 8 * px, 1fr),
  display(size: fs.base, weight: 500, tracking: -0.003em, fill: colors.body, s.category),
  sans(lh: skills-line-height, fill: colors.bullet, s.items.join(", ")),
))))
