# Where each fix lives, by stack

Detect the stack from the repo first (`package.json` dependencies, config files, theme folders). If the site is on a hosted builder with no repo, list the dashboard steps instead of editing code.

## Next.js (App Router)
- **robots.txt:** `app/robots.ts` returning `MetadataRoute.Robots`, with one rule per agent plus `sitemap`.
- **sitemap.xml:** `app/sitemap.ts`.
- **llms.txt / llms-full.txt:** `app/llms.txt/route.ts` returning `text/plain` (use `export const dynamic = "force-static"`), or `public/llms.txt`.
- **Meta and Open Graph:** `export const metadata` (or `generateMetadata`) in `layout.tsx` and pages.
- **JSON-LD:** `<script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(data).replace(/</g, "\\u003c") }} />` in the layout (Organization) and pages (Product, FAQPage and so on)—escape `<` as `\u003c` so `</script>` cannot break out of the script tag.
- **Server rendering:** keep main content in Server Components. Move `"use client"` down to the interactive leaf.
- **security.txt and mcp.json:** `public/.well-known/`.
- **Markdown for agents:** a route handler for `/docs/[slug].md`, or a middleware/proxy that returns markdown when `Accept: text/markdown`.
- **Pages Router:** `public/robots.txt`, `next-sitemap`, and `<Head>` for meta and JSON-LD.

## Astro
- `public/robots.txt` and `public/llms.txt`, or endpoints in `src/pages/llms.txt.ts`.
- `@astrojs/sitemap` for the sitemap.
- JSON-LD and meta in the base layout `<head>`.
- Static output is already server-rendered. Keep content out of client-only islands.

## Nuxt / SvelteKit / Remix
- **Nuxt:** `@nuxtjs/robots`, `@nuxtjs/sitemap`, `useHead()`/`useSchemaOrg()`, and `server/routes/llms.txt.ts`.
- **SvelteKit:** `src/routes/robots.txt/+server.ts`, `src/routes/llms.txt/+server.ts`, `<svelte:head>`, prerender or SSR.
- **Remix / React Router:** resource routes (`app/routes/llms[.]txt.ts`) and `meta` exports.

## Plain HTML / static site generators (Hugo, Jekyll, Eleventy)
- Files at the web root: `robots.txt`, `llms.txt`, `sitemap.xml` (most generators have a plugin), `.well-known/security.txt`.
- JSON-LD and meta in the base template's `<head>`.

## WordPress
- robots.txt and sitemap: Yoast or Rank Math (Settings → robots.txt editor; sitemaps are on by default).
- JSON-LD: Yoast or Rank Math schema settings (Organization, Product with WooCommerce, FAQ blocks).
- llms.txt: a plugin that generates it, or upload to the web root.
- Bot walls: check security plugins (Wordfence, Cloudflare plugin) and the host's WAF.

## Shopify
- **robots.txt:** `templates/robots.txt.liquid` in the theme. Keep Shopify's defaults and add groups for AI user agents.
- **Product JSON-LD:** most themes output it in `sections/main-product.liquid` or a `structured-data` snippet. Check `offers` has `price`, `priceCurrency` and `availability`.
- **Catalog:** `/products.json` is public by default. Check that agentic commerce (UCP) is on in Shopify settings where available.
- **llms.txt:** an app, or a page plus a URL redirect. Shopify can't serve arbitrary root files from a theme.
- **Guest checkout:** Settings → Checkout → customer accounts optional.
- **Bot protection:** Shopify's own. Don't add extra challenges on cart.

## Webflow / Framer / Wix / Squarespace
- **robots.txt and sitemap:** site settings → SEO.
- **JSON-LD and meta:** page settings → custom code in `<head>` (Webflow, Framer), or the SEO panel.
- **llms.txt:** Webflow and Framer can't serve root text files on most plans. Host it on a subdomain or via a proxy (Cloudflare Worker), and link it.
- **Server rendering:** these platforms render server-side already. Check content isn't only inside embeds or images.

## Docs platforms
- **Mintlify:** llms.txt, llms-full.txt, `.md` pages and a docs MCP server are generated automatically. Check they're on and linked.
- **GitBook:** llms.txt and markdown pages are built in. Enable the MCP server in settings if available.
- **Docusaurus:** use `docusaurus-plugin-llms` (or similar) for llms.txt and markdown output, and `@docusaurus/plugin-sitemap`.
- **Fern / ReadMe / Redocly:** OpenAPI is the source. Publish the raw spec URL and link it from llms.txt.

## CDN / firewall (usually outside the repo)
- **Cloudflare:** Security → Bots. Check "Block AI bots" and AI Crawl Control. Allow verified user-triggered agents. Check WAF custom rules for user-agent blocks.
- **Vercel:** Firewall → bot protection and custom rules. The Attack Challenge Mode challenges everyone.
- **AWS WAF / Akamai / Fastly:** look for bot-control rule groups that challenge `*-User` agents.

Always ask before changing these, and suggest allowing specific verified agents rather than turning protection off.
