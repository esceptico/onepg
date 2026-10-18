# CV in Typst

A standalone Typst version of the one-page CV, matching the Chrome-rendered PDF from onepg. Needs Typst 0.15 or newer.

## Build

```bash
typst/build.sh                           # typst/resume.yml -> typst/cv.pdf
typst/build.sh data/resume-foo.yml       # any YAML -> typst/cv.pdf
typst/build.sh -o foo.pdf data/foo.yml   # choose the output file
typst/build.sh -o out/ data/*.yml        # several files -> out/<name>.pdf
typst/build.sh -t ml,backend data/foo.yml
```

`build.sh` does what onepg's autofit did: it binary-searches the largest scale `k` up to 1 that keeps everything on one page, then prints the chosen `k` and how much space is left under the last line. It finds the end of the content through the `<cv-end>` label at the bottom of `cv.typ`. Content that fits at `k = 1` is left at the design size; `-m 1.1` lets the search go past 1 to fill the page. The build fails if Typst prints any warning, since with `--ignore-system-fonts` a missing font or glyph shows up as one.

Plain `typst compile` also works and uses the default `k` (0.8763, the value onepg picked for `resume.yml`):

```bash
typst compile --ignore-system-fonts --font-path typst/fonts typst/cv.typ
```

Inputs (`--input name=value`):

- `data`: the YAML file, relative to `cv.typ`. Defaults to `resume.yml`. For a file outside `typst/`, give an absolute path and add `--root /` (`build.sh` does this for you).
- `k`: the overall scale.
- `tags`: comma-separated tags. Only bullets tagged with one of them are kept, plus plain-string and untagged bullets (same rule as `onepg --tags`).

## YAML

The same schema as onepg (see the repo README). Besides the basics, it handles:

- bullets as plain strings or as `{text, tags}`, in experience, projects and education;
- `personal.phone` and `personal.location`, shown after the other contact links (blank values are skipped);
- several roles under one company;
- projects linking to a website (link icon), only GitHub (GitHub icon), or nothing;
- education with or without bullets;
- a missing or empty `summary`, `experience`, `projects`, `education` or `skills` section, which is left out.

## Files

- `cv.typ`: layout. Sizes, line heights, spacing and colours are variables at the top; the spacing values were measured against Chrome's output.
- `build.sh`: the fit-to-one-page wrapper described above.
- `resume.yml`: the default content.
- `fonts/`: Inter (variable, opsz + wght) and Poppins 4.004 Medium/SemiBold from Google Fonts, both under SIL OFL 1.1 (see `OFL-*.txt`).
- `icons/`: Font Awesome Free 6.4.2 SVGs (CC BY 4.0).
