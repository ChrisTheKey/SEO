---
name: seo-optimizer
description: >
  On-page content optimizer. Scores a page against the ranking SERP corpus
  using term and entity coverage (TF-IDF done correctly), NLP entity salience,
  readability targets, heading structure and question coverage, then produces
  a concrete rewrite plan. Use when user says "optimize content", "content
  score", "TF-IDF", "term frequency", "entity coverage", "NLP analysis",
  "readability score", "content grading", or "improve this page".
user-invocable: true
argument-hint: "[url] [target-keyword]"
license: MIT
metadata:
  author: ChrisTheKey
  version: "1.0.0"
  category: seo
---

# Content Optimizer

Where `skills/seo-content` judges a page against **E-E-A-T and quality
guidelines**, this skill measures it against **the pages that currently rank**
and outputs a specific rewrite plan. Use them together: quality tells you
whether the page deserves to rank, coverage tells you what it is missing.

## Read This Before Reporting a Term Score

Google does not compute TF-IDF as a ranking factor. It has not for many years,
and no content-scoring tool has access to Google's actual relevance model.

What term-coverage analysis *is* legitimately good for: it is a **fast proxy
for topical completeness**. If nine of the top ten pages discuss "installation
cost" and yours never mentions it, the gap is real — not because a term
frequency threshold exists, but because you left out something the audience
evidently expects.

So the rule for this skill: **treat missing terms as missing subtopics to
address, never as quotas to hit.** Never recommend "use this term 7 more
times". That advice produces keyword-stuffed text, which Google's spam
policies name explicitly and which readers abandon. If a report you generate
cannot survive that distinction, it is not worth generating.

## Step 1 — Build the SERP Corpus

1. Fix the target query and confirm its dominant intent and page type
   (`skills/seo-sxo` owns the page-type taxonomy).
2. Fetch the top 10 organic results:

   ```bash
   claude-seo run render_page.py <competitor-url> --mode auto --json
   ```

   Use `extracted_text` (trafilatura, boilerplate-stripped) — nav, footer and
   cookie banners will otherwise dominate every term count. SSRF/DNS-rebinding
   protection lives in `scripts/url_safety.py`; never fetch user-supplied URLs
   directly.
3. Drop non-comparable results: platform pages (Reddit, YouTube), pure
   marketplace listings, and any page whose type does not match yours. Six to
   eight comparable pages beat a noisy ten.

## Step 2 — Term and Entity Coverage

Compute over the cleaned corpus:

- **Document frequency** per term/bigram: in how many of the ranking pages does
  it appear? Terms in ≥70% of pages are effectively expected coverage.
- **TF-IDF weight** to surface terms that are distinctive to this topic rather
  than generic English.
- **Your page's coverage**: present / absent / mentioned once in passing.

Present the result as three buckets:

| Bucket | Definition | Action |
|---|---|---|
| **Missing subtopic** | In ≥70% of ranking pages, absent from yours | Add a real section covering it |
| **Under-developed** | Present once, substantial elsewhere | Expand with specifics |
| **Distinctive to you** | Yours only | Keep — this is your differentiation |

That last bucket matters. A page that matches the corpus perfectly is a
commodity page. The goal is full coverage of what is expected **plus**
something no competitor offers.

## Step 3 — Entity Analysis

Terms are strings; entities are things. Entity coverage is the closer proxy
for how modern retrieval actually works.

```bash
claude-seo run nlp_analyze.py --url <url> --features entities --json
```

Check:

- **Salience** — does the Natural Language API identify your target topic as
  the most salient entity? If a secondary product or your own brand outranks
  the topic in salience, the page reads as being about the wrong thing.
- **Entity gap** — people, organizations, products, standards, locations and
  concepts named across the corpus but absent from your page.
- **Entity consistency** — the same entity named the same way throughout;
  arbitrary synonym-swapping to avoid "repetition" weakens the signal.
- **Sentiment** — for reviews and comparisons, uniformly positive sentiment
  reads as promotional rather than evaluative.

Requires Google API credentials (`claude-seo run google_auth.py --check`).
Without them, do entity extraction manually from the corpus and say in the
report that it is a manual pass.

## Step 4 — Structure and Question Coverage

- **Heading hierarchy**: one `<h1>`, no skipped levels, headings that state the
  subtopic rather than being clever. Compare your `<h2>` set against the
  corpus's — the union of competitor `<h2>`s is a strong outline draft.
- **Question coverage**: every PAA question for the query, plus questions
  answered by competitors. Each should have a heading and a 40–60 word direct
  answer (see `skills/seo-voice` for the answer-first format).
- **Passage independence**: each section should stand alone when lifted out of
  context — this drives both featured snippets and AI-search citation
  (`skills/seo-geo`).
- **Tables, lists and media** where competitors use them; format follows intent.

## Step 5 — Readability

```bash
claude-seo run content_quality.py --url <url> --json
```

Targets by audience:

| Audience | Flesch Reading Ease | Grade level |
|---|---|---|
| General consumer | 60–70 | 8–9 |
| B2B / professional | 50–60 | 10–12 |
| Technical / medical / legal | 30–50 | 13+ |

Readability is a **fit** metric, not a maximize metric. Forcing a
pharmacology page to grade 8 destroys precision and credibility. Match the
corpus and the audience, and flag only genuine mismatches.

Also flag, from `content_quality.py`: filler density, AI-pattern markers,
information density (facts per 100 words), sentence-length variance, and
passive-voice concentration. Low information density is the most actionable of
these — it is what "thin content" usually means in practice.

## Step 6 — Keyword Placement (the small, real part)

Placement still has modest, well-established value:

- Target term in `<title>`, front-loaded, under ~60 characters
- In the `<h1>`, phrased naturally
- In the first 100 words
- In the URL slug, short and stable
- In image `alt` text **only where it genuinely describes the image**
- In 2–3 relevant `<h2>`s

Keyword **density** has no threshold worth reporting. The repo's stance is
documented in `skills/seo-content-brief/references/keyword-density.md`; follow
it rather than emitting a percentage target.

## Content Score

| Component | Weight |
|---|---|
| Subtopic / term coverage vs corpus | 30% |
| Entity coverage and target salience | 20% |
| Question coverage (PAA + competitor) | 15% |
| Structure (headings, passages, format fit) | 15% |
| Readability fit + information density | 10% |
| Keyword placement fundamentals | 10% |

Report the score with its inputs visible. An opaque "content score: 72" is
worthless to whoever has to act on it.

## Output

### Content Score: XX/100

- Target query, dominant intent, page type, corpus used (with URLs and any
  exclusions justified)
- Missing subtopics, ranked by document frequency, each phrased as a section to
  write rather than a term to insert
- Entity gap list and salience finding
- Unanswered questions with drafted answers
- Proposed heading outline (revised `<h2>`/`<h3>` structure)
- Readability and information-density assessment against the audience target
- What to keep: your distinctive coverage
- Rewrite plan ordered by expected impact, with effort estimates

Never output a target keyword count or density percentage.

## Persistence Contract

If `output_dir` is provided by the audit orchestrator, write:

- `output_dir/findings/content-optimization.md`: coverage gaps, entity
  analysis, question gaps, proposed outline, rewrite plan
- Structured JSON-compatible findings for `audit-data.json` under the
  Content Optimization category
