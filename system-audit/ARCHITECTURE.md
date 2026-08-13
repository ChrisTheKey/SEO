# ARCHITECTURE — Aufbau und End-to-End-Datenfluss

**Repository:** `ChrisTheKey/SEO` · **Version:** claude-seo 2.2.4 (vendored)
**Stand:** 2026-08-13

Dieses Dokument beschreibt, wie das System tatsächlich aufgebaut ist — nicht,
wie es geplant war. Alle Aussagen sind an Dateien belegt.

---

## 1. Was für ein System das ist

Ein **Claude-Code-Plugin**. Es gibt keinen Server, keinen Daemon, keinen
Scheduler und keine Anwendung im klassischen Sinn. Das System besteht aus drei
Schichten:

```
┌──────────────────────────────────────────────────────────────┐
│  Schicht 1 — ANWEISUNGEN (Markdown, wird vom Modell gelesen) │
│  skills/*/SKILL.md  ·  agents/*.md  ·  */references/*.md     │
│  → definiert Kommandos, Rollen, Prüfschritte, Schwellwerte   │
├──────────────────────────────────────────────────────────────┤
│  Schicht 2 — AUSFÜHRUNGSSTEUERUNG (Bash + stdlib-Python)     │
│  bin/claude-seo  →  scripts/runtime.py                       │
│  → Interpreter-Suche, venv-Verwaltung, Skript-Allowlist      │
├──────────────────────────────────────────────────────────────┤
│  Schicht 3 — WERKZEUGE (53 Python-Skripte, ~20.900 Zeilen)   │
│  scripts/*.py                                                │
│  → HTTP, Rendering, Parsing, externe APIs, SQLite, Reports   │
└──────────────────────────────────────────────────────────────┘
```

Der eigentliche „Prozessor" ist die Claude-Code-Session. Sie liest Schicht 1,
entscheidet, ruft Schicht 2 über das `Bash`-Tool auf, bekommt JSON zurück und
schreibt am Ende Dateien über das `Write`-Tool. **Diese Steuerlogik existiert
nirgends als Programmcode.**

---

## 2. Komponentenübersicht

### 2.1 Skills (25)

Markdown-Dateien mit YAML-Frontmatter (`name`, `description`, `user-invocable`,
`argument-hint`, `license`, `metadata`). Der Orchestrator ist `skills/seo/SKILL.md`.

```
skills/seo/                  Orchestrator: 30 Kommandos, Routing, Delegationsregeln
├── references/              13 Referenzdateien, on-demand geladen:
│   cwv-thresholds · eeat-framework · schema-types · quality-gates ·
│   backlink-quality · free-backlink-sources · local-seo-signals ·
│   local-schema-types · maps-api-endpoints · maps-free-apis ·
│   maps-gbp-checklist · maps-geo-grid · thinking-framework
│
skills/seo-audit             Voll-Audit + Scoring-Gewichte + Output-Schema
skills/seo-page              Einzelseite
skills/seo-technical         9 technische Kategorien
skills/seo-content           E-E-A-T, Lesbarkeit, Thin Content
skills/seo-content-brief     Content-Brief mit Keywords, Outline, interne Links
skills/seo-schema            Schema.org erkennen/validieren/generieren
skills/seo-sitemap           XML-Sitemaps
skills/seo-images            Bild-SEO
skills/seo-geo               AI-Search (AI Overviews, ChatGPT, Perplexity)
skills/seo-local             GBP, Citations, Reviews, Map Pack
skills/seo-maps              Geo-Grid, GBP-Audit, Competitor-Radius (3 Tiers)
skills/seo-backlinks         Moz / Bing / Common Crawl
skills/seo-cluster           SERP-basiertes semantisches Clustering
skills/seo-sxo               Search Experience Optimization, Personas
skills/seo-drift             Baseline-/Vergleichsmonitoring (SQLite)
skills/seo-ecommerce         Produkt-Schema, Marketplaces, UCP
skills/seo-hreflang          i18n, Content-Parity, Locale-Formate
skills/seo-plan              Strategie, 6 Branchentemplates
skills/seo-programmatic      Programmatic SEO
skills/seo-competitor-pages  Vergleichsseiten
skills/seo-google            GSC / PSI / CrUX / Indexing / GA4
skills/seo-flow              FLOW-Framework, 36 Prompt-Dateien
skills/seo-dataforseo        Spiegel der DataForSEO-Extension
skills/seo-image-gen         Spiegel der Banana-Extension
```

### 2.2 Sub-Agents (18)

Alle mit `model: sonnet`. Werden bei `/seo audit` parallel gespawnt.
Rollen- und Tool-Tabelle siehe `SYSTEM_OVERVIEW.md`, Abschnitt 2.3.

Zwei Agents haben erweiterte Rechte: `seo-cluster` und `seo-sxo` besitzen
zusätzlich `WebSearch`. `seo-dataforseo` hat statt `Bash` einen MCP-Namensraum
(`mcp__dataforseo__*`).

### 2.3 Runtime (`bin/claude-seo` + `scripts/runtime.py`)

**`bin/claude-seo`** — Bash, nutzt bis zur Interpreter-Findung ausschließlich
Shell-Builtins. Suchreihenfolge:
`CLAUDE_SEO_PYTHON` → `py -3` → `python3` → `python`. Jeder Kandidat wird auf
`>= 3.10` geprüft. Ein Override wird als Pfad-Argument behandelt, nie als
Shell-Kommando (Injection-Schutz).

**`scripts/runtime.py`** — nur Standardbibliothek. Drei Kommandos:

| Kommando | Wirkung |
|---|---|
| `setup [--skip-browser]` | venv unter `<data_dir>/.venv` anlegen, `requirements.txt` installieren, Chromium via `playwright install chromium`, Import-Smoke-Test (`bs4, lxml, playwright, requests, trafilatura`), dann **atomarer Austausch** mit Rollback und Zustandsmarker |
| `doctor [--json]` | read-only Statusbericht ohne absolute Pfade und ohne Umgebungswerte |
| `run [--extension X] <script.py> [args…]` | führt ein **allowlisted** Skript in der venv aus, ohne Shell, mit erhaltenem Exit-Code und UTF-8-erzwungenen Streams |

Zustandsmarker `runtime-state.json` enthält: `runtime_schema` (aktuell 1),
`plugin_version`, `requirements_sha256`, `python` (Major.Minor), `browser_ready`.
Weicht einer der ersten drei Werte ab, gilt die Umgebung als nicht bereit.
Eine reine Versionsdifferenz ist verträglich und wird beim nächsten Setup
mitgezogen.

**Datenverzeichnis-Auflösung** (`_data_dir`), in dieser Reihenfolge:
1. `CLAUDE_SEO_DATA_DIR` (Override)
2. `CLAUDE_PLUGIN_DATA` (Plugin-Modus)
3. Plattform-Fallback: `%LOCALAPPDATA%` / `~/Library/Application Support` /
   `$XDG_DATA_HOME` bzw. `~/.local/share`, jeweils `+ /claude-seo`
4. sonst Repo-Root (Modus `manual`)

`_configured_data_dir()` verweigert Dateisystem-Root und `$HOME` — Schutz gegen
destruktives `shutil.rmtree`.

**Allowlist:** `ALLOWED_CORE_SCRIPTS` enthält 50 Einträge. Auf der Platte liegen
53 Skripte. Differenz (verifiziert): `release_sign.py` und `verify_release.py`
sind **nicht** aufrufbar; `runtime.py` selbst ist explizit ausgeschlossen.

### 2.4 Hooks

`hooks/hooks.json` registriert einen `PostToolUse`-Hook auf `Edit|Write`.
Der Aufruf geht über `hooks/run-python-hook.js` (Node-Wrapper, sucht einen
Python-Interpreter und erkennt Windows-Store-Stubs) auf
`hooks/validate-schema.py`. Zweck: erzeugtes JSON-LD sofort validieren.

**Einschränkung:** Der Hook wird nur bei Plugin-Installation aktiv.
`install.sh` weist am Ende selbst darauf hin, dass die Hook-Dateien beim
Kopier-Installer nur „best-effort" mitgehen.

### 2.5 Extensions (8, optional)

Jede Extension ist selbstständig (`install.sh`, teils `install.ps1`,
`uninstall.sh`), installiert einen Skill-Spiegel nach `~/.claude/skills/` und
trägt bei Bedarf einen MCP-Server in `~/.claude/settings.json` ein.
Alle MCP-Pakete sind versionsgepinnt.

| Extension | Paket / API | Ergänzt |
|---|---|---|
| dataforseo | `dataforseo-mcp-server@2.8.10` | Live-SERP, Keywords, Backlinks, OnPage, Business Listings, AI-Visibility |
| firecrawl | `firecrawl-mcp@3.11.0` | Vollständiges Site-Crawling / URL-Discovery |
| banana | `@ycse/nanobanana-mcp@1.1.1` | Bildgenerierung via Gemini |
| ahrefs | `@ahrefs/mcp@0.0.11` | Backlinks, organische Keywords |
| seranking | SE Ranking API | AI Share-of-Voice |
| profound | Profound API | LLM-Citation-Tracking |
| bing-webmaster | Bing WMT API | Bing-Daten + IndexNow |
| unlighthouse | `unlighthouse@0.13.5` | Multi-Page-Lighthouse, lokal |

---

## 3. End-to-End-Datenfluss

### 3.1 Gesamtbild

```
        [ Mensch ]
             │  tippt: /seo audit https://example.com
             ▼
   ┌───────────────────────────────────────────┐
   │  Claude Code Session                      │
   │  lädt skills/seo/SKILL.md                 │
   └───────────────┬───────────────────────────┘
                   │ Routing
                   ▼
   ┌───────────────────────────────────────────┐
   │  skills/seo-audit/SKILL.md                │
   │  1 Homepage rendern                       │
   │  2 Business-Typ erkennen  (Modell-Logik)  │
   │  3 Crawl (Prosa, kein Code!)              │
   │  4 Agents spawnen                         │
   └───────────────┬───────────────────────────┘
                   │
    ┌────────┬─────┴────┬────────┬────────┬────────┬────────┐
    ▼        ▼          ▼        ▼        ▼        ▼        ▼
 technical content   schema  sitemap    perf   visual     geo      (immer)
    │        │          │        │        │        │        │
    └────────┴──────────┴───┬────┴────────┴────────┴────────┘
                            │  bedingt zusätzlich:
                            │  google (Creds) · backlinks (Moz/Bing)
                            │  local (Local-Business) · maps (+DataForSEO)
                            │  cluster (Content-Signale) · sxo (immer im Voll-Audit)
                            │  drift (Baseline existiert) · ecommerce (Shop erkannt)
                            ▼
            ┌───────────────────────────────────┐
            │  Jeder Agent:                     │
            │  Bash → claude-seo run <x>.py     │
            └───────────────┬───────────────────┘
                            ▼
            ┌───────────────────────────────────┐
            │  scripts/runtime.py               │
            │  · Allowlist-Prüfung              │
            │  · Readiness-Prüfung (sonst Exit 3)│
            │  · venv-Python + PLAYWRIGHT_PATH  │
            └───────────────┬───────────────────┘
                            ▼
        ┌───────────────────┴────────────────────┐
        ▼                                        ▼
 ┌──────────────────┐                  ┌────────────────────┐
 │ Ziel-Website     │                  │ Externe APIs       │
 │ url_safety.py    │                  │ Google · Moz ·     │
 │ → DNS auflösen   │                  │ Bing · DataForSEO ·│
 │ → IPs prüfen     │                  │ Common Crawl       │
 │ → IP pinnen      │                  └─────────┬──────────┘
 │ requests/Playwright                           │
 └────────┬─────────┘                            │
          └──────────────────┬───────────────────┘
                             ▼
                    JSON auf stdout
                             ▼
            ┌───────────────────────────────────┐
            │  Agent-Kontext → Orchestrator     │
            │  Aggregation, Scoring (Modell)    │
            └───────────────┬───────────────────┘
                            ▼
            ┌───────────────────────────────────┐
            │  Write-Tool → {domain}-audit/     │
            │  FULL-AUDIT-REPORT.md             │
            │  ACTION-PLAN.md                   │
            │  audit-data.json                  │
            │  findings/*.md  screenshots/      │
            └───────────────┬───────────────────┘
                            ▼ (optional, manuell)
            claude-seo run google_report.py → PDF/HTML
```

### 3.2 Sicherer HTTP-Pfad im Detail (`url_safety.py`)

Für jeden nutzergesteuerten Abruf:

1. `validate_url()` — Schema `http(s)`, Hostname vorhanden, harte Blockliste
   (`localhost`, Cloud-Metadaten-Endpunkte), IP-Literale in privaten/reservierten
   Bereichen abgewiesen. Kein DNS.
2. `validate_url_strict()` — `socket.getaddrinfo`, **jede** zurückgegebene
   Adresse gegen `is_safe_ip()` (privat, loopback, reserved, link-local,
   multicast, unspecified → Ablehnung). Rückgabe: normalisierte URL + gepinnte IP.
3. `_pin_dns()` — Kontextmanager, der den OS-Resolver für die Dauer des Requests
   auf die geprüfte IP festnagelt. Host-Header und TLS-SNI behalten den
   Originalhostnamen; nur das `connect()`-Ziel wird ersetzt.
4. `safe_requests_get/head/session()` bzw.
   `make_safe_playwright_route_handler()` für den Browserpfad.
5. Zusätzlich: `_reject_authority_confusion()` gegen URLs mit manipulierter
   Authority-Komponente.

Skripte, die **feste Vendor-Endpunkte** ansprechen (`pagespeed_check`,
`crux_history`, `moz_api`, `bing_webmaster`, `commoncrawl_graph`,
`indexing_notify`) importieren `url_safety` nicht direkt, validieren die
**Ziel-URL des Kunden** aber über `validate_url` aus `google_auth`
(je 2–4 Aufrufstellen, verifiziert). Ausnahme: `dataforseo_merchant.py`
enthält **keinen** `validate_url`-Aufruf.
`sync_flow.py` hat eine eigene Host-Allowlist (`api.github.com`, nur HTTPS,
5-MB-Limit).

### 3.3 Der Drift-Pfad — der einzige mit echter Zustandsführung

```
/seo drift baseline <url>
  → drift_baseline.py
      normalize_url()      Schema/Host lowercase, Default-Ports weg,
                           Query sortiert, UTM entfernt, Trailing Slash weg
      validate_url()       via google_auth
      fetch_page.py        HTML holen
      parse_html.py        Elemente extrahieren
      pagespeed_check.py   optional, per --skip-cwv abschaltbar
      SHA-256 über HTML-Body und Schema-Inhalt
      INSERT in SQLite: ~/.cache/claude-seo/drift/baselines.db

/seo drift compare <url>
  → drift_compare.py
      lädt jüngste Baseline (oder --baseline-id N)
      holt aktuellen Stand
      wendet 17 Regeln in 3 Schweregraden an (CRITICAL / WARNING / INFO)
      INSERT in comparisons
      JSON-Diff auf stdout

/seo drift history <url>   → drift_history.py, Zeitreihe aus SQLite
drift_report.py <json>     → HTML-Report
```

Alle SQL-Zugriffe sind parametrisiert (`?`), ausdrücklich dokumentiert in
`skills/seo-drift/SKILL.md` und im Docstring von `drift_compare.py`.

---

## 4. Bruchstellen im Datenfluss

| # | Bruchstelle | Konsequenz |
|---|---|---|
| 1 | **Kein Crawler-Code.** „max 500 pages, 5 concurrent, 1 s delay" steht nur in `skills/seo-audit/SKILL.md`. | Der Site-Crawl ist Improvisation des Modells über Einzel-Fetches, sofern nicht die Firecrawl-Extension installiert ist. Rate-Limits und robots.txt werden nicht programmatisch durchgesetzt. |
| 2 | **Audit erzeugt keine Drift-Baseline.** | Monitoring über Zeit funktioniert nur bei manueller Vorarbeit. |
| 3 | **Scoring lebt im Modell.** Gewichte stehen in Markdown, es gibt keine Scoring-Funktion. | Nicht reproduzierbar, nicht testbar, nicht auditierbar. |
| 4 | **Maps Tier 0 ohne Code.** Overpass/Nominatim/Geoapify sind nur in `skills/seo/references/maps-free-apis.md` beschrieben. | Ohne DataForSEO liefert `/seo maps` nur Checklisten. |
| 5 | **`release_sign.py`, `verify_release.py` nicht in der Allowlist.** | Toter Code, nicht über die Runtime aufrufbar. |
| 6 | **Hook nur im Plugin-Modus.** | Bei Kopier-Installation entfällt die Schema-Validierung stillschweigend. |
| 7 | **`sync_flow.py` zieht live von `api.github.com/repos/AgriciDaniel/flow`.** | Externe Abhängigkeit von einem fremden, unkontrollierten Repository zur Laufzeit. `flow-prompts.lock` (SHA-256-Baseline) mildert das, verhindert es aber nicht. |
| 8 | **`MANUAL_EXTENSION_SKILLS`-Fallback** in `runtime.py` sucht Banana-Skripte unter `root.parent/seo-image-gen/scripts`. | Pfadauflösung außerhalb des Plugin-Roots — funktioniert nur im Kopier-Installationslayout. |
| 9 | **Keine Verbindung zwischen zwei Läufen.** | Kein Run-Kontext, keine IDs, keine Idempotenz, kein Resume nach Abbruch. |

---

## 5. Ausführungsumgebung — Ist-Zustand in diesem Container

Verifiziert mit `./bin/claude-seo doctor --json` (read-only):

```json
{
  "browser_ready": false,
  "mode": "manual",
  "plugin_version": "2.2.4",
  "python_version": "3.11",
  "ready": false,
  "reasons": [
    "managed environment is missing",
    "runtime_schema changed",
    "requirements_sha256 changed",
    "python changed"
  ]
}
```
Exit-Code 3.

Zusätzlich geprüft (System-Python 3.11):

| Paket | Status |
|---|---|
| requests | vorhanden |
| bs4, lxml, playwright, trafilatura, matplotlib, numpy, googleapiclient, weasyprint, openpyxl | **fehlen** |

Node ist vorhanden (v22.22.2, npx 10.9.7) — Voraussetzung für die MCP-Extensions
und den Hook-Wrapper ist damit erfüllt.

**Bedeutung:** In dieser Session ist kein einziges Analyse-Skript lauffähig.
Ein produktiver Test erfordert `/seo setup` (venv + Chromium-Download).

---

## 6. Skalierungs- und Betriebsperspektive

Falls dieses System jemals serverseitig laufen soll, sind das die
architektonischen Blocker — jeder davon ist ein Umbau, keine Konfiguration:

1. **`~`-gebundene Pfade.** `~/.config/claude-seo`, `~/.cache/claude-seo`,
   `~/.claude/settings.json`, `<data_dir>/.venv`. Mehrmandantenbetrieb erfordert
   eine Mandanten-Dimension in allen Pfaden.
2. **Zugangsdaten als Umgebungsvariablen in einer JSON-Datei.** Für Serverbetrieb
   wäre ein Secret-Manager Pflicht.
3. **Kein Job-Modell.** Kein Queueing, keine Wiederaufnahme, keine Nebenläufigkeits-
   kontrolle außer dem Setup-Lock.
4. **Kein Logging.** Keine strukturierten Logs, keine Run-IDs, keine Metriken.
   Fehler landen als Text auf stderr (immerhin redigiert).
5. **Kosten sind nur für DataForSEO erfasst** (`dataforseo_costs.py` mit
   JSON-Ledger und Datei-Lock). Google-, Moz- und Bing-Quotas werden nicht getrackt.
6. **Der eigentliche Rechenaufwand liegt beim Modell**, nicht auf der Maschine.
   Ein Server skaliert hier nichts — die begrenzende Ressource ist
   Claude-Kontext und API-Quota der Fremddienste.
