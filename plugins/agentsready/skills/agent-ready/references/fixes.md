# Fixes, check by check

Each check matches a line in the AgentsReady result (`fixes[].check`). Points are from the live standard; call `get_standard` for the current numbers. Replace `example.com` with the real domain and run each verification against production or a preview URL.

Set this once:

```bash
D=example.com
UA="Mozilla/5.0 (compatible; Claude-User/1.0; +https://agentsready.dev/bot)"
```

## Core (60 points, every site)

### Agents get the real page, not a bot wall (12)
The homepage must return 200 with real content to AI user-agents. Challenges, 403, 429 and 503 fail.
- **Fix:** in Cloudflare, Vercel Firewall, Akamai, AWS WAF or similar, allow verified user-triggered agents (ChatGPT-User, Claude-User, Perplexity-User) or turn off "block AI bots" for user agents. Keep rate limits. **Ask the user before changing security rules**; this usually lives in a dashboard, not the repo.
- **Verify:** `curl -s -o /dev/null -w "%{http_code}\n" -A "$UA" https://$D/` prints 200, and `curl -sA "$UA" https://$D/ | grep -ci "just a moment\|captcha"` prints 0.

### robots.txt lets user-triggered agents in (6) and answer-engine crawlers are allowed (4)
- **Fix:** **Ask for explicit user approval before modifying `robots.txt` crawler access rules.** Preserve private-path `Disallow` rules (such as `/admin`, `/api`, `/account`, or internal routes), deliberate training-crawler choices (`GPTBot`, `ClaudeBot`, `Google-Extended`, `CCBot`), and any other sensitive configuration. With approval, remove site-wide `Disallow: /` blocks on ChatGPT-User, Claude-User, Perplexity-User, OAI-SearchBot, Claude-SearchBot, PerplexityBot or meta-webindexer, decide training crawlers separately, and add `Sitemap: https://example.com/sitemap.xml`.
- **Verify:** `curl -s https://$D/robots.txt`, then read each group that names those agents (and `User-agent: *`) and confirm private-path `Disallow` rules and deliberate training-crawler choices remain intact.

### Content is in the raw HTML (6)
At least 1,000 characters of real text in the HTML response, without JavaScript.
- **Fix:** server-render or statically generate the homepage, pricing, product and docs pages. Avoid client-only rendering for main content.
- **Verify:** `curl -sA "$UA" https://$D/ | sed 's/<[^>]*>//g' | tr -s ' \n' | wc -c` prints more than 1000.

### Semantic HTML (4), icon buttons and links have names (3), form fields have labels (3), images have alt text (3), the page has an H1 (2)
Agents read the accessibility tree.
- **Fix:** wrap the layout in `<header>`, `<nav>`, `<main>`, `<footer>`. Use `<button>` and `<a href>`, not clickable `<div>`s. Give icon-only controls `aria-label`. Give every input a `<label for>` or `aria-label` (a placeholder is not a label). Add `alt` to every meaningful image (`alt=""` for decorative ones). Use one `<h1>` per page.
- **Verify:** `curl -sA "$UA" https://$D/ | grep -c "<main"` is at least 1, and `grep -c "<h1"` is 1. Run Lighthouse accessibility or axe for the rest.

### Structured data (JSON-LD) (5)
- **Fix:** add `<script type="application/ld+json">` with `Organization` (name, url, logo, sameAs) site-wide, plus the page type: `Product` with `Offer` for shops, `SoftwareApplication` for SaaS, `LocalBusiness` for local businesses, `Article` for posts, `FAQPage` where there's an FAQ. Values must match the visible page.
- **Verify:** `curl -sA "$UA" https://$D/ | grep -o '"@type":"[A-Za-z]*"' | sort -u`, then the Rich Results Test or validator.schema.org.

### Meta description and Open Graph tags (3)
- **Fix:** one-sentence `<meta name="description">` that says what you are and for whom, plus `og:title` and `og:description`.
- **Verify:** `curl -s https://$D/ | grep -Eo '<meta (name="description"|property="og:(title|description)")[^>]*>'`

### sitemap.xml (3)
- **Fix:** publish `/sitemap.xml` with every public page and honest `lastmod`. Reference it in robots.txt.
- **Verify:** `curl -s https://$D/sitemap.xml | grep -c "<loc>"`

### llms.txt (4)
- **Fix:** `/llms.txt` in markdown. Start with `# Name`, then a one-paragraph `> summary` (what you do, for whom, key facts with "as of" dates), then `## Sections` with `- [Page](url): one line`. List the pages an agent needs: pricing, docs, sign-up, contact, policies. Optionally add `/llms-full.txt` with the full docs in one file.
- **Verify:** `curl -s https://$D/llms.txt | head -5` starts with `# ` and isn't HTML.

### Dates show the content is fresh (2)
- **Fix:** show "Updated <date>" on key pages, add `dateModified` to JSON-LD, and put "as of" dates on facts like pricing.
- **Verify:** `curl -s https://$D/ | grep -Eio 'datemodified|<time|as of [a-z]+ 20[0-9]{2}|last updated' | head`

## Job: recommend (40): answer questions about you
- **Organization or LocalBusiness data (10):** `Organization`/`LocalBusiness` JSON-LD with name, logo, url, contact (and address and hours for local businesses).
- **An About page agents can find (8):** link `/about` from the homepage. It should say plainly what you do, for whom and where.
- **Contact details in text (10):** an email, phone or contact page link in the HTML, not only in a form or image.
- **An FAQ with real customer questions (8):** an FAQ section with `FAQPage` JSON-LD, or link `/faq`.
- **Profiles linked with sameAs (4):** LinkedIn, X, G2, Crunchbase or Google Business in `Organization.sameAs`.

## Job: buy (40): an agent can find a product and reach checkout
- **Product and Offer data on product pages (10):** `Product` JSON-LD with `offers` (`price`, `priceCurrency`, `availability`) on every product page. Shopify themes often ship it, so check first.
- **Prices are plain text (6):** render prices in the HTML, not only after JavaScript.
- **Cart and checkout open to agents (8):** no bot challenge on `/cart` or `/checkout` for AI user-agents. Challenge suspicious payments instead.
- **Guest checkout (4):** allow checkout without an account, and say "guest checkout" on the page.
- **A machine-readable catalog (8):** a product feed, an agentic commerce manifest (UCP at `/.well-known/ucp` or ACP) or a commerce MCP server. Shopify exposes `/products.json`.
- **Shipping and returns pages (4):** link them from the homepage and product pages, in plain text.

## Job: signup (40): get a new user to a working account
- **Public pricing page (10):** a `/pricing` page with real numbers in the HTML, linked from the homepage.
- **A self-serve sign-up link (8):** "Sign up" or "Start free" linked from the homepage. "Book a demo" alone doesn't count.
- **Sign-up page opens for agents (6):** no bot wall on the sign-up page. Rate-limit account creation instead.
- **A free plan or trial (6):** say "free plan" or "free trial" in the page text.
- **No card needed to start (4):** if true, say "no credit card required".
- **SoftwareApplication data (6):** `SoftwareApplication` JSON-LD with `applicationCategory` and an `Offer` for each plan.

## Job: api (40): a coding agent can get a working API key
- **OpenAPI spec (7):** publish it at a stable URL (`/openapi.json`) and link it from llms.txt. Verify: `curl -s https://$D/openapi.json | head -c 200`.
- **Remote MCP server (8):** host one at `mcp.<domain>/mcp` (Streamable HTTP) for your core actions, and publish `/.well-known/mcp.json`. Verify with an `initialize` JSON-RPC POST.
- **Docs as markdown (5):** serve `<page>.md` or honour `Accept: text/markdown`. Verify: `curl -sH "Accept: text/markdown" https://docs.$D/ | head -3`.
- **Self-serve API keys (6):** show how to create a key on the first docs page. No sales call.
- **OAuth client self-registration (5):** support dynamic client registration (RFC 7591) so MCP clients connect in one click.
- **OAuth discovery metadata (3):** `/.well-known/oauth-authorization-server` (RFC 8414) and `/.well-known/oauth-protected-resource` (RFC 9728).
- **SDKs and a CLI (3):** official SDKs and a CLI with device login, mentioned in the docs.
- **Free tier or test keys (3):** test keys or free credits, stated in the docs.

## Also worth doing (not scored, often in the checklist)
- **Submit the homepage to Brave Search.** Claude's web search runs on Brave's index (Anthropic lists Brave Search as its web search subprocessor). Paste `https://example.com/` into https://search.brave.com/submit-url. One URL is enough: Brave has no sitemap upload and its crawler follows internal links from the homepage, so a working sitemap and internal links matter more than submitting pages one by one. The form has a human check, so the user submits it. Brave won't crawl a page Googlebot is blocked from, so keep Googlebot allowed. Re-submit after a launch or a big change. **Verify:** search Brave for `site:example.com` a few days later.
- `/.well-known/security.txt` with a `Contact:` and `Expires:`.
- A public status page, linked from the footer.
- Errors with stable codes, a fix in the message and a docs link (API sites).
