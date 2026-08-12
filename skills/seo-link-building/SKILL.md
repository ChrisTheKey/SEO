---
name: seo-link-building
description: >
  Link acquisition strategy and outreach. Policy-safe tactics (digital PR,
  linkable assets, broken link building, unlinked mentions, resource pages),
  prospect qualification, outreach sequences and templates, anchor-text
  safety, and measurement. Use when user says "link building", "build links",
  "outreach", "guest post", "broken link building", "digital PR", "unlinked
  mentions", "link prospects", or "get backlinks".
user-invocable: true
argument-hint: "[url or topic]"
license: MIT
metadata:
  author: ChrisTheKey
  version: "1.0.0"
  category: seo
---

# Link Building

`skills/seo-backlinks` analyses the profile you have. This skill is about
acquiring the profile you want — without creating the problem that
`skills/seo-penalty` has to clean up later.

## The Policy Boundary (state it before recommending anything)

Google's link spam policy treats these as violations, regardless of how they
are marketed:

- Buying or selling links that pass ranking signals (money, goods, or free
  product in exchange for a *followed* link)
- Excessive link exchanges ("link to me and I'll link to you")
- **Scaled** guest posting with keyword-rich anchors
- Paid or automated article and directory submission at volume
- Private blog networks
- Requiring a link as a term of service, or in exchange for a discount
- Automated link creation of any kind
- Low-quality or irrelevant directory/bookmark submissions

The mechanical rule: **if value changed hands, the link must carry
`rel="sponsored"` or `rel="nofollow"`.** That includes gifted product,
affiliate arrangements, and paid placements. Undisclosed paid links are the
most common route to an unnatural-links manual action.

This does **not** make guest posting or digital PR off-limits. It makes
*scaled, anchor-optimized, payment-driven* versions of them off-limits. A
genuine editorial contribution to a relevant publication is fine.

If a user asks for tactics on the wrong side of this line, say so once, name
the risk, and offer the legitimate equivalent. Then get on with the work.

## Prerequisite: Something Worth Linking To

Outreach without a linkable asset is a spam campaign with better manners. The
reply rate difference between "please link to our product page" and "we
surveyed 1,200 installers, here are the results" is not marginal — it is the
whole campaign.

Asset types that earn links, roughly in order of yield:

1. **Original data** — surveys, internal aggregate data, price/benchmark
   indices repeated annually
2. **Tools and calculators** — free, no signup, embeddable
3. **Original research or testing** — with methodology and photographs
4. **Definitive reference pages** — the page others cite for a definition,
   standard, or statistic
5. **Visual explainers** — diagrams and maps that publishers can reuse with
   attribution
6. **Expert commentary** — timely, quotable, attributed to a named person

If none of these exist, the first deliverable of a link-building engagement is
building one. Say that plainly rather than producing a prospect list that will
not convert.

## Tactic Playbook

### 1. Broken link building

Highest precision, lowest annoyance: you are reporting a genuine problem.

1. Pick resource/roundup pages in the niche (`"<topic>" + resources`,
   `"<topic>" + "useful links"`).
2. Crawl their outbound links for 404s and dead domains.
3. Find or create the closest equivalent on your site.
4. Email: name the broken link, its position on the page, and your replacement
   as one option among others.

```bash
claude-seo run render_page.py <resource-page-url> --mode auto --json
```

Also mine the **link graph of dead competitor pages** — a discontinued product
or shuttered site leaves hundreds of live links pointing nowhere.

### 2. Unlinked brand mentions

Someone already wrote about you; they just did not link. Highest conversion
rate of any tactic because the editorial decision is already made.

Find mentions of the brand, its products, its founders and its published data
that do not link to the domain, then send a one-line correction request. This
also matters for AI search, where brand mentions correlate more strongly with
citation than links (see `skills/seo-geo`).

### 3. Digital PR

Pitch journalists a story, not a link. Requirements: a genuine news hook,
data or an expert quote, a named spokesperson, and speed. Newsjacking works
when you respond within hours, not days.

Accept that many placements will be nofollow or unlinked. They still drive
brand mentions, referral traffic, and secondary pickup — which is where the
followed links usually come from.

### 4. Resource and citation pages

Pages that exist to link out: university department resources, industry
association member lists, local chamber directories, "tools we use" pages.
Qualify hard for relevance; a generic directory is worthless at best.

### 5. Expert contribution and commentary

Journalist-request platforms, podcast appearances, industry panels, and
standards/working-group participation. Slow, and produces exactly the kind of
authoritative, editorially-given links that survive every update.

### 6. Guest posting — narrow rules

Legitimate when: the publication is genuinely relevant, the piece is written
for its readers, you do not pay for placement, the byline is a real person,
and the links are contextual with natural anchors (usually brand or URL).

Not legitimate when: it is scaled across dozens of sites, the anchors are
keyword-optimized, the site's business model is selling posts, or the content
is spun/AI-bulked filler. Cap it as a minority of any link mix.

### 7. Competitor gap prospecting

Domains linking to two or more competitors but not to you are proven willing
to link in your space. `skills/seo-competitive` produces this list.

```bash
claude-seo run commoncrawl_graph.py <competitor-domain> --json
claude-seo run moz_api.py <competitor-domain> --json     # if Moz credentials present
```

## Qualifying Prospects

Reject fast. Most of a prospect list is noise, and outreach volume to bad
targets is what turns a campaign into spam.

| Criterion | Reject if |
|---|---|
| Topical relevance | Unrelated to your subject area — the strongest single filter |
| Real audience | No organic traffic, no social presence, no engagement |
| Editorial standards | Publishes anything; "write for us + pricing" page |
| Outbound link profile | Links to gambling/pharma/casino spam regardless of niche |
| Content quality | Spun, translated, or bulk-generated |
| Link placement | Links would sit in a footer/sidebar link block |
| Site history | Expired domain rebuilt for links (`domain_history.py`) |

```bash
claude-seo run domain_history.py <domain> --json
```

Full quality criteria live in `skills/seo/references/backlink-quality.md` and
free source options in `skills/seo/references/free-backlink-sources.md`. Do
not use third-party "toxicity" or "spam score" numbers as a hard gate — they
are vendor models, not Google signals.

## Outreach That Gets Replies

- **Find the right person.** A named editor or author beats `info@`.
- **Subject line: specific and short.** "Broken link on your <topic> resources
  page" outperforms anything clever.
- **First line proves you read the page.** Reference the specific section.
- **One ask, one link, made easy.** Give the URL and a one-sentence suggested
  description.
- **No fake flattery, no "I loved your article!" openers, no invented
  relationships.** Editors receive dozens of these daily and pattern-match
  instantly.
- **Length: under 120 words.**
- **Follow up once**, after 5–7 days, then stop. A second follow-up is spam.
- **Never offer payment for a followed link.** If they ask for payment,
  decline or take it as `rel="sponsored"`.
- **Personalize at a rate you can sustain.** Twenty researched emails beat
  five hundred templated ones, on both response rate and reputation.

Realistic benchmarks: 5–15% reply rate on well-qualified, personalized
outreach; 1–5% conversion to a live link. Any campaign promising more is
either buying links or lying. Put these numbers in the plan so expectations
are set before the work starts.

## Anchor Text Safety

Natural profiles are dominated by brand and URL anchors. A profile heavy in
exact-match commercial anchors is the clearest fingerprint of paid link
building.

| Anchor type | Typical natural share |
|---|---|
| Brand / brand+keyword | 40–60% |
| Naked URL / domain | 15–25% |
| Generic ("here", "this page", "read more") | 10–20% |
| Partial-match / long-tail | 10–20% |
| Exact-match commercial | under 5% |

Treat these as sanity checks, not targets to engineer — engineering anchor
ratios is itself a manipulation pattern. The practical guidance is simpler:
let publishers choose their own anchor text, and stop suggesting exact-match
anchors in outreach emails.

## Measurement

Track links acquired, but report on outcomes:

- New referring **domains** (not raw link count — 50 links from one domain is
  one domain)
- Links to money pages and their internal link distribution
- Referral traffic and assisted conversions from placements
- Ranking movement for the pages targeted, against a control set
- Brand mention volume, including unlinked (feeds AI-search visibility)
- Cost per earned referring domain

Verify placements stay live — a meaningful share are removed or nofollowed
within a year:

```bash
claude-seo run verify_backlinks.py --input <links.csv> --json
```

## Output

- Linkable-asset assessment: what exists, what must be built first
- Prospect list, qualified and segmented by tactic, with rejection reasons
  recorded for transparency
- Outreach sequence with drafted, personalized templates per tactic
- Anchor-text guidance for the current profile
- Realistic timeline, expected yield ranges, and measurement plan
- Explicit list of tactics declined as policy violations, if the brief
  requested any

## Persistence Contract

If `output_dir` is provided by the audit orchestrator, write:

- `output_dir/findings/link-building.md`: asset assessment, qualified prospects,
  tactic plan, outreach templates, measurement plan
- Structured JSON-compatible findings for `audit-data.json` under the
  Link Building category
