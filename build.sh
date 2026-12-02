#!/bin/sh
# Builds every resume variant from source. Never edit the \onepage flag by hand.
#
#   main.tex     (EN master)  -> resume-en-1page, resume-en-2page
#   main-id.tex  (ID master)  -> resume-id-1page, resume-id-2page
#
# Emits, per variant:
#   resume-<lang>-<pages>.pdf   the compiled output
#   latex/resume-<lang>-<pages>.tex   standalone source, flag baked in (upload to Overleaf)
# Masters stay at their default flag; the generated .tex files are throwaway copies.
set -e
cd "$(dirname "$0")"
T=${TECTONIC:-$HOME/.local/opt/tectonic/tectonic}
mkdir -p latex

for pair in main.tex:en main-id.tex:id; do
  src=${pair%%:*}; tag=${pair##*:}
  for v in true:1page false:2page; do
    flag=${v%%:*}; out=${v##*:}
    sed "s/^\\\\onepage\(true\|false\)$/\\\\onepage$flag/" "$src" > ._build.tex
    $T -X compile ._build.tex > /tmp/resume-build.log 2>&1 || { echo "$tag-$out FAILED"; grep -E '^error' /tmp/resume-build.log | head -5; exit 1; }
    cp ._build.pdf "Muhammad_Faiz_Assariy_resume-$tag-$out.pdf"
    cp ._build.tex "latex/Muhammad_Faiz_Assariy_resume-$tag-$out.tex"
    printf '%-24s %s pp\n' "Muhammad_Faiz_Assariy_resume-$tag-$out.pdf" "$(pdfinfo "Muhammad_Faiz_Assariy_resume-$tag-$out.pdf" | awk '/^Pages/{print $2}')"
  done
done
rm -f ._build.tex ._build.pdf
