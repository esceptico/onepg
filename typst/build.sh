#!/usr/bin/env bash
# Build the CV with the scale `k` picked so the content fills one page.
#
#   typst/build.sh                          typst/resume.yml -> typst/cv.pdf
#   typst/build.sh data/foo.yml             -> typst/cv.pdf
#   typst/build.sh -o foo.pdf data/foo.yml
#   typst/build.sh -o out/ data/*.yml       one PDF per file, named after it
#   typst/build.sh -t ml,api data/foo.yml   only bullets with these tags
#   typst/build.sh -m 1.1 data/foo.yml      allow growing past the design size
#
# Like onepg's autofit, it binary-searches the largest k <= 1 (or -m) that
# keeps everything on one page. Needs typst >= 0.15.
set -euo pipefail
export LC_ALL=C # decimal points, not commas

here=$(cd "$(dirname "$0")" && pwd)
tags=""
out=""
max=1
while getopts "t:o:m:h" opt; do
  case $opt in
    t) tags=$OPTARG ;;
    o) out=$OPTARG ;;
    m) max=$OPTARG ;;
    *) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[ $# -eq 0 ] && set -- "$here/resume.yml"

lo_limit=0.5 # give up below this; the page would be unreadable anyway
steps=14     # (max - 0.5) / 2^14 < 1e-4 for max up to 2

typst_args=(--root / --ignore-system-fonts --font-path "$here/fonts")

# Prints "<page of the end marker> <its y in pt>" for a given k.
measure() {
  typst eval "${typst_args[@]}" --input "data=$data" --input "tags=$tags" --input "k=$1" \
    --in "$here/cv.typ" \
    '(query(<cv-end>).first().location().page(), query(<cv-end>).first().location().position().y.pt())' \
    2>/dev/null | tr -d '[] ' | tr ',' ' '
}
fits() { [ "$(measure "$1" | cut -d' ' -f1)" = 1 ]; }
calc() { awk "BEGIN { printf \"%.6f\", $1 }"; }

build() {
  data=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
  local pdf=$2 k lo hi mid
  if fits "$max"; then
    k=$max
  else
    lo=$lo_limit hi=$max
    if ! fits "$lo"; then
      echo "$1: does not fit on one page even at k=$lo_limit" >&2
      return 1
    fi
    for _ in $(seq "$steps"); do
      mid=$(calc "($lo + $hi) / 2")
      if fits "$mid"; then lo=$mid; else hi=$mid; fi
    done
    # Round down to 4 places so the value is short and still fits.
    k=$(awk "BEGIN { printf \"%.4f\", int($lo * 10000) / 10000 }")
  fi

  local warnings
  warnings=$(typst compile "${typst_args[@]}" --input "data=$data" --input "tags=$tags" --input "k=$k" \
    "$here/cv.typ" "$pdf" 2>&1) || { echo "$warnings" >&2; return 1; }
  if [ -n "$warnings" ]; then
    echo "$warnings" >&2
    echo "$1: typst printed warnings (missing font or glyph?)" >&2
    return 1
  fi

  # Gap between the last line and the bottom margin (US Letter, 45px margin).
  local y gap
  y=$(measure "$k" | cut -d' ' -f2)
  gap=$(awk "BEGIN { printf \"%.1f\", 792 - 45 * 0.75 - $y }")
  echo "$pdf: k=$k, $gap pt free at the bottom"
}

if [ $# -gt 1 ] || [[ $out == */ ]]; then
  dir=${out:-$here/out/}
  mkdir -p "$dir"
  status=0
  for f in "$@"; do
    build "$f" "${dir%/}/$(basename "${f%.*}").pdf" || status=1
  done
  exit $status
fi
build "$1" "${out:-$here/cv.pdf}"
