# CV in Typst

A standalone Typst version of the one-page CV, matching the Chrome-rendered PDF from onepg.

```bash
typst compile --ignore-system-fonts --font-path typst/fonts typst/cv.typ
```

This writes `typst/cv.pdf`. `--ignore-system-fonts` makes sure only the bundled fonts are used, so a missing font shows up as a warning instead of a silent fallback.

- `cv.typ`: layout. Sizes, line heights, spacing and colours are variables at the top. `k` is the overall scale (0.8763 is the value onepg's autofit picked); lower it if new content spills onto a second page.
- `resume.yml`: content, in the same schema as `data/*.yml`. To use a different file, pass `--input data=<path relative to cv.typ>`.
- `fonts/`: Inter (variable, opsz + wght) and Poppins 4.004 Medium/SemiBold from Google Fonts, both under SIL OFL 1.1 (see `OFL-*.txt`).
- `icons/`: Font Awesome Free 6.4.2 SVGs (CC BY 4.0).
