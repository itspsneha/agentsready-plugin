#!/usr/bin/env bash
# Score a site's agent readiness with AgentsReady and print the fixes.
# Usage: bash scripts/check.sh example.com [recommend|buy|signup|api|personal] [--fresh]
# --fresh skips the 24-hour cache (use it after deploying fixes). Set AGENTSREADY_API_KEY for more fresh scans.
set -euo pipefail
domain="${1:?Usage: check.sh example.com [job] [--fresh]}"
job="" fresh=""
for arg in "${@:2}"; do
  if [ "$arg" = "--fresh" ]; then fresh=1; else job="$arg"; fi
done
url="https://agentsready.dev/api/check?domain=${domain}${job:+&job=${job}}${fresh:+&fresh=1}"
auth=()
[ -n "${AGENTSREADY_API_KEY:-}" ] && auth=(-H "Authorization: Bearer ${AGENTSREADY_API_KEY}")
json="$(curl -sS --fail-with-body --max-time 120 ${auth[@]+"${auth[@]}"} "$url")" || { echo "Check failed for ${domain}: ${json:-no response}" >&2; exit 1; }
if command -v jq >/dev/null 2>&1; then
  echo "$json" | jq -r '"\(.domain): \(.score)/100 (\(.level)) for \"\(.job_name)\". Core \(.core), job \(.job_points)." , (if .cached then "Saved result from \(.scanned_at // "the last 24 hours"). Add --fresh after deploying fixes." else "Fresh scan." end), "", "Fixes, biggest first:", (.fixes[] | "- [\(.points)] \(.check): \(.fix)"), "", "Full report: \(.report)"'
else
  echo "$json"
fi
