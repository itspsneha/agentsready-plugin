# AgentsReady plugin for Claude Code

Free, open-source AEO audit and agent-readiness toolkit for Claude Code. Powered by the free remote AgentsReady MCP server (`https://agentsready.dev/mcp`, no API key required).

## What our scans found

Real numbers from AgentsReady public datasets. Every row links to its source page and scan date.

| Metric | Finding | Source | As of |
| --- | --- | --- | --- |
| Average readiness score on **ARS v1** (1,846 reachable of 2,000 scanned sites) | **41.1 / 100** (median 36) | [agentsready.dev/benchmark](https://agentsready.dev/benchmark) | as of 11 Oct 2026 |
| Developer platforms where an agent can get an API key with no human | **9 of 64** (56 of 64 require email verification) | [agentsready.dev/benchmark](https://agentsready.dev/benchmark) | as of 11 Oct 2026 |
| Company sites blocking AI agents with a bot wall | **202 of 1,846 (10.9%)** | [agentsready.dev/benchmark](https://agentsready.dev/benchmark) | as of 11 Oct 2026 |
| Company sites publishing `llms.txt` | **918 of 1,846 (49.7%)** | [agentsready.dev/benchmark](https://agentsready.dev/benchmark) | as of 11 Oct 2026 |
| Company sites with under 1,000 characters in raw HTML (independent total) | **322 of 1,846 (17.4%)** | [agentsready.dev/agentic-search](https://agentsready.dev/agentic-search) | as of 11 Oct 2026 |
| Company sites publishing a sitemap (independent total) | **1,490 of 1,846 (80.7%)** | [agentsready.dev/agentic-search](https://agentsready.dev/agentic-search) | as of 11 Oct 2026 |
| Software vendors with `lastmod` dates in their sitemap | **130 of 213 (61.0%)** | [agentsready.dev/agentic-search](https://agentsready.dev/agentic-search) | as of 24 Nov 2026 |
| Software vendors serving markdown to agents | **67 of 213** (median **97.8%** smaller than HTML) | [agentsready.dev/agentic-search](https://agentsready.dev/agentic-search) | as of 24 Nov 2026 |

*Note: The 41.1 / 100 average uses the published [ARS v1](https://agentsready.dev/standard#ars-v1) developer index rubric (live scans use the newer 60 core + 40 job model). The 1,846-site rows sourced to [`/agentic-search`](https://agentsready.dev/agentic-search) above report independent totals across all reachable sites, whereas the pipeline table on `/agentic-search` shows the cumulative funnel where each row keeps only sites that passed every step above it.*

## Install

```text
/plugin marketplace add itspsneha/agentsready-plugin
/plugin install agentsready@agentsready
```

## Slash commands

- **`/agentsready:audit example.com`** — Full AEO audit. Drafts 20 buyer-language questions, samples live answers via web search, separates mentions from citations and recommendations, traces wrong facts to their exact source page, runs live technical checks via MCP, and saves a ranked fix report.
- **`/agentsready:quick example.com`** — 60-second check. Calls `check_site` only and returns the score plus the top 3 fixes.
- **`/agentsready:fix example.com`** — Technical fixer. Calls `get_fixes` and applies the fixes in your current repo using the `agent-ready` workflow. Always asks before changing `robots.txt` crawler rules, WAF, or firewall settings.
- **`/agentsready:report example.com`** — Client-ready report. Writes a plain-language, print-friendly markdown audit with your brand or agency name at the top, a dated "What we checked" section, and ranked fixes.

## Run it for clients

Freelancers and web agencies can run `/agentsready:report example.com` for each client to generate a clean, jargon-free audit with their own brand or agency name at the top.

Use `/agentsready:quick example.com` for a fast pre-call check, then `/agentsready:fix example.com` when you have repo access to ship the technical fixes.

For ongoing tracking (daily checks, weekly digests, and shareable client report links) across up to 25 domains, see the [Agency plan at agentsready.dev/pricing](https://agentsready.dev/pricing).

## What else is included

### Skills

- **`/agentsready:aeo-audit`** — Full 20-question AEO audit, wrong-fact source tracing, MCP technical checks, and ranked fix report.
- **`/agentsready:agent-ready`** — Score your site out of 100 for AI agents, map each gap to your framework, apply technical fixes biggest gap first, verify each change, and re-score.

### MCP server

Bundled via `.mcp.json`, connecting to `https://agentsready.dev/mcp` (Streamable HTTP, no key or sign-in):

- `check_site(domain, job?)` — Scores a site out of 100 and audits `robots.txt` AI crawlers, bot walls, SSR HTML, JSON-LD schema, `llms.txt`, sitemaps, and job paths.
- `get_fixes(domain, job?)` — Returns a ranked technical fix list with verification steps.
- `get_checklist(kind?)` — Full agent-readiness checklist.
- `get_standard()` — Every check, point weight, and rule.
- `lookup_vendor(domain)` — Category benchmark standing for software vendors.

## License

MIT. See [LICENSE](./LICENSE).

## Privacy

All MCP tools are read-only and fetch public pages only. See [agentsready.dev/privacy](https://agentsready.dev/privacy).
