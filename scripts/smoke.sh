#!/usr/bin/env bash
# Usage: smoke.sh <base_url> <fichier_resultat>
# Sortie: PASSED (exit 0) ou FAILED (exit 1) + détail par cas dans le fichier.
BASE_URL="${1:-http://localhost:3000}"
OUT="${2:-smoke-result.txt}"
: > "$OUT"
FAIL=0

check() { # nom, chemin, code_attendu, texte_attendu
  local name="$1" path="$2" code="$3" text="$4"
  local body status
  body=$(curl -s -m 5 -w '\n%{http_code}' "$BASE_URL$path" || true)
  status=$(echo "$body" | tail -n1)
  body=$(echo "$body" | sed '$d')
  if [ "$status" = "$code" ] && echo "$body" | grep -q "$text"; then
    echo "[PASSED] $name ($path -> $status)" | tee -a "$OUT"
  else
    echo "[FAILED] $name ($path -> $status, attendu $code)" | tee -a "$OUT"
    FAIL=1
  fi
}

# Attente du démarrage (10 essais)
for i in $(seq 1 10); do
  curl -s -m 2 -o /dev/null "$BASE_URL/" && break
  sleep 1
done

check "Page d'accueil"  "/"        200 "Hello DevOps"
check "Health check"    "/health"  200 '"ok"'
check "Version"         "/version" 200 "version"
check "Route inconnue"  "/nope"    404 "not found"

if [ $FAIL -eq 0 ]; then echo "SMOKE RESULT: PASSED" | tee -a "$OUT"; exit 0
else echo "SMOKE RESULT: FAILED" | tee -a "$OUT"; exit 1; fi
