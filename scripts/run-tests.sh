#!/usr/bin/env bash
# Tests rapides (Git Bash, Linux ou pipeline) : répartition et sécurité DB.
# Usage : ./scripts/run-tests.sh dev
set -euo pipefail
ENV="${1:-dev}"
DIR="environments/${ENV}"

URL=$(terraform -chdir="$DIR" output -raw app_url)
DB=$(terraform -chdir="$DIR" output -raw db_endpoint)

echo "== Test d'accès Web et de répartition : $URL"
for i in $(seq 1 15); do
  curl -s --max-time 5 "$URL" | grep -o 'i-[0-9a-f]*' | head -1 || echo "erreur"
  sleep 0.3
done | sort | uniq -c

echo "== Test sécurité DB : ${DB}"
HOST="${DB%%:*}"; PORT="${DB##*:}"
if timeout 5 bash -c "</dev/tcp/${HOST}/${PORT}" 2>/dev/null; then
  echo "ECHEC : base joignable depuis Internet"; exit 1
else
  echo "OK : accès refusé depuis Internet"
fi
