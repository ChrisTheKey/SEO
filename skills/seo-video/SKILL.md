---
name: seo-video
description: >
  Video SEO specialist. VideoObject schema, video sitemaps, thumbnails,
  transcripts and captions, key moments and chapters, video indexing
  eligibility, and YouTube vs self-hosted strategy. Use when user says
  "video SEO", "VideoObject", "video schema", "video sitemap", "thumbnail",
  "transcript", "captions", "chapters", "key moments", "YouTube SEO",
  or "video rich results".
user-invocable: true
argument-hint: "[url]"
license: MIT
metadata:
  author: ChrisTheKey
  version: "1.0.0"
  category: seo
---

# Video SEO

Video is indexed by a separate pipeline with its own eligibility rules. A page
can rank perfectly in web search while its video is completely unindexed. This
skill audits the video pipeline specifically.

Schema mechanics and validation rules are owned by `skills/seo-schema`;
video sitemap syntax is shared with `skills/seo-sitemap`. Use the JSON-LD
templates in `schema/templates.json` (plugin root) rather than hand-writing
markup.

## Video Indexing Eligibility (check this first)

Google will not index a video unless all of the following hold. Most "my video
isn't showing up" cases are one of these, not a schema problem:

1. **The video is the main content of the page.** Videos in a sidebar, footer,
   background loop, or as an ancillary illustration are not indexed.
2. **One prominent video per page.** Galleries of many videos on one URL cause
   Google to pick one or none. Give each video its own URL.
3. **The video is visible on load**, not behind a tab, a click-to-load
   placeholder, or an infinite-scroll gallery.
4. **A stable, crawlable `contentUrl`** — a direct media file (MP4, WebM) or a
   supported stream. It must not be blocked in `robots.txt`, and the CDN must
   not require signed URLs that expire before crawl.
5. **A reachable `thumbnailUrl`** on a crawlable host.
6. Not `noindex`, not behind a paywall without proper paywalled-content markup.

Verify indexing state with the **Video indexing report** in Search Console
(Indexing → Video pages), which lists per-URL reasons such as "Video outside
the viewport", "No thumbnail", "Unsupported video format".

## VideoObject Schema

Required properties:

| Property | Notes |
|---|---|
| `name` | Video title. Match the on-page title, not the page `<title>` boilerplate |
| `description` | Plain text, no HTML. Describe the video, not the page |
| `thumbnailUrl` | ≥60×30px minimum; supply a high-res 16:9 image (see below) |
| `uploadDate` | ISO 8601 **with timezone offset** (`2026-05-14T08:00:00+02:00`) |

Strongly recommended:

- `duration` — ISO 8601 duration (`PT4M32S`). Required for the duration badge.
- `contentUrl` — direct media file. The single highest-value optional property;
  it lets Google fetch and understand the video itself.
- `embedUrl` — player URL. Supply both `contentUrl` and `embedUrl` when possible.
- `interactionStatistic` — view count.
- `publisher` / `creator`, `regionsAllowed`, `isFamilyFriendly`.

Live streams add `BroadcastEvent` with `isLiveBroadcast`, `startDate`,
`endDate`. Use the **Indexing API for live videos only** — it is supported for
`BroadcastEvent` and `JobPosting`, not for ordinary video pages.

Validate every block against the rules in `skills/seo-schema/SKILL.md`
(absolute URLs, `https://schema.org` context, no placeholder text).

## Key Moments / Chapters

Two mutually exclusive paths — pick one, never both:

1. **Clip markup** — you define the segments explicitly. Each `Clip` needs
   `name`, `startOffset` (seconds), and `url` with a time fragment
   (`https://example.com/video#t=30`). Use when you control the labels.
2. **SeekToAction** — you tell Google your URL time-parameter pattern and
   Google derives the moments automatically. Use for large catalogs.

For YouTube-hosted video, timestamped chapters in the video description
generate key moments automatically; no markup is needed or possible.

Key moments require a video that is already indexed and long enough to
segment. They are a presentation enhancement, not a ranking factor.

## Thumbnails

The thumbnail is the click-through driver in video results.

- **16:9 aspect ratio, minimum 1280×720**, ideally 1920×1080.
- JPG/PNG/WebP, under ~2MB, crawlable, absolute URL.
- High contrast, one clear subject, readable at ~120px wide on mobile.
- Faces and motion outperform static title cards.
- Text overlay: short, large, and never in the bottom-right corner, where the
  duration badge covers it.
- The frame must genuinely represent the video. Misleading thumbnails are
  treated as deceptive content.

## Transcripts and Captions

Text is what search engines actually read.

- **Captions** (`.vtt`/`.srt`, timed) serve users and accessibility. Auto-
  generated captions are a starting point, not a deliverable — correct names,
  jargon, and numbers.
- **On-page transcript** is the SEO asset: it puts the full spoken content in
  the indexable HTML, feeds passage-level retrieval, and gives AI-search
  surfaces something to cite.
- Publish the transcript as **real page text**, not inside a collapsed iframe
  or a JS-injected modal. In a `<details>` block is fine.
- Add speaker labels and paragraph breaks; a wall of unpunctuated ASR output
  reads as thin/auto-generated content.
- `transcript` and `caption` properties on `VideoObject` declare their presence.
- Do not paste the transcript into `description` — that property is a summary.

## YouTube vs Self-Hosted

| | YouTube embed | Self-hosted |
|---|---|---|
| Ranks in Google Video | Yes (YouTube URL usually wins the result) | Yes (your URL wins) |
| Traffic destination | youtube.com | your domain |
| CWV cost | Heavy iframe; use a facade/lite-embed | You control encoding + CDN |
| Discovery surface | YouTube search + suggested | Google Search only |
| Schema needed | Minimal (YouTube supplies its own) | Full `VideoObject` required |

Best practice for most sites: **host on YouTube for reach and embed on your
own indexable page with full `VideoObject` markup and an on-page transcript**,
using a click-to-load facade so the iframe does not wreck LCP/INP. Where the
video *is* the product (courses, paid media), self-host so your URL owns the
result.

For YouTube itself: title front-loads the query, first two description lines
carry the summary and link, chapters as timestamps, an end screen and cards,
and a custom thumbnail. Watch time and session duration drive YouTube
rankings far more than keyword placement.

## Video Sitemaps

A video sitemap is optional when your `VideoObject` markup is complete, and
valuable when it is not, or when video URLs are poorly linked internally.

- Extend the standard sitemap with the `video:` namespace, or ship a dedicated
  video sitemap referenced from the index.
- Required per entry: `video:thumbnail_loc`, `video:title`,
  `video:description`, and `video:content_loc` **or** `video:player_loc`.
- Useful extras: `video:duration` (in seconds, 1–28800),
  `video:publication_date`, `video:family_friendly`, `video:live`.
- Keep sitemap values and on-page schema consistent. Conflicting titles or
  thumbnails between the two is a common cause of ignored entries.

Generation and validation flow through `skills/seo-sitemap`.

## Output

### Video SEO Score: XX/100

- Videos detected per URL, with hosting method (YouTube / Vimeo / self-hosted)
- Indexing eligibility checklist, pass/fail with the blocking reason
- `VideoObject` validation: required and recommended property coverage
- Thumbnail assessment (dimensions, ratio, crawlability)
- Transcript/caption presence and quality
- Key moments status and which path (Clip vs SeekToAction) suits the site
- Video sitemap coverage vs videos found
- Generated JSON-LD for missing or incomplete markup
- Prioritized recommendations

## Persistence Contract

If `output_dir` is provided by the audit orchestrator, write:

- `output_dir/findings/video.md`: video inventory, eligibility blockers, schema
  validation, thumbnail/transcript findings, generated markup
- Structured JSON-compatible findings for `audit-data.json` under the
  Video category
