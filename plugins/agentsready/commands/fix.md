---
description: Fetch ranked technical fixes with get_fixes and apply them in the current repo using the agent-ready workflow.
argument-hint: "<domain>"
---

Fix the technical agent-readiness and AEO gaps for `$ARGUMENTS` in the current repository.

If `$ARGUMENTS` is empty, infer the production domain from the current repository or ask the user for it.

Follow the `agent-ready` skill workflow (`${CLAUDE_PLUGIN_ROOT}/skills/agent-ready/SKILL.md`, plus its `references/fixes.md` and `references/stacks.md`):

1. **Fetch the fixes**: call `get_fixes` (and `check_site` if you need the baseline score) on the bundled `agentsready` MCP server for the domain. Fall back to `curl -s "https://agentsready.dev/api/check?domain=<domain>"` if MCP is unavailable.
2. **Map to this repo**: inspect the codebase to identify the framework or platform (Next.js, Astro, Nuxt, SvelteKit, WordPress, Shopify, Webflow, Mintlify, Docusaurus, plain HTML, etc.).
3. **Show the plan first**: summarize the current score, the fixes you can apply in this repo, and any fixes that need a human outside the repo (CDN dashboard, CAPTCHA, sales-only API, KYC).
4. **Apply biggest gaps first**: work through `robots.txt`, server-rendered HTML, semantic HTML, JSON-LD, `llms.txt`, sitemap, and job-specific paths.
   - **Ask for explicit user approval before modifying `robots.txt` crawler access rules, WAF, firewall, or bot-protection rules.** Preserve private-path `Disallow` rules (such as `/admin`, `/api`, `/account`, or internal routes), deliberate training-crawler choices (`GPTBot`, `ClaudeBot`, `Google-Extended`, `CCBot`), and any other sensitive configuration. Never weaken security.
   - Never invent facts, prices, dates, or claims. Pull everything from the repo or ask the user.
   - Keep changes small and reviewable, split by area.
5. **Verify and re-score**: run the verification check for each change locally or on a preview URL, re-score with `check_site` and `"fresh": true` (without it you get the saved result from up to 24 hours ago), and report before vs after plus what remains for a human.
