---
name: seo-competitive
description: >
  Competitive SEO analysis. Identifies true SERP competitors, measures share
  of voice, and builds keyword, content, SERP-feature and backlink gap
  matrices with a prioritized opportunity list. Use when user says
  "competitor analysis", "competitive analysis", "competitor gap", "keyword
  gap", "content gap", "share of voice", "SERP tracking", "who outranks me",
  or "why do competitors rank higher".
user-invocable: true
argument-hint: "[url] [competitor-url ...]"
license: MIT
metadata:
  author: ChrisTheKey
  version: "1.0.0"
  category: seo
---

# Competitive Analysis

This skill answers "who actually beats us, on what, and what do we do about
it". It is the **analysis** layer. Related skills own adjacent jobs:

- `skills/seo-competitor-pages` — *building* "X vs Y" and alternatives pages
- `skills/seo-cluster` — SERP-overlap methodology, reused here
- `skills/seo-drift` — tracking your own changes over time
- `skills/seo-backlinks` — your own backlink profile

## Step 1 — Find Your Real Competitors

The competitors the client names are usually business competitors. The ones
that matter are whoever occupies the SERPs for the client's money queries —
frequently marketplaces, publishers, aggregators, Reddit, and YouTube, not
peer companies.

Method (SERP-overlap, same approach as `skills/seo-cluster`):

1. Take the top 30–50 commercially relevant queries. Source them from Search
   Console (your existing impressions) plus the client's priority list:

   ```bash
   claude-seo run gsc_query.py --property <property> --json
   ```

2. Collect the top 10 organic results per query.
3. Count domain frequency across the query set.
4. Rank by **overlap score** = (queries where the domain appears) ÷ (total
   queries), weighted by average position and query value.

Classify each competitor:

| Class | Meaning | Strategy |
|---|---|---|
| Direct | Same offering, same intent | Head-to-head; comparison pages, feature depth |
| SERP-only | Different business, same SERP (aggregators, publishers) | Beat on specificity and freshness, or accept and target elsewhere |
| Platform | Reddit, YouTube, Amazon, Wikipedia | Cannot outrank the platform — participate on it |
| Aspirational | Far larger authority | Study patterns; do not benchmark timelines against them |

Report the top 5–8. Analysing twenty competitors produces noise.

## Step 2 — Share of Voice

Share of voice = your visibility across the tracked query set as a proportion
of total available visibility.

```
SoV = Σ (CTR_at_position × search_volume) for your ranking queries
      ─────────────────────────────────────────────────────────────
      Σ (search_volume) across the full tracked query set
```

Use a position-to-CTR curve, not raw position averages — the difference
between #1 and #3 is far larger than between #7 and #9. State which CTR curve
you used and that it is a model, not measured data. Where you have Search
Console, use **your own measured CTR** for your rows and the model only for
competitor estimates.

Track SoV per topic cluster as well as sitewide; a strong sitewide number
often hides a total loss in one commercially critical cluster.

## Step 3 — The Gap Matrices

### Keyword gap

Queries where competitors rank in the top 10 and you do not rank at all, or
rank below position 20. Classify each:

- **Strength gap** — you have a relevant page, it is outranked → improve it
- **Content gap** — you have no page → create one
- **Intent gap** — your page targets a different intent → re-map or split
- **Cannibalization** — you have several competing pages → consolidate

### Content gap

For the topics where they win, compare at page level rather than counting words:

| Dimension | What to compare |
|---|---|
| Intent match | Does the page type match the SERP's dominant type? |
| Depth | Subtopics and questions covered vs yours (see `skills/seo-optimizer`) |
| Evidence | Original data, testing, media, named authors |
| Freshness | Last substantive update, not a bumped date |
| Format | Tables, calculators, comparisons, tools |
| Internal support | How many internal links point at their page vs yours |

Word count is a symptom, not a target. Never recommend "add 800 words".

### SERP feature gap

Who owns the featured snippet, PAA answers, image pack, video, top stories,
sitelinks, and AI Overview citations per query. Feature ownership often
matters more than the blue-link position — see `skills/seo-voice` for snippet
capture and `skills/seo-geo` for AI-Overview citation.

### Backlink gap

Referring domains linking to two or more competitors but not to you. These are
demonstrably willing to link in your space, so they are the highest-yield
prospect list. Hand them to `skills/seo-link-building`.

```bash
claude-seo run commoncrawl_graph.py <domain> --json   # free domain-level graph
claude-seo run moz_api.py <domain> --json             # if Moz credentials present
```

### Technical gap

Only when it is materially different: site speed at p75, indexed page count,
internal linking depth to money pages, structured-data coverage. Do not pad
the report with technical comparisons that do not explain the ranking delta.

## Step 4 — Prioritize

Score every gap opportunity:

```
Priority = (search_volume × commercial_intent × achievability) ÷ effort
```

Where `achievability` reflects the authority delta — a query owned by three
DR-90 domains is not achievable this quarter no matter how good the page is.
Be blunt about this. The deliverable is a short list of winnable opportunities,
not an exhaustive gap dump.

Bucket the output:

- **Quick wins** — you rank 4–15, page exists, fixable in under a day
- **High impact** — significant volume, achievable with a real content build
- **Long game** — requires authority growth; state the horizon honestly
- **Do not pursue** — platform-owned or authority-gated; say so explicitly

## Data Sources

Free / bundled first:

- Search Console (your own truth: `gsc_query.py`)
- Live SERP inspection via the bundled fetchers (`render_page.py`, respecting
  `scripts/url_safety.py` — never call `requests.get` on user-supplied URLs)
- Common Crawl domain graph (`commoncrawl_graph.py`)
- Moz / Bing APIs where credentials exist

Premium, via optional MCP extensions (`extensions/`):

- **DataForSEO** — live SERP positions, ranked-keyword sets per competitor,
  backlink profiles. The most complete option; see `skills/seo-dataforseo`.
- **Ahrefs**, **SE Ranking** — competitor keyword and link data
- **Profound** — AI-search share of voice

State clearly in the report which numbers are measured, which are estimated,
and from where. Competitor keyword volumes and traffic estimates from any
third-party tool are models; presenting them as fact is how these reports lose
credibility.

## Output

### Competitive Position Summary

- Real competitor set with overlap scores and classification
- Share of voice, sitewide and per cluster, with the method stated
- Keyword gap matrix (query, your position, each competitor's position, gap type)
- Content gap analysis for the top contested topics
- SERP feature ownership grid
- Backlink gap prospect list, handed to `skills/seo-link-building`
- Prioritized opportunities in the four buckets above
- Explicit "not winnable right now" list with reasoning

## Persistence Contract

If `output_dir` is provided by the audit orchestrator, write:

- `output_dir/findings/competitive.md`: competitor set, SoV, gap matrices,
  prioritized opportunities
- Structured JSON-compatible findings for `audit-data.json` under the
  Competitive category
