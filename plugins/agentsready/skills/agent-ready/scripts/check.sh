#!/usr/bin/env bash
# Score a site's agent readiness with AgentsReady and print the fixes.
# Usage: bash scripts/check.sh example.com [recommend|buy|signup|api]
set -euo pipefail
domain="${1:?Usage: check.sh example.com [job]}"
job="${2:-}"
url="https://agentsready.dev/api/check?domain=${domain}${job:+&job=${job}}"
json="$(curl -fsS --max-time 120 "$url")" || { echo "Check failed for ${domain}" >&2; exit 1; }
if command -v jq >/dev/null 2>&1; then
  echo "$json" | jq -r '"\(.domain): \(.score)/100 (\(.level)) for \"\(.job_name)\". Core \(.core), job \(.job_points)." , "", "Fixes, biggest first:", (.fixes[] | "- [\(.points)] \(.check): \(.fix)"), "", "Full report: \(.report)"'
else
  echo "$json"
fi
