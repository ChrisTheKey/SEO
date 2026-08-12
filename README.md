# SEO — Claude Code Skills & Plugin

This repository hosts the **Claude SEO** plugin for [Claude Code](https://claude.ai/claude-code):
**32 skills**, **25 specialist sub-agents**, ~55 bundled Python tools and **8 optional
MCP extensions** covering technical SEO, content quality (E-E-A-T), Schema.org markup,
Core Web Vitals, sitemaps, images, mobile, video, voice/answer surfaces, local SEO,
backlinks and link building, e-commerce, international SEO, competitive analysis,
penalty recovery and AI-search optimization (GEO).

The core content is vendored from the open-source project
[`AgriciDaniel/claude-seo`](https://github.com/AgriciDaniel/claude-seo) (v2.2.4, MIT),
extended locally with 7 additional specialist skills and agents.
See [NOTICE](NOTICE) for attribution and the exact list of local changes.

## Installation

### Option A — install as a plugin (recommended)

Registers this repository as a Claude Code marketplace and installs the plugin from it.
This is the only path that also activates the schema-validation hook.

```
/plugin marketplace add ChrisTheKey/SEO
/plugin install claude-seo@christhekey-seo
/seo setup
```

Working on a local clone instead? Point the marketplace at the checkout directory:

```
/plugin marketplace add /path/to/this/repo
/plugin install claude-seo@christhekey-seo
```

### Option B — copy the skills into `~/.claude`

Copies everything in this checkout into your user-level Claude config. No download,
no cloning — what you read here is what gets installed.

```bash
bash install.sh          # macOS / Linux
```

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1   # Windows
```

Remove it again with `bash uninstall.sh`.

### After installing

```
/seo setup     # creates an isolated Python env + Playwright Chromium
/seo doctor    # verifies the runtime without changing anything
```

`setup` builds a virtual environment inside Claude's persistent plugin data. No global
Python packages and no PATH shims are created.

**Requirements:** Claude Code, Python 3.10+, git.

## Commands

| Command | What it does |
|---|---|
| `/seo audit <url>` | Full site audit, parallel sub-agents, 0–100 health score |
| `/seo page <url>` | Deep single-page analysis |
| `/seo technical <url>` | Technical SEO audit (9 categories) |
| `/seo content <url>` | E-E-A-T and content quality analysis |
| `/seo content-brief <topic\|url>` | Content brief with keywords, outline, internal links |
| `/seo schema <url>` | Detect, validate and generate Schema.org markup |
| `/seo sitemap <url\|generate>` | Analyze or generate XML sitemaps |
| `/seo images <url\|optimize>` | Image SEO: on-page, SERP, file optimization |
| `/seo geo <url>` | AI-search readiness (AI Overviews, ChatGPT, Perplexity) |
| `/seo plan <business-type>` | Strategic SEO planning |
| `/seo programmatic [url\|plan]` | Programmatic SEO analysis and planning |
| `/seo competitor-pages [url\|generate]` | Competitor comparison pages |
| `/seo local <url>` | Local SEO (GBP, citations, reviews, map pack) |
| `/seo maps [cmd] [args]` | Maps intelligence (geo-grid, GBP audit, competitors) |
| `/seo hreflang [url]` | Hreflang / i18n audit and generation |
| `/seo google [cmd] [url]` | Google APIs (GSC, PageSpeed, CrUX, Indexing, GA4) |
| `/seo backlinks <url>` | Backlink profile (free: Moz, Bing, Common Crawl) |
| `/seo cluster <seed-keyword>` | SERP-based semantic clustering |
| `/seo sxo <url>` | Search Experience Optimization, personas, user stories |
| `/seo drift baseline\|compare\|history <url>` | Track SEO changes over time |
| `/seo ecommerce <url>` | Product schema, marketplace intelligence |
| `/seo mobile <url>` | Mobile SEO: content parity, mobile CWV, viewport, AMP status |
| `/seo video <url>` | Video SEO: indexing eligibility, VideoObject, thumbnails, transcripts |
| `/seo voice <url\|topic>` | Featured snippets, PAA coverage, answer-first formatting |
| `/seo penalty <url>` | Traffic-loss diagnosis, update correlation, recovery plan |
| `/seo competitive <url> [competitors]` | SERP competitors, share of voice, gap matrices |
| `/seo optimizer <url> [keyword]` | Content scoring vs ranking corpus, rewrite plan |
| `/seo link-building <url\|topic>` | Link acquisition, prospect qualification, outreach |
| `/seo flow [stage] [url\|topic]` | FLOW framework prompts (Find, Leverage, Optimize, Win, Local) |
| `/seo setup` / `/seo doctor` | Create / verify the Python runtime |

Extension commands (`/seo firecrawl`, `/seo dataforseo`, `/seo image-gen`) require the
matching extension — see below.

Full reference: [`docs/COMMANDS.md`](docs/COMMANDS.md).

## Repository layout

```
.claude-plugin/     plugin.json + marketplace.json (installable from this repo)
skills/             32 skills — skills/seo is the orchestrator, the rest are sub-skills
agents/             25 specialist sub-agents used for parallel audits
scripts/            bundled Python tooling (fetching, rendering, GSC, schema, drift, …)
bin/claude-seo      launcher that runs bundled scripts through the managed runtime
hooks/              PostToolUse schema validation (plugin installs only)
schema/ data/ pdf/  Schema.org templates, Google update history, reference docs
extensions/         8 optional MCP extensions, each with its own installer
docs/               architecture, installation, commands, MCP setup, troubleshooting
```

Never call the bundled Python scripts with a bare interpreter — run them through
`claude-seo run <script>.py`, which resolves the managed environment.

## Optional MCP extensions

Each extension adds a skill backed by an external API and installs separately from
`extensions/<name>/install.sh` (or `install.ps1`). All require your own API credentials.

`dataforseo` · `firecrawl` · `banana` (Gemini image generation) · `ahrefs` ·
`seranking` · `profound` · `bing-webmaster` · `unlighthouse`

Setup notes live in `extensions/<name>/docs/`. See
[`docs/MCP-INTEGRATION.md`](docs/MCP-INTEGRATION.md) for the general pattern.

## Local additions

Seven specialist skills and their matching sub-agents were written for this repository
and are not part of the upstream project:

`seo-mobile` · `seo-video` · `seo-voice` · `seo-penalty` · `seo-competitive` ·
`seo-optimizer` · `seo-link-building` (agent: `seo-link-builder`)

They follow the upstream skill and agent conventions, including the audit persistence
contract, and are registered in the orchestrator and audit delegation lists.

## Keeping up to date

The vendored version and upstream commit are recorded in [NOTICE](NOTICE). To pull
newer upstream releases, re-copy `skills/`, `agents/`, `scripts/`, `hooks/`, `schema/`,
`data/`, `pdf/`, `bin/`, `extensions/`, `docs/` and `.claude-plugin/plugin.json` from
[`AgriciDaniel/claude-seo`](https://github.com/AgriciDaniel/claude-seo), keep the local
changes listed in NOTICE — including the seven locally added skills and agents above —
and update the recorded version and commit.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 agricidaniel.
