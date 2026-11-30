---
description: Run a 60-second check_site scan and show the score plus top 3 fixes for a domain.
argument-hint: "<domain>"
---

Run a fast 60-second readiness check for `$ARGUMENTS`.

If `$ARGUMENTS` is empty, infer the production domain from the current repository or ask the user for it.

Rules:
- Call **only** `check_site` on the bundled `agentsready` MCP server (`{ "domain": "<domain>" }`).
- Do not run web searches, do not call `get_fixes`, and do not edit files.
- If the MCP server is unavailable, fall back to `curl -s "https://agentsready.dev/api/check?domain=<domain>"`.
- Keep sentences short and stick strictly to verified scan output.

Output format:

1. **Score**: `<score>/100` and detected job (`recommend`, `buy`, `signup`, `api`, or `personal`).
2. **Top 3 fixes**: ordered highest impact first. For each fix, state what failed, why it hurts AI assistants, and the concrete next step in 1 to 2 short sentences.
3. **What already passes**: one short line listing the key passing checks.
4. **Next steps**: suggest `/agentsready:fix <domain>` to apply the technical fixes in this repo, or `/agentsready:audit <domain>` for the full 20-question AEO audit.
