#!/bin/sh
# Builds all resume variants from source. Never edit the \onepage flag by hand.
#   main.tex     -> resume-en-1page.pdf, resume-en-2page.pdf
#   main-id.tex  -> resume-id-1page.pdf, resume-id-2page.pdf
set -e
cd "$(dirname "$0")"
T=${TECTONIC:-$HOME/.local/opt/tectonic/tectonic}

for pair in main.tex:en main-id.tex:id; do
  src=${pair%%:*}; tag=${pair##*:}
  for v in true:1page false:2page; do
    flag=${v%%:*}; out=${v##*:}
    sed "s/^\\\\onepage\(true\|false\)$/\\\\onepage$flag/" "$src" > ._build.tex
    $T -X compile ._build.tex > /tmp/resume-build.log 2>&1 || { echo "$tag-$out FAILED"; grep -E '^error' /tmp/resume-build.log | head -5; exit 1; }
    cp ._build.pdf "resume-$tag-$out.pdf"
    printf '%-22s %s pp\n' "resume-$tag-$out.pdf" "$(pdfinfo "resume-$tag-$out.pdf" | awk '/^Pages/{print $2}')"
  done
done
rm -f ._build.tex ._build.pdf
