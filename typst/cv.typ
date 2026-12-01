// Timur Ganiev — CV.
// Compile from the repo root:
//   typst compile --ignore-system-fonts --font-path typst/fonts typst/cv.typ
// Content comes from resume.yml next to this file (override with
// `--input data=<path relative to this file>`). Other inputs:
//   --input k=0.9        overall scale (typst/build.sh picks it to fill the page)
//   --input tags=ml,api  keep only bullets tagged with one of these (plus untagged ones)

#let data = yaml(sys.inputs.at("data", default: "resume.yml"))
#let tags = sys.inputs.at("tags", default: "").split(",").map(str.trim).filter(t => t != "")

// Bullets are strings or `{text, tags}`. With a tag filter, keep strings,
// untagged objects and objects sharing a tag (same rule as onepg --tags).
#let keep(b) = (
  tags.len() == 0 or type(b) == str or b.at("tags", default: ()).len() == 0
    or b.tags.any(t => t in tags)
)
#let bullet-texts(items) = (
  (if items == none { () } else { items }).filter(keep).map(b => if type(b) == str { b } else { b.text })
)

// ---------------------------------------------------------------------------
// Tunables. Lengths are CSS pixels (1px = 0.75pt) so they line up with the
// old HTML/CSS template. `k` scales the sizes the way onepg's autofit did;
// the default is what onepg picked for resume.yml. build.sh searches it.
// ---------------------------------------------------------------------------
#let px = 0.75pt
#let k = float(sys.inputs.at("k", default: "0.8763"))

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
#let rich(s) = {
  let pat = regex("\[([^\]]+)\]\((https?://[^)]+)\)")
  let ms = s.matches(pat)
  if ms.len() == 0 { return s }
  let out = ()
  let pos = 0
  for m in ms {
    if m.start > pos { out.push(s.slice(pos, m.start)) }
    let label = m.captures.at(0)
    let href = m.captures.at(1)
    out.push(link(href, underline(stroke: 0.45pt + colors.muted, offset: 1.8pt, text(fill: colors.company, weight: 400, label))))
    pos = m.end
  }
  if pos < s.len() { out.push(s.slice(pos)) }
  out.join()
}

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
#let contact-link(icon-name, label, target) = (if target == none { x => x } else { x => link(target, x) })(box(stack(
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
  // Blank fields (e.g. `phone: ""`) are skipped.
  let has(key) = p.at(key, default: none) not in (none, "")
  let cells = (
    if has("email") { contact-link("envelope", p.email, "mailto:" + p.email) },
    if has("github") { contact-link("github", p.github, url(p.github)) },
    if has("linkedin") { contact-link("linkedin", p.linkedin, url(p.linkedin)) },
    if has("personal_site") { contact-link("globe", p.personal_site, url(p.personal_site)) },
    if has("phone") { contact-link("phone", p.phone, "tel:" + p.phone.replace(" ", "")) },
    if has("location") { contact-link("location-dot", p.location, none) },
  ).filter(c => c != none)
  let contact = context {
    // Grid of two equal columns, each as wide as the widest cell.
    let w = calc.max(0pt, ..cells.map(c => measure(c).width))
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

#let bullets(items) = if items.len() > 0 { pad(top: 2 * px, stack(spacing: 2 * px, ..items.map(item => {
  let d = 4.2 * px
  pad(left: 18 * px, sans(lh: bullet-line-height, fill: colors.bullet, {
    box(width: 0pt, place(
      dx: -12 * px - d / 2,
      dy: -0.273 * fs.base - d / 2,
      circle(radius: d / 2, fill: colors.bullet, stroke: none),
    ))
    rich(item)
  }))
}))) }

#let entries(body) = stack(spacing: entry-gap + entry-extra, ..body)

// ---------------------------------------------------------------------------
// Document
// ---------------------------------------------------------------------------
#header

// Sections missing from the YAML (or left empty) are skipped; the first one
// drawn sits directly under the header.
#let present(key) = data.at(key, default: none) not in (none, "", ())
#let first-section = ("summary", "experience", "projects", "education", "skills").find(present)
#let section-for(key, title, body) = if present(key) { section(title, first: key == first-section, body) }

#section-for("summary", "Summary",
  par(sans(lh: summary-line-height, fill: colors.summary, rich(str(data.at("summary", default: "")).trim()))))

#section-for("experience", "Experience", entries(data.at("experience", default: ()).map(job => stack(
  // Later roles at the same company: 6px above in the CSS, which replaces
  // (not adds to) the 1px every role header has.
  spacing: 5 * px,
  ..job.roles.map(role => {
    role-header(company(job.company), role.title, date-range(role.dates))
    bullets(bullet-texts(role.at("bullets", default: ())))
  }),
))))

#section-for("projects", "Projects", entries(data.at("projects", default: ()).map(p => {
  let links = p.at("links", default: (:))
  if links == none { links = (:) }
  // The name links to the website when there is one, else to GitHub. A
  // project with both also gets a GitHub mark that links to the repo.
  let website = links.at("website", default: none)
  let github = links.at("github", default: none)
  let mark(kind) = box(icon(kind, 0.75 * fs.heading, fill: colors.muted))
  let (target, kind) = if website != none { (website, "link") }
    else if github != none { (github, "github") }
    else { (none, none) }
  let name = if target == none { company(p.name) } else {
    // Linked project names inherit the body colour (`.project-name-link`).
    link(url(target), {
      company(p.name, fill: colors.body)
      " "
      h(2 * px)
      mark(kind)
    })
    if website != none and github != none {
      h(5 * px)
      link(url(github), mark("github"))
    }
  }
  role-header(name, p.at("description", default: ""), date-range(p.dates), top: 0pt)
  bullets(bullet-texts(p.at("bullets", default: ())))
})))

#section-for("education", "Education", entries(data.at("education", default: ()).map(e => {
  role-header(company(e.institution), e.at("degree", default: ""), date-range(e.dates))
  for b in bullet-texts(e.at("bullets", default: ())) {
    pad(top: 4 * px, par(sans(lh: bullet-line-height, fill: colors.bullet, b)))
  }
})))

#section-for("skills", "Skills", stack(spacing: skills-spacing, ..data.at("skills", default: ()).map(s => grid(
  columns: (200 * px + 8 * px, 1fr),
  display(size: fs.base, weight: 500, tracking: -0.003em, fill: colors.body, s.category),
  sans(lh: skills-line-height, fill: colors.bullet, s.items.join(", ")),
))))

// Marks where the content ends; build.sh reads its position to check the fill.
#metadata("end") <cv-end>
