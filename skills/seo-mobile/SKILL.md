---
name: seo-mobile
description: >
  Mobile SEO specialist. Mobile-first indexing readiness, mobile/desktop
  content parity, viewport and tap-target checks, mobile Core Web Vitals
  (phone form factor), intrusive interstitials, and AMP status assessment.
  Use when user says "mobile SEO", "mobile-first", "mobile-friendly",
  "responsive SEO", "mobile parity", "AMP", "tap targets", "viewport",
  or "mobile usability".
user-invocable: true
argument-hint: "[url]"
license: MIT
metadata:
  author: ChrisTheKey
  version: "1.0.0"
  category: seo
---

# Mobile SEO

Mobile-first indexing is not a future state, it is the only state. Googlebot
Smartphone is the primary crawler for every site (rollout completed 2024).
What Google's mobile crawler cannot see does not exist for ranking, on any
device.

This skill owns the **dedicated mobile analysis**. Related coverage lives in:

- `skills/seo-technical/SKILL.md` §5 — mobile checks inside the technical audit
- `skills/seo-performance` / `agents/seo-performance.md` — Core Web Vitals detail
- `agents/seo-visual.md` — mobile screenshots and above-fold capture

Do not duplicate those findings. Reference them and add the mobile-specific
depth below.

## The One Check That Matters Most: Content Parity

Mobile-first indexing does **not** require a mobile version. Google's wording
is "very strongly recommended", not mandatory, and desktop-only sites can
still be indexed. The real, measurable risk is **parity loss**: content that
exists on desktop but is missing, hidden, or unreachable in the mobile
rendering that Google actually indexes.

Check every one of these between the mobile and desktop render:

| Parity element | Failure mode | Severity |
|---|---|---|
| Primary body content | Truncated / "read more" behind JS interaction | Critical |
| Headings (H1-H3) | Different or missing on mobile | High |
| Title + meta description | Different values per form factor | High |
| Structured data | JSON-LD only in desktop template | High |
| Images (with alt text) | Not loaded, or lazy-loaded past crawl | High |
| Videos + embeds | Desktop-only players | Medium |
| Internal links / navigation | Hamburger menu rendered client-side only | High |
| `robots` meta / `X-Robots-Tag` | `noindex` on the mobile template | Critical |
| Canonical + hreflang | Divergent between form factors | High |

**Lazy-loading rule:** primary content must load without user interaction.
Content that requires a tap, a scroll listener, or an "expand" click may never
be seen by the crawler. Content hidden behind tabs/accordions but present in
the DOM is fine — Google indexes it at full weight.

## Analysis Workflow

1. **Render both form factors** and diff them:

   ```bash
   claude-seo run render_page.py <URL> --mode auto --json
   ```

   Compare `raw_content` vs `content` to see what only exists after JS.
   Where a separate mobile template is served (dynamic serving or an
   `m.` subdomain), fetch with a mobile user agent and diff the extracted
   text, headings, links, and structured-data summary.

2. **Detect the mobile configuration**:
   - *Responsive* (one URL, one HTML, CSS breakpoints) — Google's
     recommendation. Fewest parity risks.
   - *Dynamic serving* (one URL, different HTML per user agent) — requires
     `Vary: User-Agent`. High parity risk.
   - *Separate URLs* (`m.example.com`) — legacy. Requires bidirectional
     `rel=canonical` / `rel=alternate`. Highest parity risk; recommend
     migration to responsive.

3. **Viewport and layout**:
   - `<meta name="viewport" content="width=device-width, initial-scale=1">`
     present, and **not** `user-scalable=no` or `maximum-scale=1` (blocks
     pinch-zoom, an accessibility failure).
   - No horizontal overflow at 360px, 390px and 412px widths.
   - Fixed-width elements (`width: 1200px`, wide tables, oversized images)
     that force side-scroll.

4. **Tap targets and legibility**:
   - Touch targets ≥ 24×24 CSS px (WCAG 2.2 AA minimum), 44×44 recommended.
   - ≥ 8px spacing between adjacent targets.
   - Body text ≥ 16px; no browser-forced font boosting.

5. **Intrusive interstitials** (a real ranking signal since 2017):
   - Full-screen popups covering main content immediately on load — penalized.
   - Standalone interstitials the user must dismiss before reading — penalized.
   - Allowed: cookie/legal consent banners, age verification, login walls for
     genuinely private content, and reasonably sized top/bottom banners.

6. **Mobile Core Web Vitals** — always evaluate phone form factor separately:

   ```bash
   claude-seo run pagespeed_check.py <URL> --json
   claude-seo run crux_history.py <URL> --json
   ```

   CrUX field data is segmented by form factor; a passing desktop score tells
   you nothing about the mobile 75th percentile. INP in particular degrades on
   mobile hardware. Thresholds and interpretation live in
   `skills/seo/references/cwv-thresholds.md`.

7. **Mobile-specific resource blocking**: confirm `robots.txt` does not block
   the CSS/JS bundles the mobile template needs. A blocked mobile stylesheet
   makes the page look unstyled and broken to the crawler.

## The Mobile Usability Report Is Gone

Google **retired the Mobile Usability report in Search Console on
December 1, 2023**, along with the Mobile-Friendly Test tool and its API.
Do not tell users to "check the Mobile Usability report" — it no longer
exists. Use instead:

- Lighthouse / PageSpeed Insights (mobile strategy) for lab diagnostics
- CrUX phone-segment data for field truth
- Chrome DevTools device emulation, or `render_page.py` with a mobile viewport
- Manual checks on a real device for tap targets and interstitials

## AMP: Legacy, Not a Recommendation

AMP has been optional for Top Stories since the June 2021 Page Experience
update, the AMP badge is gone from search results, and Google's own guidance
now treats Core Web Vitals on the canonical page as the goal.

- **Do not recommend adopting AMP** for new sites. There is no ranking bonus.
- **Existing AMP**: assess maintenance cost vs benefit. Most publishers are
  better served by deprecating AMP and fixing the canonical page's CWV.
- **If deprecating AMP**: keep the AMP URLs 301-redirecting to canonical,
  remove `<link rel="amphtml">`, and verify the canonical page passes CWV
  *before* the cutover, not after.
- Flag AMP pages that have drifted out of content parity with their canonical
  — a common and silently damaging state.

## Scoring

| Category | Weight | Pass criteria |
|---|---|---|
| Content parity | 35% | No Critical/High parity gaps |
| Mobile CWV (field) | 25% | LCP ≤2.5s, INP ≤200ms, CLS ≤0.1 at p75 phone |
| Viewport & layout | 15% | Correct viewport tag, no horizontal scroll, zoom allowed |
| Tap targets & legibility | 10% | ≥24px targets, ≥16px body text |
| Interstitials | 10% | No intrusive full-screen interruption |
| Crawlable resources | 5% | Mobile CSS/JS not blocked in robots.txt |

## Output

### Mobile SEO Score: XX/100

- Mobile configuration detected (responsive / dynamic / separate URLs)
- Parity diff table with per-element pass/fail and evidence
- Mobile CWV field vs lab comparison
- Usability findings (viewport, tap targets, interstitials)
- AMP status and recommendation
- Prioritized fixes with severity and expected impact

## Persistence Contract

If `output_dir` is provided by the audit orchestrator, write:

- `output_dir/findings/mobile.md`: parity diff, usability findings, mobile CWV,
  AMP assessment, prioritized recommendations
- Structured JSON-compatible findings for `audit-data.json` under the
  Mobile category
