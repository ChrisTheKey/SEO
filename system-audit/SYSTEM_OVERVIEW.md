# SYSTEM OVERVIEW — Bestandsaufnahme

**Repository:** `ChrisTheKey/SEO` (lokaler Checkout: `/home/user/SEO`)
**Branch der Analyse:** `claude/system-audit-analysis-7n47tn`
**Stand:** 2026-08-13
**Analysemethode:** vollständige statische Analyse aller 316 Dateien im Checkout
(kein Ausführen von Scrapern, keine Netzwerkabfragen, keine Änderungen an
bestehenden Dateien). Ein einziger schreibender Vorgang: dieses Audit-Verzeichnis.

---

## 0. Wichtigste Feststellung vorab

**Dieses Repository ist keine Lead-Generierungs-Maschine.**

Die Aufgabenstellung fragt nach Lead-Durchlauf, CRM, Suchradius, Trefferanzahl,
Datenbank-Servern usw. Nichts davon existiert in diesem Projekt — weder als Code
noch als Konfiguration noch als Plan in der Dokumentation.

Was tatsächlich vorliegt:

> Ein **Claude-Code-Plugin für SEO-Analyse**. Es besteht aus Markdown-Anweisungen
> (Skills + Sub-Agents), die Claude selbst steuern, und aus 53 gebündelten
> Python-CLI-Tools, die Webseiten abrufen, parsen, gegen externe SEO-APIs prüfen
> und JSON auf stdout ausgeben. Es gibt keinen Server, keinen Dienst, keine
> laufende Anwendung, keine Warteschlange, keine zentrale Datenbank und keinen
> Scheduler.

Der Code ist **vendored** — kopiert — aus dem Open-Source-Projekt
`AgriciDaniel/claude-seo`, Version **v2.2.4**, Commit `09d37c7b…` (siehe `NOTICE`).
Der einzige eigene Anteil dieses Repos sind: `README.md`, `NOTICE`, `.gitignore`,
`install.sh` / `install.ps1` / `uninstall.sh` und die Umbiegung von
`.claude-plugin/marketplace.json` auf `ChrisTheKey/SEO`. Es gibt genau **einen
Commit** in der Historie (`95b73b8 Add Claude SEO skills, agents and plugin manifests`).

Falls das Ziel eine Lead-Maschine (Branche + Region → Firmenliste → Anreicherung
→ CRM) ist, dann ist das ein **Neubau**. Dieses Repo liefert dafür brauchbare
Bausteine (sichere HTTP-Fetcher, HTML-Parser, DataForSEO-Anbindung,
Business-Listings-Skill), aber keine Pipeline.

---

## 1. Repository- und Ordnerstruktur

Der vollständige, bereinigte Baum liegt in `system-audit/PROJECT_TREE.txt`.
Verdichtete Ansicht:

```
SEO/
├── .claude-plugin/          Plugin- + Marketplace-Manifest (Installierbarkeit)
│   ├── plugin.json          name: claude-seo, version 2.2.4
│   └── marketplace.json     owner: ChrisTheKey, source: ./
├── agents/                  18 Sub-Agent-Definitionen (Markdown + YAML-Frontmatter)
├── bin/claude-seo           Bash-Launcher → sucht Python ≥3.10, startet runtime.py
├── data/google-updates.json Historie von Google-Core-Updates (Referenzdaten)
├── docs/                    7 Dokumente (Architektur, Commands, Installation, MCP,
│                            Migration v1→v2, Troubleshooting, Repo-Workflow)
├── extensions/              8 optionale MCP-Erweiterungen, je mit eigenem Installer
│   ├── ahrefs/  banana/  bing-webmaster/  dataforseo/
│   └── firecrawl/  profound/  seranking/  unlighthouse/
├── hooks/                   PostToolUse-Hook: JSON-LD-Schema-Validierung
│   ├── hooks.json           Hook-Registrierung (matcher: Edit|Write)
│   ├── run-python-hook.js   Node-Wrapper, findet einen Python-Interpreter
│   └── validate-schema.py   eigentliche Validierung
├── pdf/google-seo-reference.md   Referenztext zu Google-SEO-Grundlagen
├── schema/templates.json    Schema.org-JSON-LD-Vorlagen
├── scripts/                 53 Python-CLI-Tools (~20.900 Zeilen)
├── skills/                  25 Skills (je SKILL.md + optional references/, assets/)
├── install.sh / install.ps1 / uninstall.sh   Kopier-Installer nach ~/.claude
├── requirements.txt         Python-Abhängigkeiten mit CVE-Kommentaren
├── pyproject.toml           Metadaten + ruff-Konfiguration (kein Build-Target)
├── README.md / LICENSE / NOTICE
└── system-audit/            ← NEU, diese Bestandsaufnahme
```

### Funktion der wichtigsten Bausteine

| Pfad | Funktion | Nachweis |
|---|---|---|
| `skills/seo/SKILL.md` | **Orchestrator.** Definiert alle `/seo …`-Kommandos, Routing zu Sub-Skills, Delegations-Logik für Audits | Datei, Zeilen 1–80 |
| `skills/seo-audit/SKILL.md` | Voll-Audit: Crawl-Parameter (max. 500 Seiten), Delegation an bis zu 15 Spezialisten, Scoring-Gewichte, Output-Dateien, `audit-data.json`-Schema | Datei, Z. 13–110 |
| `skills/seo-*/` | 21 fachliche Sub-Skills (technical, content, schema, sitemap, images, geo, local, maps, backlinks, cluster, sxo, drift, ecommerce, hreflang, plan, programmatic, competitor-pages, content-brief, page, google, flow) | Verzeichnis |
| `agents/seo-*.md` | 18 Sub-Agents mit YAML-Frontmatter (`model: sonnet`, `tools: …`). Werden bei `/seo audit` parallel gespawnt | alle 18 Dateien geprüft |
| `scripts/runtime.py` | **Kern der Ausführungsschicht.** Nur Standardbibliothek. Drei Kommandos: `setup` (venv + Playwright), `doctor` (read-only Status), `run <script.py>` (Allowlist-geschützt) | 404 Zeilen |
| `scripts/url_safety.py` | SSRF-/DNS-Rebinding-Schutz: `validate_url_strict()` löst DNS auf, prüft jede IP, pinnt die Adresse für die Dauer des Requests | 622 Zeilen |
| `scripts/fetch_page.py` | HTTP-Abruf mit Charset-Erkennung, Googlebot-UA-Vergleich zur SPA-Erkennung, optionales Rendering | 250+ Zeilen |
| `scripts/render_page.py` | Playwright-Rendering (SPA), Accessibility-Tree | 600 Zeilen |
| `scripts/parse_html.py` | Extraktion: title, meta, canonical, hreflang, h1–h6, images, interne/externe Links, JSON-LD | 250+ Zeilen |
| `scripts/drift_baseline.py` / `drift_compare.py` / `drift_history.py` / `drift_report.py` | Einziges Modul mit **echter Persistenz**: SQLite unter `~/.cache/claude-seo/drift/baselines.db` | 429 / 610 / – / 376 Zeilen |
| `scripts/google_*.py`, `gsc_*.py`, `ga4_report.py`, `pagespeed_check.py`, `crux_history.py`, `indexing_notify.py`, `keyword_planner.py`, `nlp_analyze.py`, `youtube_search.py` | Google-API-Schicht | siehe `SERVICES.md` |
| `scripts/google_report.py` | Report-Generator (HTML/PDF via WeasyPrint, Charts via matplotlib) — mit 2.707 Zeilen die mit Abstand größte Datei | `wc -l` |
| `hooks/` | Validiert bei jedem `Edit`/`Write` erzeugtes JSON-LD. **Nur bei Plugin-Installation aktiv**, nicht beim Kopier-Installer | `install.sh` Schlusshinweis |
| `extensions/*/install.sh` | Trägt MCP-Server in `~/.claude/settings.json` ein, inkl. Zugangsdaten in `env`-Block | `extensions/dataforseo/install.sh` Z. 108–151 |

**Nicht vorhanden** (verifiziert per `find`): kein `Dockerfile`, kein
`docker-compose*`, kein `.github/workflows`, keine CI-Konfiguration, keine
Test-Suite, kein `Makefile`, kein `.mcp.json`, kein `.claude/`-Verzeichnis,
kein Lockfile für Python/Node, keine Deployment- oder Infrastrukturdatei.

---

## 2. CLAUDE.md und Claude-Code-Instruktionen

### 2.1 CLAUDE.md

**Es existiert keine `CLAUDE.md`** — weder im Root noch in einem Unterverzeichnis
(`find . -iname "CLAUDE.md"` → leer). Ebenso wenig `.claude/settings.json`,
`.claude/rules`, `.mcp.json` oder eine sonstige projektweite Claude-Konfiguration
im Repo.

Die gesamte „Systemlogik" steckt stattdessen in den **Skill- und Agent-Dateien**,
die Claude Code zur Laufzeit lädt.

### 2.2 Wo die Regeln tatsächlich stehen

| Ebene | Datei(en) | Was dort geregelt ist |
|---|---|---|
| Kommando-Routing | `skills/seo/SKILL.md` | 30 `/seo …`-Kommandos → Sub-Skill-Mapping |
| Orchestrierung | `skills/seo/SKILL.md`, `skills/seo-audit/SKILL.md` | Welche Agents wann parallel gespawnt werden, inkl. bedingter Spawns |
| Fachlogik | 25 × `skills/*/SKILL.md` | Prüfschritte, Schwellwerte, Reportstruktur je Disziplin |
| Rollen | 18 × `agents/seo-*.md` | Rolle, Modell (`sonnet`), erlaubte Tools |
| Referenzwissen | `skills/*/references/*.md` (ca. 60 Dateien) | On-demand geladene Fakten (CWV-Schwellen, Schema-Typen, E-E-A-T, API-Endpunkte, Quality Gates) |
| Wiederkehrende Prompts | `skills/seo-flow/references/prompts/**` (36 Prompt-Dateien) | FLOW-Framework: Find / Leverage / Optimize / Win / Local |
| Hooks | `hooks/hooks.json` | PostToolUse auf `Edit|Write` → Schema-Validierung |
| Guardrails | verstreut, siehe unten | |

### 2.3 Rollen der Sub-Agents (aus dem Frontmatter, vollständig)

Alle 18 Agents laufen auf `model: sonnet`.

| Agent | Rolle | Tools laut Frontmatter |
|---|---|---|
| `seo-technical` | Crawlability, Indexierbarkeit, Security, URL-Struktur, JS-Rendering | Read, Bash, Write, Glob, Grep |
| `seo-content` | E-E-A-T, Lesbarkeit, Thin Content, AI-Zitierfähigkeit | Read, Bash, Write, Grep |
| `seo-schema` | Strukturierte Daten erkennen, validieren, generieren | Read, Bash, Write |
| `seo-sitemap` | XML-Sitemaps validieren/generieren, Quality Gates | Read, Bash, Write, Glob |
| `seo-performance` | Core Web Vitals messen und bewerten | Read, Bash, Write |
| `seo-visual` | Screenshots, Mobile-Rendering, Above-the-Fold (Playwright) | Read, Bash, Write |
| `seo-geo` | AI-Crawler-Zugang, llms.txt, Zitierfähigkeit | Read, Bash, WebFetch, Glob, Grep, Write |
| `seo-local` | GBP-Signale, NAP, Reviews, Local Schema | Read, Bash, WebFetch, Glob, Grep, Write |
| `seo-maps` | Geo-Grid-Ranking, GBP-Audit, Competitor-Radius | Read, Bash, WebFetch, Glob, Grep, Write |
| `seo-backlinks` | Moz, Bing Webmaster, Common Crawl, Verifikations-Crawler | Read, Bash, Write, Glob, Grep |
| `seo-cluster` | Semantisches Clustering | WebSearch, WebFetch, Read, Write, Bash, Glob, Grep |
| `seo-sxo` | Page-Type, User Stories, Personas | Read, Bash, WebFetch, WebSearch, Glob, Grep, Write |
| `seo-drift` | Baseline-Vergleich, Regressionserkennung | Read, Bash, Write, Glob, Grep |
| `seo-ecommerce` | Produkt-Schema, Marketplace-Intelligenz | Read, Bash, Write, Glob, Grep |
| `seo-google` | GSC, PSI, CrUX, GA4 | Read, Bash, Write, Glob, Grep |
| `seo-flow` | Auswahl und Anwendung der FLOW-Prompts | Read, WebFetch, Glob, Grep |
| `seo-dataforseo` | DataForSEO-Daten (MCP-Spiegel) | Read, Write, Glob, Grep, `mcp__dataforseo__*` |
| `seo-image-gen` | OG-/Social-Bild-Audit + Generierungsplan (MCP-Spiegel) | Read, Bash, Glob, Grep |

### 2.4 Nachweisbare Guardrails

* **Runtime-Allowlist** (`scripts/runtime.py`): `claude-seo run` akzeptiert nur
  50 namentlich gelistete Skript-Basenames; Pfad-Traversal wird durch
  Regex + `resolve()`-Elternvergleich geblockt. Argumente werden ohne Shell
  weitergereicht.
* **Datenverzeichnis-Schutz**: `_configured_data_dir()` verweigert Dateisystem-Root
  und `$HOME` als Runtime-Verzeichnis (verhindert destruktives `rmtree`).
* **Redaction**: `runtime.py` maskiert in Fehlermeldungen URLs mit Credentials,
  Query-Strings, E-Mail-Adressen und `token|password|secret|api_key`-Muster;
  `$HOME` wird zu `<home>`.
* **Kein `pip install` durch das Modell**: `skills/seo/SKILL.md` schreibt
  ausdrücklich vor, bei „setup required" auf `/seo setup` zu verweisen und
  keine globale Installation zu improvisieren.
* **SSRF/DNS-Rebinding**: `url_safety.py` ist verbindlich für jedes Skript, das
  nutzergesteuerte URLs abruft; IP-Pinning für die Dauer des Requests.
* **OAuth-Token-Rechte**: `google_auth.py` schreibt `~/.config/claude-seo/oauth-token.json`
  atomar mit `0o600` und repariert Alt-Rechte (`0o644`) beim Laden.
* **Fachliche Quality Gates**: z. B. Location-Page-Limits (Warnung bei 30, harter
  Stopp bei 50), Schema-Deprecation-Bewusstsein, FID→INP erzwungen
  (`docs/ARCHITECTURE.md`, „Design Principles").
* **Keine erfundenen Daten**: mehrere Skills verlangen Quellenangaben
  (`data/google-updates.json`: `"policy": "Every entry must cite …"`).
* **MCP-Versions-Pinning**: alle MCP-Server werden mit exakter Version installiert
  (z. B. `dataforseo-mcp-server@2.8.10`, `firecrawl-mcp@3.11.0`).

---

## 3. Aktueller Workflow der Maschine

### 3.1 Kompaktform

```
Input (URL / Keyword / Business-Typ, als CLI-Argument eines /seo-Kommandos)
   ↓
Orchestrator  skills/seo/SKILL.md            (Claude interpretiert Markdown)
   ↓
Sub-Skill     skills/seo-<bereich>/SKILL.md
   ↓
Sub-Agents    agents/seo-*.md   (parallel, model: sonnet)
   ↓
Tool-Aufruf   Bash → bin/claude-seo run <script>.py  → scripts/runtime.py
   ↓
Ausführung    venv-Python → scripts/<script>.py
                 ├─ HTTP:      url_safety → requests / Playwright
                 └─ APIs:      Google / Moz / Bing / DataForSEO / Common Crawl
   ↓
Rückgabe      JSON auf stdout  →  zurück in den Agent-Kontext
   ↓
Aggregation   Claude verrechnet Agent-Ergebnisse zum Health Score (0–100)
   ↓
Output        Markdown-Reports + audit-data.json + Screenshots
              im Arbeitsverzeichnis unter {domain}-audit/
              optional: HTML/PDF via google_report.py
```

**Entscheidend:** Die Verkettung der Schritte ist **keine Software**. Es gibt
keine Pipeline-Datei, keinen Workflow-Runner, kein n8n, keinen Scheduler. Die
Reihenfolge steht in Prosa in Markdown und wird von Claude zur Laufzeit
interpretiert. Die einzige echte Programmschicht ist `runtime.py` +
die einzelnen Skripte.

### 3.2 Schritt-für-Schritt: eine URL durch das System

Beispiel `/seo audit https://example.com` (Ablauf aus `skills/seo-audit/SKILL.md`,
`skills/seo/SKILL.md`, `scripts/runtime.py` rekonstruiert):

1. **Kommando-Erkennung** — `skills/seo/SKILL.md` (`user-invocable: true`,
   `argument-hint: "[command] [url]"`) mappt `audit` auf `skills/seo-audit`.
2. **Runtime-Check** — bei jedem `claude-seo run` prüft
   `runtime.py::_status()` Existenz der venv, Runtime-Schema, SHA-256 der
   `requirements.txt` und die Python-Minor-Version. Bei Abweichung: Exit 3 und
   die Anweisung „`/seo setup` ausführen".
3. **Homepage rendern** — `claude-seo run render_page.py <url> --mode auto --json`
   → `scripts/render_page.py`, Playwright/Chromium aus dem Runtime-Datenverzeichnis
   (`PLAYWRIGHT_BROWSERS_PATH`). Liefert raw HTML, rendered HTML, Text, SPA-Status.
4. **Business-Typ-Erkennung** — Claude klassifiziert anhand von Homepage-Signalen
   (SaaS / Local / E-Commerce / Publisher / Agency / Other). Reine Modell-Logik,
   kein Code.
5. **Crawl** — internen Links folgen, max. 500 Seiten, robots.txt beachten,
   30 s Timeout, 5 parallele Requests, 1 s Delay. **Wichtig:** Diese Parameter
   stehen als Prosa in `skills/seo-audit/SKILL.md`; es gibt kein Crawler-Skript,
   das sie durchsetzt. Der Crawl wird faktisch von Claude über wiederholte
   `fetch_page.py`-Aufrufe (oder die Firecrawl-Extension) improvisiert.
6. **Parallele Delegation** — 8 Agents immer, bis zu 7 weitere bedingt:
   * `seo-google` nur wenn `claude-seo run google_auth.py --check` Credentials meldet
   * `seo-backlinks` nur wenn `backlinks_auth.py --check` Moz/Bing findet
   * `seo-maps` nur wenn Local-Business **und** DataForSEO-MCP verfügbar
   * `seo-drift` nur wenn `drift_history.py <url>` eine Baseline findet
   * `seo-ecommerce` / `seo-local` / `seo-cluster` je nach erkanntem Typ
7. **Analyse je Agent** — jeder Agent ruft seine Skripte über
   `claude-seo run …` auf, z. B. `parse_html.py`, `pagespeed_check.py`,
   `sitemap_discovery.py`, `schema_generate.py`, `content_quality.py`,
   `capture_screenshot.py`. Jedes Skript gibt JSON auf stdout aus.
8. **Aggregation & Scoring** — Claude gewichtet: Technical 22 %, Content 23 %,
   On-Page 20 %, Schema 10 %, Performance 10 %, AI Search 10 %, Images 5 %.
   Die Verrechnung erfolgt im Modell, **nicht** im Code.
9. **Persistenz der Ergebnisse** — Claude schreibt per `Write`-Tool nach
   `{domain}-audit/`: `FULL-AUDIT-REPORT.md`, `ACTION-PLAN.md`,
   `audit-data.json`, `findings/*.md`, `screenshots/`.
10. **Optionaler Report** — `claude-seo run google_report.py --type full --data
    {domain}-audit/audit-data.json --domain <domain> --output-dir {domain}-audit/`
    erzeugt A4-PDF mit Charts (matplotlib) und Layout (WeasyPrint).
11. **Nachlauf (nicht automatisch)** — `drift_baseline.py` müsste separat
    aufgerufen werden, damit spätere Audits vergleichen können.

### 3.3 Ausdrücklich nicht verbundene Teile

| Bruchstelle | Beschreibung |
|---|---|
| **Audit ↔ Drift** | Ein Audit legt **keine** Baseline an. Drift-Monitoring wird nur wirksam, wenn der Nutzer `/seo drift baseline <url>` manuell vorher ausgeführt hat. |
| **Crawl-Spezifikation ↔ Code** | „max 500 pages, 5 concurrent, 1 s delay" ist Prosa. Kein Skript setzt das durch. Ohne Firecrawl-Extension existiert kein echter Crawler. |
| **Scoring ↔ Code** | Health Score und Gewichte sind reine Modellarithmetik; kein deterministischer Rechenweg, kein Test. |
| **Maps-Tier-0 ↔ Code** | `skills/seo/references/maps-free-apis.md` beschreibt Overpass / Nominatim / Geoapify, es existiert **kein** Skript dafür. Nur Dokumentation. |
| **Extensions ↔ Kern** | MCP-Extensions werden separat installiert und schreiben in `~/.claude/settings.json`. Ohne Installation degradieren Skills stillschweigend auf niedrigere Tiers. |
| **`release_sign.py` / `verify_release.py`** | Liegen in `scripts/`, sind aber **nicht** in `ALLOWED_CORE_SCRIPTS` — über `claude-seo run` nicht aufrufbar (verifiziert per Diff Allowlist ↔ Verzeichnis). |
| **Hook ↔ Kopier-Installation** | Der Schema-Validierungs-Hook greift nur bei Plugin-Installation; `install.sh` sagt das selbst am Ende an. |
| **`sync_flow.py` ↔ Upstream** | Zieht FLOW-Prompts live von `api.github.com/repos/AgriciDaniel/flow` — Abhängigkeit von einem fremden, nicht kontrollierten Repo. |

---

## 4. Echter Beispielinput

Im Repository existieren **keine Eingabe-Fixtures, keine Testdaten und keine
gespeicherten Beispiel-Requests**. Es gibt keinen `tests/`-Ordner (laut `NOTICE`
bewusst nicht mitvendored) und keine Sample-JSON-Dateien.

Die real vorhandenen Inputs sind die **Kommando-Signaturen** aus den Skills.
Belegte Beispiele (wörtlich aus dem Code/den Skills):

**a) Auf Claude-Ebene (das, was der Nutzer tippt):**

```
/seo audit https://example.com
/seo page https://example.com/pricing
/seo cluster "wärmepumpe förderung"
/seo local https://example.com
/seo maps grid "zahnarzt" "Zürich"
/seo drift baseline https://example.com
/seo google gsc https://example.com
/seo plan local-service
```

**b) Auf CLI-Ebene (das, was tatsächlich ausgeführt wird — aus den SKILL.md-Dateien):**

```bash
claude-seo run render_page.py https://example.com --mode auto --json
claude-seo run sitemap_discovery.py https://example.com --json
claude-seo run parse_html.py --url https://example.com --json
claude-seo run agent_ux_check.py https://example.com --json
claude-seo run moz_api.py metrics https://example.com --json
claude-seo run commoncrawl_graph.py example.com --json
claude-seo run drift_baseline.py https://example.com --skip-cwv
claude-seo run dataforseo_merchant.py search "<keyword>" --marketplace google
claude-seo run google_report.py --type full --data example.com-audit/audit-data.json \
    --domain example.com --output-dir example.com-audit/
```

**c) Argumentstruktur (aus `argparse`, nachgewiesen):**

`scripts/fetch_page.py`
```
url                    (positional, Pflicht)
--output / -o          Zieldatei
--timeout / -t         Default 30 Sekunden
--no-redirects
--user-agent           Default: Chrome-UA mit Suffix "ClaudeSEO/2.0"
--render               auto | always | never
```

`scripts/drift_baseline.py`
```
url                    (positional, Pflicht)
--skip-cwv             überspringt den PageSpeed-Abruf (spart API-Quota)
```

Es gibt **keine** Parameter für Branche, Region, Suchradius oder
Ergebnisanzahl in den Kern-Skripten. Die einzigen geografischen Parameter
liegen im Maps-Skill (`<keyword> <location>`, 7×7-Geo-Grid als Default) und
setzen die DataForSEO-Extension voraus.

---

## 5. Zugehöriger Beispieloutput

**Es existiert im Repository kein einziger echter Output-Artefakt.** Das ist
beabsichtigt: `.gitignore` schließt `output/`, `*-AUDIT-REPORT.md`,
`ACTION-PLAN.md`, `report.html`, `*.db`, `charts/` usw. explizit aus. Ich habe
keinen Lauf ausgeführt und erfinde deshalb keine Ergebnisse.

Was nachweisbar existiert, ist das **vorgesehene Output-Schema**:

### 5.1 Audit-Envelope (`{domain}-audit/audit-data.json`) — wörtlich aus `skills/seo-audit/SKILL.md`

```json
{
  "summary": {
    "health_score": 0,
    "business_type": "detected type",
    "top_findings": [],
    "quick_wins": []
  },
  "categories": [
    {
      "name": "Technical SEO",
      "score": 0,
      "what_works": [],
      "findings": [
        {
          "title": "Finding title",
          "severity": "Critical|High|Medium|Low|Info",
          "description": "Evidence-backed detail",
          "recommendation": "Specific fix"
        }
      ]
    }
  ],
  "action_plan": {
    "phases": [
      {"name": "Phase 1: Critical Fixes", "timeframe": "Week 1", "items": []},
      {"name": "Phase 2: High-Impact Improvements", "timeframe": "Weeks 2-3", "items": []},
      {"name": "Phase 3: Content & Authority", "timeframe": "Month 2", "items": []},
      {"name": "Phase 4: Monitoring & Iteration", "timeframe": "Ongoing", "items": []}
    ]
  },
  "artifacts": {
    "findings_dir": "findings/",
    "screenshots_dir": "screenshots/"
  }
}
```

### 5.2 Skript-Output `drift_baseline.py` — Struktur aus dem Code (Z. 370–400)

```json
{
  "status": "ok",
  "baseline_id": 0,
  "url": "<normalisierte URL>",
  "timestamp": "<ISO-8601 UTC>",
  "summary": {
    "title": "<title-Tag>",
    "meta_description": "<auf 80 Zeichen gekürzt + '...'>",
    "canonical": "<canonical-URL>",
    "robots": "<meta robots>",
    "h1": "<H1-Text>",
    "h2_count": 0,
    "h3_count": 0,
    "schema_count": 0,
    "og_tag_count": 0,
    "cwv_captured": false,
    "status_code": 200,
    "html_hash": "<erste 12 Zeichen des SHA-256>..."
  }
}
```

### 5.3 Skript-Output `parse_html.py` — Feldliste aus dem Code

```
title, meta_description, meta_robots, canonical,
open_graph{}, twitter_card{}, hreflang[{lang, href}],
h1[], h2[], h3[], h4[], h5[], h6[],
images[{src, alt, …}],
links{internal[], external[]},
schema[]        (aus allen <script type="application/ld+json">)
```

### 5.4 Dateiartefakte eines Voll-Audits (laut `skills/seo-audit/SKILL.md`)

```
{domain}-audit/
├── FULL-AUDIT-REPORT.md      Gesamtbefund
├── ACTION-PLAN.md            priorisiert: Critical > High > Medium > Low
├── audit-data.json           siehe 5.1
├── findings/technical.md, content.md, schema.md, performance.md, visual.md, …
├── screenshots/              Desktop + Mobile (nur mit Playwright)
└── (optional) <domain>-report.pdf   via google_report.py
```

Sensible Daten: entfällt — es liegen keine realen Ausgaben vor, die maskiert
werden müssten.

---

## 6. APIs und externe Services

Vollständige Tabelle mit Zweck, Datei und Status: **`system-audit/SERVICES.md`**.

Kurzfassung: 14 Google-/Fremd-APIs sind im Python-Code implementiert
(GSC, PSI, CrUX, Indexing, GA4, Google Ads/Keyword Planner, Cloud NLP,
YouTube, Moz, Bing Webmaster, IndexNow, Common Crawl, DataForSEO REST,
GitHub API). 8 weitere Dienste hängen an optionalen MCP-Extensions.
Kein einziger API-Key ist im Repository hinterlegt — geprüft per
Muster-Scan über alle Dateien (Google-, OpenAI-, GitHub-, Slack-Token-Formate
und PEM-Header): **keine Treffer**.

**Nicht verwendet, entgegen der Vermutung in der Aufgabenstellung:**
OpenAI, Anthropic-API (direkt), Apify, Proxy-Dienste, E-Mail-Versand,
n8n, CRM-Systeme, Cloud Storage, Vector-DB.

---

## 7. Aktuelle Datenspeicherung

Details: **`system-audit/DATA_STORAGE.md`**. Kurzfassung:

| Ort | Typ | Inhalt |
|---|---|---|
| `~/.cache/claude-seo/drift/baselines.db` | **SQLite** | Tabellen `baselines`, `comparisons` — einzige echte DB |
| `~/.cache/claude-seo/commoncrawl/*.json` | JSON-Cache | Common-Crawl-Domaindaten |
| `~/.config/claude-seo/google-api.json` | JSON-Config | Pfade + API-Key-Referenzen für Google |
| `~/.config/claude-seo/oauth-token.json` | JSON, `0600` | OAuth-Token (Secret) |
| `~/.config/claude-seo/backlinks-api.json` | JSON-Config | Moz-/Bing-Zugänge |
| `~/.claude/settings.json` | JSON | MCP-Server + **Zugangsdaten im Klartext** |
| `<data_dir>/.venv`, `ms-playwright/`, `runtime-state.json` | Laufzeitumgebung | Python-venv, Chromium, Statusmarker |
| Arbeitsverzeichnis `{domain}-audit/` | Markdown/JSON/PNG/PDF | Auditergebnisse (gitignored) |

**Keine** PostgreSQL, MySQL, Supabase, Google Sheets, Vector-DB, kein CRM,
kein Cloud-Bucket. Alles liegt lokal im Home-Verzeichnis desjenigen, der
Claude Code ausführt.

---

## 8. Aktueller technischer Stand

### Stabil / produktiv

Bewertung „stabil" heißt hier: der Code ist vollständig, konsistent, defensiv
geschrieben und stammt aus einem gepflegten Upstream-Release. **Kein Punkt ist in
dieser Umgebung durch einen Lauf verifiziert** — die Runtime ist hier nicht
installiert (`claude-seo doctor --json` → `ready: false`, siehe unten).

* **Runtime-Schicht** (`bin/claude-seo`, `scripts/runtime.py`) — sauber gebaut:
  Allowlist, atomarer venv-Austausch mit Rollback, Setup-Lock gegen Parallelläufe,
  Zustandsmarker über requirements-SHA und Python-ABI. Verifiziert lauffähig:
  `doctor` läuft und meldet korrekt „setup required".
* **URL-Sicherheit** (`url_safety.py`) — SSRF, DNS-Rebinding, Authority-Confusion,
  IP-Pinning. Wird von allen Skripten mit nutzergesteuerten URLs importiert.
* **Skill-/Agent-Definitionen** — 25 + 18 Dateien, konsistentes Frontmatter,
  vollständige Prosa. Fachlich dicht und aktuell (INP statt FID,
  Schema-Deprecations 2024–2026, GBP-Deprecation-Lint).
* **Google-API-Schicht** — Service-Account, OAuth mit Refresh, API-Key und
  Env-Fallback; Token-Rechte werden aktiv gehärtet.
* **Drift-Modul** — einziges Modul mit vollständiger Persistenz und
  parametrisierten SQL-Queries.
* **Plugin-Installierbarkeit** — Manifeste sind gültig und auf dieses Repo
  umgebogen; Installation über `/plugin marketplace add ChrisTheKey/SEO` plausibel.

### Experimentell

* **`/seo maps` Tier 0** — Overpass / Nominatim / Geoapify nur dokumentiert,
  kein Code. Ohne DataForSEO faktisch eine Checkliste.
* **`seo-flow`** — 36 Prompt-Dateien plus `flow-prompts.lock`; `sync_flow.py`
  lädt sie live aus einem fremden GitHub-Repo nach.
* **`dataforseo_normalize.py`** — enthält ausdrücklich als „Placeholder for
  future seo-social skill" markierte Normalizer (Social, Reviews).
* **Banana / Gemini-Bildgenerierung** — eigene Skriptsammlung in
  `extensions/banana/scripts/`, jedoch außerhalb der Kern-Allowlist und nur über
  `--extension banana` erreichbar; `MANUAL_EXTENSION_SKILLS` enthält einen
  Sonderpfad-Fallback, der auf Verzeichnisse **oberhalb** des Plugin-Roots zeigt.
* **`google_report.py`** — 2.707 Zeilen, hängt an WeasyPrint + matplotlib +
  numpy; PDF-Rendering ist erfahrungsgemäß umgebungsabhängig (Systembibliotheken).

### Baustellen

Vollständig priorisiert in **`system-audit/KNOWN_ISSUES.md`**. Die gravierendsten:

1. **Keine Tests, keine CI** — 20.900 Zeilen Python ohne einen einzigen Test;
   `NOTICE` bestätigt, dass Upstream-CI und Tests bewusst nicht vendored wurden.
2. **Runtime hier nicht einsatzbereit** — `doctor` meldet
   `managed environment is missing`, `runtime_schema changed`,
   `requirements_sha256 changed`, `python changed`; `browser_ready: false`.
   Von 10 geprüften Kern-Abhängigkeiten ist im System-Python nur `requests`
   vorhanden (bs4, lxml, playwright, trafilatura, matplotlib, googleapiclient,
   weasyprint, openpyxl, numpy fehlen).
3. **Credentials im Klartext in `~/.claude/settings.json`** — die Extension-Installer
   schreiben `DATAFORSEO_USERNAME`/`DATAFORSEO_PASSWORD` als `env`-Werte in die
   MCP-Konfiguration (Datei immerhin `0600`, atomar geschrieben).
4. **Zwei tote Skripte** — `release_sign.py`, `verify_release.py` sind nicht in
   der Allowlist und damit nicht ausführbar.
5. **Kein Crawler** — die Audit-Crawl-Parameter existieren nur als Text.
6. **Kein `CLAUDE.md`** — projektweite Konventionen sind nirgends festgehalten.
7. **Vendoring ohne Update-Pfad** — Aktualisierung erfolgt laut `README` per
   manuellem Neukopieren; keine Automatisierung, kein Diff-Schutz.
8. **Ein einziger Commit** — keine nachvollziehbare Änderungshistorie, kein
   Vergleichspunkt bei Upstream-Updates.

### Geplant (im Code/in Docs vorgesehen, nicht umgesetzt)

* `seo-social`-Skill (Platzhalter in `dataforseo_normalize.py`, Z. 307 & 345)
* Rückwärts-Verlinkung in Content-Clustern über
  `incoming_link_placeholder`-Marker (`skills/seo-cluster/references/execution-workflow.md`)
* Zwei-Remote-Workflow public/private (`docs/WORKFLOW-public-private.md`) —
  beschreibt Remotes `origin` + `aimh` des **Upstream**-Projekts; in diesem
  Repo existiert dieses Setup nicht
* Migrationspfad v1→v2 (`docs/MIGRATION-v1-to-v2.md`) — für Bestandsnutzer des
  Upstream-Projekts, für dieses Repo gegenstandslos

---

## 9. Kritische Architekturprüfung

Vollständig und priorisiert in **`system-audit/KNOWN_ISSUES.md`**.
Die Kernpunkte für eine Infrastrukturentscheidung:

* **Es gibt nichts zu hosten.** Das System ist ein Satz Dateien, der in
  `~/.claude` eines Entwicklerrechners liegt und dessen „Prozessor" die
  Claude-Code-Session ist. Ein Server, eine Datenbank oder ein CRM würden an
  dieser Architektur nichts betreiben — es existiert kein Dienst, der darauf laufen könnte.
* **Single Point of Failure ist die Claude-Session.** Fällt sie aus, gibt es
  keinen Zustand, kein Resume, keine Wiederaufnahme. Ergebnisse existieren nur
  als Dateien im Arbeitsverzeichnis.
* **Keine Persistenz zwischen Läufen** außer Drift-SQLite und dem
  Common-Crawl-Cache. Zwei Audits derselben Domain wissen nichts voneinander.
* **Keine Nachvollziehbarkeit.** Kein strukturiertes Logging, keine Run-IDs,
  keine Metriken, keine Kostenerfassung außer dem DataForSEO-Ledger.
* **Nicht deterministisch.** Score, Gewichtung und Reportinhalt entstehen im
  Modell. Zwei Läufe auf derselben Seite können unterschiedliche Zahlen
  liefern — ohne Test, der das aufdeckt.
* **Schlechte Mehrbenutzer-/Mehrmandanten-Fähigkeit.** Alle Pfade sind
  `~`-relativ (`~/.config/claude-seo`, `~/.cache/claude-seo`, `~/.claude`).
  Ein Serverbetrieb mit mehreren Kunden erzwingt eine Umschreibung der Pfadlogik.

---

## 10. Abschlussbericht

**Aktueller Input:**
Ein `/seo <kommando> <url|keyword|business-type>`-Aufruf innerhalb einer
Claude-Code-Session. Darunter CLI-Aufrufe der Form
`claude-seo run <script>.py <url> [--json …]`. Keine Branchen-, Radius- oder
Ergebnisanzahl-Parameter im Kern; geografische Parameter nur im Maps-Skill und
nur mit DataForSEO-Extension.

**Kernprozess:**
Claude liest Markdown-Skills → wählt Sub-Skill → spawnt bis zu 15 Sub-Agents
parallel → jeder Agent ruft gebündelte Python-Skripte über eine
allowlist-geschützte Runtime auf → Skripte holen HTML (SSRF-gehärtet) bzw.
externe SEO-APIs → JSON zurück in den Modellkontext → Claude aggregiert zu
Health Score und Aktionsplan → schreibt Markdown/JSON-Dateien ins
Arbeitsverzeichnis.

**Aktueller Output:**
Dateien unter `{domain}-audit/`: `FULL-AUDIT-REPORT.md`, `ACTION-PLAN.md`,
`audit-data.json`, `findings/*.md`, `screenshots/`, optional PDF.
Zusätzlich JSON auf stdout pro Skript. **Im Repository existiert kein einziges
reales Output-Beispiel** — alle Ausgabepfade sind gitignored.

**APIs/Services:**
Google (GSC, PSI, CrUX, Indexing, GA4, Ads/Keyword Planner, Cloud NLP, YouTube,
Gemini via Extension), Moz, Bing Webmaster + IndexNow, Common Crawl, DataForSEO,
GitHub API (FLOW-Sync), Playwright/Chromium lokal. Optional per MCP: Firecrawl,
Ahrefs, SE Ranking, Profound, Unlighthouse. Kein OpenAI, kein Apify, kein CRM,
kein n8n, kein E-Mail-Dienst.

**Datenspeicherung:**
Ausschließlich lokal im Home des ausführenden Nutzers: eine SQLite-Datei für
Drift-Baselines, JSON-Caches, JSON-Konfigurationen, OAuth-Token (`0600`),
MCP-Zugangsdaten in `~/.claude/settings.json`, Ergebnisdateien im
Arbeitsverzeichnis. Keine Serverdatenbank, kein Cloud-Speicher.

**Was funktioniert:**
Die Runtime-Schicht (verifiziert: `doctor` läuft), die Sicherheitsschicht für
URLs, die Google-Auth-Schicht, das Drift-Modul mit echter SQLite-Persistenz,
das komplette Skill-/Agent-Regelwerk und die Plugin-Installierbarkeit. Der Code
ist überdurchschnittlich defensiv geschrieben (Allowlists, Redaction, atomare
Writes, Rollback, Rechte-Härtung).

**Was fehlt:**
Jede Form von Automatisierung ohne Mensch in der Schleife. Konkret: Tests, CI,
Logging, Run-IDs, ein echter Crawler, deterministisches Scoring, Idempotenz,
Wiederaufnahme nach Abbruch, Mehrmandantenfähigkeit, ein `CLAUDE.md`,
ein Update-Pfad zum Upstream — und, gemessen an der Fragestellung: **jede
Lead-, CRM- oder Datenbank-Komponente**.

**Größte technische Risiken:**
1. Kein einziger Test bei ~21.000 Zeilen Python, das gesamte Verhalten hängt an
   Modellinterpretation von Prosa.
2. Nicht deterministische Ergebnisse ohne Verifikationsmöglichkeit.
3. Zugangsdaten im Klartext in `~/.claude/settings.json` — bei Serverbetrieb
   ein direktes Sicherheitsproblem.
4. Vollständige Abhängigkeit von einem fremden Upstream-Repo ohne
   Update-Automatik und ohne Historie (ein einziger Commit).
5. Architektur ist auf einen Einzelplatz zugeschnitten (`~`-Pfade, kein
   Zustand, kein Dienst) und lässt sich nicht ohne Umbau serverseitig betreiben.

**Empfohlener nächster Schritt:**
**Keine Infrastruktur bestellen.** Zuerst muss geklärt werden, ob das Zielbild
(offenbar eine Lead-Maschine) überhaupt etwas mit diesem Repo zu tun hat. Dieses
Projekt ist ein Entwicklerwerkzeug für die interaktive SEO-Analyse — es hat
keinen Serverbedarf, keinen Datenbankbedarf und keinen CRM-Bezug. Wenn eine
Lead-Pipeline gebaut werden soll, ist das ein separates Projekt; aus diesem Repo
wiederverwendbar wären dann `url_safety.py`, `fetch_page.py`, `render_page.py`,
`parse_html.py` und die DataForSEO-Business-Listings-Anbindung.
Konkreter erster Schritt ohne jede Infrastruktur: `/seo setup` auf einem
Arbeitsrechner ausführen, `/seo audit` einmal vollständig gegen eine echte
Domain laufen lassen und den erzeugten Output prüfen — erst dann existiert eine
Faktenbasis für Kapazitäts- und Infrastrukturentscheidungen.
