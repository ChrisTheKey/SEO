---
name: seo-penalty
description: >
  Penalty and traffic-loss recovery. Distinguishes manual actions from
  algorithmic drops, technical losses and seasonality; correlates declines
  against the Google update timeline; builds a recovery plan and
  reconsideration request. Use when user says "penalty", "manual action",
  "traffic drop", "ranking drop", "deindexed", "core update", "spam update",
  "algorithm update", "recovery", "reconsideration request", or "disavow".
user-invocable: true
argument-hint: "[url]"
license: MIT
metadata:
  author: ChrisTheKey
  version: "1.0.0"
  category: seo
---

# Penalty & Traffic-Loss Recovery

## Diagnose Before You Fix

Most "we got penalized" reports are not penalties. Work down this list in
order and stop at the first that explains the data — fixing the wrong cause
wastes months.

| Cause | Signature | Where to confirm |
|---|---|---|
| **Manual action** | Sudden, often partial-site; a message exists | GSC → Security & Manual Actions |
| **Algorithmic drop** | Starts on a known update date, ramps over days | Correlate with `data/google-updates.json` |
| **Technical loss** | Cliff-edge, correlates with a deploy/migration | Crawl, `robots.txt` diff, indexing report |
| **SERP layout change** | Impressions flat, clicks fall | GSC clicks vs impressions divergence |
| **Intent shift / new SERP features** | Position held, CTR collapsed | SERP inspection for the query set |
| **Seasonality** | Same shape last year | GA4/GSC year-over-year overlay |
| **Tracking break** | Traffic "drop" with rankings intact | GA4 tag audit, GSC unaffected |
| **Competitor gain** | Slow relative decline | See `skills/seo-competitive` |

**The single most common false alarm:** a broken analytics tag or consent-mode
change. Always verify the drop appears in *Search Console impressions and
clicks*, not just in GA4, before calling it a ranking problem.

## Step 1 — Establish the Timeline

```bash
claude-seo run gsc_query.py --property <property> --json  # clicks, impressions, position
claude-seo run ga4_report.py --json                       # organic sessions, to cross-check
claude-seo run crux_history.py <url> --json               # rule out a page-experience cliff
```

Pin down:

1. The **exact first day** of decline (daily granularity, not weekly).
2. Whether the drop is **sitewide, section-level, page-level, or query-level**.
   Section-scoped drops point at content quality or a template change;
   query-scoped drops point at intent shift.
3. Whether **impressions** fell (visibility loss) or only **clicks** (SERP/CTR
   loss). These have completely different fixes.
4. Whether **indexed page count** fell (see GSC Pages report).

Then correlate against the update history:

```bash
claude-seo run seo_updates.py            # primary-source Google updates changelog
```

The backing dataset `data/google-updates.json` carries the confirmed update timeline with a
`source_of_truth` field and a separate `unverified` bucket. **Only correlate
against confirmed updates.** A drop that begins mid-rollout of a confirmed
core update is meaningful; a drop matching an "unconfirmed algorithm flux"
report from a third-party tracker is not evidence.

Correlation rule: the decline must begin **within the rollout window**, and
core-update rollouts run 1–3+ weeks, so expect a ramp, not a cliff. A
one-day cliff is almost always technical, not algorithmic.

## Step 2 — Manual Actions

Check GSC → Security & Manual Actions. If there is no message, **there is no
manual action** — say so plainly and move to the algorithmic path. Never
describe an algorithmic drop as a "penalty" in a client report; Google does
not penalize algorithmically, it re-ranks.

Manual action types and the required remedy:

| Action | Remedy |
|---|---|
| Unnatural links **to** your site | Remove what you can, disavow the rest, document every attempt |
| Unnatural links **from** your site | Remove or add `rel="sponsored"` / `rel="nofollow"` to sold links |
| Thin content with little or no added value | Rewrite or remove doorway/scraped/thin-affiliate pages |
| Pure spam | Usually a full rebuild; aggressive cloaking/auto-generation |
| Cloaking / sneaky redirects | Serve identical content to users and Googlebot |
| Hidden text / keyword stuffing | Remove hidden divs, white-on-white text, stuffed alt attributes |
| User-generated spam | Purge spam profiles/comments, add moderation + nofollow |
| Structured data spam | Remove markup for content not visible on the page |
| **Site reputation abuse** | Third-party content hosted for ranking ("parasite SEO"); noindex it or remove it. Policy enforced from Nov 2024, tightened 2025 |
| Expired domain abuse | Repurposed expired domain; the fix is not to repurpose it |
| Scaled content abuse | Bulk-generated pages, AI or not; the volume plus the lack of value is the violation |

Partial vs sitewide matters: a partial match affects only listed URLs or
sections and recovery is scoped accordingly.

## Step 3 — Reconsideration Request (manual actions only)

Reconsideration requests exist **only** for manual actions. Submitting one for
an algorithmic drop does nothing. Fix everything first — a rejected request
costs weeks.

Structure the request as:

1. **What was wrong** — name the violation honestly, no minimizing, no blaming
   a former agency without also owning the outcome.
2. **What you did** — specific, itemized actions with counts (URLs removed,
   links cleaned, pages rewritten).
3. **Evidence** — a shared spreadsheet of every URL/link with status
   (removed / nofollowed / disavowed / outreach attempted, with dates).
4. **What prevents recurrence** — the process or control now in place.

Keep it factual and short. Typical response time is days to a few weeks;
sitewide link actions take longest. If rejected, Google names the remaining
issue — treat the rejection as a checklist, do not resubmit unchanged.

## Step 4 — Algorithmic Recovery

Match the remedy to the update that hit you:

- **Core update** — this is a relevance and quality reassessment, not a
  punishment. There is no "fix" to deploy; you improve the site and are
  reassessed at a **subsequent core update**. Set that expectation explicitly:
  recovery is typically months, not weeks. Work the "Who / How / Why" test and
  the E-E-A-T framework in `skills/seo-content`.
- **Helpful content system** — folded into the core ranking system in
  March 2024; it is no longer a separate classifier. Sitewide unhelpful
  content still dilutes the whole domain, so pruning/improving genuinely thin
  sections remains the lever.
- **Spam updates (SpamBrain)** — remove the violating pattern outright: link
  spam, scaled content, cloaking. Recovery can be faster once the pattern is
  gone, but only if it is fully gone.
- **Reviews system** — first-hand evidence of testing, original media,
  measurements, pros and cons, comparisons.
- **Product/Merchant policy changes** — see `skills/seo-ecommerce`.

Recovery is not guaranteed. Say so. Sites that recover are usually the ones
that made large, visible, sitewide quality changes, not the ones that tweaked
title tags.

## Step 5 — Disavow: Almost Never

Google's stated position is that the disavow tool is unnecessary for the vast
majority of sites; link spam is discounted algorithmically.

Use it **only** when:

1. There is an active **unnatural links to your site** manual action, or
2. You have concrete knowledge of a paid/manipulative link campaign you or a
   predecessor built.

"My tool says these links are toxic" is not a reason. Third-party toxicity
scores are vendor inventions with no Google equivalent, and disavowing good
links is a real, self-inflicted way to lose rankings. If you do disavow, use
`domain:` entries, keep the file small, and document why each entry is there.
Link quality criteria live in `skills/seo/references/backlink-quality.md`.

## Step 6 — Rule Out the Boring Causes

Before concluding "algorithm", confirm none of these happened on the drop date:

- `robots.txt` shipped a `Disallow: /` (staging config promoted to production)
- Sitewide `noindex` meta or `X-Robots-Tag` header
- Migration with broken/chained/looping redirects, or lost canonicals
- HTTPS/certificate failure, or a hosting outage during crawl
- CDN/WAF blocking Googlebot (verify with reverse DNS, not user agent)
- Hreflang or canonical rewrite consolidating the wrong URLs
- Server 5xx spikes shrinking the crawl budget
- Domain/DNS expiry, or a nameserver change

`skills/seo-technical` runs these checks; call it rather than re-implementing.

## Output

### Diagnosis: <manual action | algorithmic | technical | non-issue>

- Timeline chart: clicks, impressions, average position, indexed pages
- Correlation table against confirmed updates from `data/google-updates.json`,
  with an explicit confidence statement
- Scope: sitewide / section / page / query, with the affected set listed
- Manual action status (verbatim from GSC, or "none present")
- Ruled-out causes, each with the evidence that ruled it out
- Recovery plan, phased, with realistic timeframes and honest uncertainty
- Reconsideration request draft, when and only when a manual action exists

## Persistence Contract

If `output_dir` is provided by the audit orchestrator, write:

- `output_dir/findings/penalty.md`: diagnosis, timeline, update correlation,
  ruled-out causes, recovery plan
- Structured JSON-compatible findings for `audit-data.json` under the
  Penalty / Recovery category
