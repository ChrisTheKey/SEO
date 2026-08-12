---
name: seo-voice
description: >
  Voice search and answer-surface optimization. Featured snippet capture,
  conversational and question keyword mining, People Also Ask coverage,
  answer-first content formatting, speakable schema, and near-me / assistant
  intent. Use when user says "voice search", "featured snippet", "position
  zero", "People Also Ask", "PAA", "conversational keywords", "speakable",
  "Alexa", "Siri", "Google Assistant", or "answer engine".
user-invocable: true
argument-hint: "[url or topic]"
license: MIT
metadata:
  author: ChrisTheKey
  version: "1.0.0"
  category: seo
---

# Voice Search Optimization

## Set Expectations Honestly First

There is no "voice search ranking algorithm" and no separate voice index.
A spoken assistant answer is assembled from surfaces you already optimize:

| Assistant behavior | Actual source |
|---|---|
| Google Assistant reads one answer | Featured snippet / AI Overview for that query |
| "Near me" spoken result | Local pack — Google Business Profile |
| Follow-up question chains | People Also Ask cluster |
| Siri web answers | Google web results |
| ChatGPT/Perplexity voice mode | The LLM's retrieval layer, see `skills/seo-geo` |

So voice optimization = **snippet capture + local presence + conversational
coverage + AI-search citability**. Treat the widely repeated "50% of searches
will be voice" style statistics as unsourced marketing claims; do not put them
in a client report. What is defensible: voice queries are longer, more
conversational, more often questions, and more often local — and those
properties are measurable in Search Console.

Overlap map, so you do not duplicate other skills:

- `skills/seo-geo` — AI Overviews, ChatGPT/Perplexity citability
- `skills/seo-local` — GBP, NAP, "near me" and map-pack ranking
- `skills/seo-content-brief` — question research inside a brief
- `skills/seo-sxo` — page-type and intent matching

This skill owns the **answer-surface layer**: snippets, PAA, and the
answer-first formatting that feeds spoken responses.

## Step 1 — Mine Real Conversational Queries

Use your own data before any third-party tool:

```bash
claude-seo run gsc_query.py --property <property> --json   # if Google APIs configured
```

Filter Search Console queries for:

- Question starters: who, what, when, where, why, how, can, does, is, should
- Length ≥ 5 words (conversational proxy)
- Natural-language connectors: "near me", "for", "vs", "best way to", "do I need"
- High impressions with low CTR — you are being shown but not chosen, a
  classic sign the snippet is owned by someone else

Then expand with:

- **People Also Ask** boxes for the head term (each expansion loads more)
- **Autocomplete** for the question starters above
- Reddit/Quora/forum phrasings — the closest written proxy for how people speak
- Support tickets, sales-call transcripts, and site search logs — the most
  under-used and most authentic source of conversational phrasing

Cluster the results with `skills/seo-cluster` so one page answers a question
family rather than one question each.

## Step 2 — Understand What Wins a Featured Snippet

You cannot win a snippet for a query that does not trigger one, and you
generally must already rank in the top 10 (most snippets are drawn from
positions 1–5). So: rank first, format second.

Snippet types and the format that earns them:

| Type | Winning format |
|---|---|
| Paragraph (most common) | 40–60 word direct answer immediately under a question heading |
| List (ordered) | Real `<ol>` with short, parallel steps; 5–8 items |
| List (unordered) | Real `<ul>`, one concept per bullet |
| Table | Real `<table>` with a header row; keep it under ~8 rows |
| Video | Timestamped key moments, see `skills/seo-video` |

Formatting rules that consistently matter:

1. **Question as a heading.** Use the user's exact phrasing as an `<h2>`/`<h3>`.
2. **Answer immediately after the heading**, before any preamble, caveats, or
   history. The first 40–60 words must stand alone as a complete answer.
3. **Define the term in the first sentence** for "what is" queries:
   "*X is a …*". Assistants read that sentence verbatim.
4. **Use semantic HTML.** A CSS-styled `<div>` grid will not be read as a table.
5. **One idea per paragraph**, ~2–3 sentences. Walls of text do not get lifted.
6. **Answer at 8th–10th grade reading level.** Spoken answers that parse
   cleanly aloud are the ones selected.
7. **No dangling references.** "As mentioned above" makes the passage
   unusable out of context — and out of context is exactly how it is used.

## Step 3 — Cover the Question Family

Build a Q&A section that mirrors the PAA cluster: each question as a heading,
each answer 40–60 words, ordered by search demand. This is the single highest
leverage change for both spoken answers and AI-search citation, because it
produces many independently liftable passages on one URL.

Track PAA coverage as a percentage: *questions answered on-page ÷ questions in
the PAA cluster*. Under 60% is a content gap worth filling.

## Step 4 — Schema That Actually Applies

Be precise here, because this is where most voice-search advice is wrong:

- **`speakable`** — still **limited to news publishers, English, and a small
  set of locales**, and it has never left beta. Recommend it only for news
  sites, and mark it Info priority. Do not present it as a general voice-search
  win.
- **`FAQPage`** — Google retired FAQ rich results for all sites on
  **May 7, 2026**. There is no SERP feature to gain. Existing markup is Info
  priority, not Critical. See `skills/seo-schema` for the current stance.
- **`QAPage`** — correct type for genuine user-submitted Q&A pages.
- **`HowTo`** — deprecated (rich results removed September 2023). Do not
  recommend it, even for step-by-step voice answers.
- **`LocalBusiness`** with accurate `openingHours`, `telephone`, `address`,
  `geo` — this is the markup that actually feeds "is X open now" and
  "call X" assistant answers. Highest-value schema for voice, by a wide margin.

So: correct plain-language formatting beats any voice-specific markup. Say so
in the report rather than recommending `speakable` reflexively.

## Step 5 — Local and Assistant Intent

For anything with a physical or service-area presence, most spoken queries
resolve locally. Delegate the substance to `skills/seo-local`, and verify the
voice-critical subset:

- GBP hours accurate, including special/holiday hours
- Primary category correct, phone number tap-to-call and consistent
- Address and service area match the site's NAP exactly
- Reviews recent and answered — assistants often read the rating aloud
- "Near me" phrasings present in natural on-page copy, never stuffed

## Measurement

Voice has no dedicated report, so measure the proxies:

- Snippet ownership for target questions (track over time; pairs well with
  `skills/seo-drift`)
- Question-query impressions and CTR in Search Console
- Position of question queries vs head-term position
- PAA coverage percentage
- Local pack visibility for "near me" variants

## Output

### Voice / Answer Surface Score: XX/100

- Conversational query inventory pulled from GSC + PAA + autocomplete
- Snippet opportunity table: query, current position, snippet owner, snippet
  type, whether the page is formatted to win it
- Answer-format audit per target question (heading match, 40–60 word answer
  present, semantic HTML, standalone readability)
- PAA coverage percentage and missing questions
- Schema findings, scoped honestly per the rules above
- Local/assistant readiness summary
- Prioritized rewrites, with the proposed answer text drafted

## Persistence Contract

If `output_dir` is provided by the audit orchestrator, write:

- `output_dir/findings/voice.md`: query inventory, snippet opportunities,
  answer-format findings, PAA gaps, recommendations
- Structured JSON-compatible findings for `audit-data.json` under the
  Voice / Answer Surface category
