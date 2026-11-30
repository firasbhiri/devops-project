PIPE="${1:-pipeline}"; BID="${2:-0}"; REF="${3:-n/a}"
R=artifacts/pipeline-report.md
mkdir -p artifacts
{
  echo "# Rapport de pipeline : $PIPE"
  echo ""
  echo "- Build : #$BID"
  echo "- Référence Git : $REF"
  echo "- Date : $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  echo ""
  echo "| Runtime | Build | Run | Smoke | Statut global |"
  echo "|---|---|---|---|---|"
  for d in artifacts/node-*; do
    [ -d "$d" ] || continue
    v=${d##*node-}
    b=$(grep -o 'BUILD: [A-Z]*' "$d/status.txt" 2>/dev/null | cut -d' ' -f2); b=${b:-N/A}
    r=$(grep -o 'RUN: [A-Z]*'   "$d/status.txt" 2>/dev/null | cut -d' ' -f2); r=${r:-N/A}
    s=$(grep -o 'SMOKE: [A-Z]*' "$d/status.txt" 2>/dev/null | cut -d' ' -f2); s=${s:-N/A}
    g=PASSED
    if [ "$b" != "PASSED" ] || [ "$r" != "PASSED" ] || [ "$s" != "PASSED" ]; then
    g=FAILED
    fi
    echo "| Node $v | $b | $r | $s | **$g** |"
  done
} > "$R"
cat "$R"
