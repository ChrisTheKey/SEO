# SERVICES — APIs, Modelle und externe Abhängigkeiten

**Repository:** `ChrisTheKey/SEO` · **Stand:** 2026-08-13

Erfasst sind ausschließlich Dienste, die im Code oder in der Konfiguration
nachweisbar sind. **Es werden keine Schlüsselwerte genannt — nur Dienstnamen,
Variablennamen und Speicherorte.**

**Ergebnis des Secret-Scans:** Über alle 316 Dateien wurde nach den üblichen
Token-Mustern gesucht (Google `AIza…`, OpenAI `sk-…`, GitHub `ghp_…`,
Slack `xox…`, PEM-Header für private Schlüssel). **Keine Treffer.**
Im Repository liegen keine Zugangsdaten.

---

## 1. Statuslegende

| Status | Bedeutung |
|---|---|
| **implementiert** | Vollständiger Code vorhanden, Endpunkt und Auth-Pfad nachweisbar. In dieser Umgebung nicht ausgeführt (Runtime nicht installiert). |
| **extension** | Funktion existiert nur nach separater Installation einer MCP-Extension. |
| **nur dokumentiert** | Dienst wird in Skills/Referenzen beschrieben, es gibt **keinen** Code dafür. |
| **infrastruktur** | Kein SEO-Datendienst, sondern Teil der Werkzeugkette. |

---

## 2. Google-Dienste

| Service | Zweck | Verwendende Datei | Auth (nur Namen) | Status |
|---|---|---|---|---|
| Google Search Console API | Suchleistung (Klicks, Impressionen, CTR, Position), URL-Inspection | `scripts/gsc_query.py`, `scripts/gsc_inspect.py`, `scripts/google_auth.py` | Service Account **oder** OAuth; `GOOGLE_APPLICATION_CREDENTIALS`, `GSC_PROPERTY` | implementiert |
| PageSpeed Insights API | Lab-Performance, Lighthouse-Kategorien | `scripts/pagespeed_check.py` | `GOOGLE_API_KEY` (Header `X-Goog-Api-Key`) | implementiert |
| Chrome UX Report (CrUX) API | Core-Web-Vitals-Felddaten, 25-Wochen-Historie | `scripts/crux_history.py`, `scripts/pagespeed_check.py` | `GOOGLE_API_KEY` | implementiert |
| Google Indexing API | URL-Änderungen/Löschungen an Google melden | `scripts/indexing_notify.py` | Service Account | implementiert |
| Google Analytics Data API (GA4) | Organischer Traffic, Trends | `scripts/ga4_report.py` | Service Account + `GA4_PROPERTY_ID`; Lib `google-analytics-data` | implementiert |
| Google Ads API / Keyword Planner | Suchvolumen, Keyword-Ideen | `scripts/keyword_planner.py` | Google-Ads-Credentials; Lib `google-ads` | implementiert |
| Google Cloud Natural Language API | Entitäten, Sentiment, Kategorien | `scripts/nlp_analyze.py` | `GOOGLE_API_KEY` | implementiert |
| YouTube Data API v3 | Video-SEO-Recherche | `scripts/youtube_search.py` | `GOOGLE_API_KEY` | implementiert |
| Google OAuth 2.0 | Browser-Flow + Token-Refresh | `scripts/google_auth.py` (`accounts.google.com`, `oauth2.googleapis.com`) | `client_secret*.json` (Pfad wird gespeichert, **nie** der Wert), Token unter `~/.config/claude-seo/oauth-token.json`, Rechte `0600` | implementiert |
| Google Gemini (`generativelanguage.googleapis.com`) | KI-Bildgenerierung für SEO-Assets | `extensions/banana/scripts/generate.py`, `edit.py`, `batch.py` | `GOOGLE_AI_API_KEY`, `NANOBANANA_MODEL` | extension |
| Google Web Risk / Knowledge Graph Search | in `skills/seo-google/references/supplementary-apis.md` erwähnt | — | — | nur dokumentiert |

**Genutzte Google-Scopes** liegen in `scripts/google_auth.py` (`SCOPES`,
`OAUTH_SCOPES`). Konfigurationsdatei: `~/.config/claude-seo/google-api.json`
(enthält Pfade und ggf. den API-Key — deshalb schützenswert).

---

## 3. SEO-Datendienste

| Service | Zweck | Verwendende Datei | Auth (nur Namen) | Status |
|---|---|---|---|---|
| Moz API (`api.moz.com`) | Domain Authority, Page Authority, Spam Score, Linking Root Domains, Anchor Texts | `scripts/moz_api.py`, `scripts/backlinks_auth.py` | `MOZ_API_KEY`; Config `~/.config/claude-seo/backlinks-api.json` | implementiert |
| Bing Webmaster Tools API (`ssl.bing.com/webmaster/api.svc`) | Eingehende Links, Anchor-Texte, Site-Vergleiche | `scripts/bing_webmaster.py`, `scripts/backlinks_auth.py` | `BING_WEBMASTER_API_KEY` | implementiert |
| IndexNow (`api.indexnow.org`, `www.bing.com/indexnow`) | URL-Einreichung bei Bing/Yandex u. a. | `scripts/indexnow_submit.py` | `INDEXNOW_KEY`, `INDEXNOW_KEY_LOCATION` | implementiert |
| Common Crawl (`data.commoncrawl.org`) | Web-Graph: PageRank, harmonische Zentralität, Domain-Präsenz | `scripts/commoncrawl_graph.py` | **keine** — kostenlos, kein Schlüssel | implementiert |
| DataForSEO REST (`api.dataforseo.com`) | Merchant/Marketplace-Daten (Google Shopping, Amazon), Kostenkontrolle | `scripts/dataforseo_merchant.py`, `scripts/dataforseo_costs.py`, `scripts/dataforseo_normalize.py` | `DATAFORSEO_USERNAME`, `DATAFORSEO_PASSWORD` | implementiert |
| DataForSEO MCP (`dataforseo-mcp-server@2.8.10`) | Live-SERP, Keywords, Backlinks, OnPage, Business Listings, AI-Visibility, LLM-Mentions | `extensions/dataforseo/`, `agents/seo-dataforseo.md` | dieselben Variablen, als `env` in `~/.claude/settings.json` | extension |
| Firecrawl MCP (`firecrawl-mcp@3.11.0`) | Vollständiges Site-Crawling, URL-Discovery | `extensions/firecrawl/` | Firecrawl-API-Key (Abfrage im Installer) | extension |
| Ahrefs MCP (`@ahrefs/mcp@0.0.11`) | Backlinks, organische Keywords | `extensions/ahrefs/` | Ahrefs-Zugang | extension |
| SE Ranking API | AI Share-of-Voice (ChatGPT, Gemini, Perplexity, AI Overviews) | `extensions/seranking/` | SE-Ranking-Zugang | extension |
| Profound API | LLM-Citation-Tracking mit Zeitreihen | `extensions/profound/` | Profound-Zugang | extension |
| Unlighthouse (`unlighthouse@0.13.5`) | Multi-Page-Lighthouse, läuft **lokal** | `extensions/unlighthouse/`, `scripts/unlighthouse_run.py` | keine | extension |

---

## 4. Sonstige externe Endpunkte

| Service | Zweck | Datei | Status |
|---|---|---|---|
| GitHub API (`api.github.com`) | Nachladen der FLOW-Prompts aus `AgriciDaniel/flow` | `scripts/sync_flow.py` (eigene Host-Allowlist, HTTPS-Zwang, 5-MB-Limit) | implementiert |
| IPTC Vocabulary (`cv.iptc.org`) | Kennzeichnung KI-generierter Bilder (`trainedAlgorithmicMedia` u. a.) — feste Vokabular-URIs, kein API-Call | `scripts/iptc_ai_label.py` | implementiert |
| schema.org / validator.schema.org | Referenz und Validierungshinweise für JSON-LD | `schema/templates.json`, `skills/seo-schema/**` | nur dokumentiert |
| Overpass API (`overpass-api.de`) | POI-/Wettbewerbersuche, Maps-Tier 0 | `skills/seo/references/maps-free-apis.md` | **nur dokumentiert — kein Code** |
| Nominatim (`nominatim.openstreetmap.org`) | Geocoding, Maps-Tier 0 | dito | **nur dokumentiert — kein Code** |
| Geoapify (`api.geoapify.com`) | POI-Suche, Maps-Tier 0 | dito | **nur dokumentiert — kein Code** |

---

## 5. Infrastruktur / Laufzeit

| Komponente | Zweck | Nachweis | Status |
|---|---|---|---|
| Claude Code + Claude-Modelle | Der eigentliche Orchestrator. Alle 18 Sub-Agents deklarieren `model: sonnet`. Es gibt **keine** direkte Anthropic-API-Anbindung im Code — das Modell ist die Ausführungsumgebung, kein aufgerufener Dienst. | `agents/*.md` Frontmatter | infrastruktur |
| Playwright + Chromium | SPA-Rendering, Screenshots, Accessibility-Tree | `scripts/render_page.py`, `capture_screenshot.py`, `analyze_visual.py`; Installation durch `runtime.py setup` nach `<data_dir>/ms-playwright` | infrastruktur |
| Python ≥ 3.10 + venv | Ausführung aller Skripte | `bin/claude-seo`, `scripts/runtime.py` | infrastruktur |
| Node.js ≥ 20 + npx | MCP-Server, Hook-Wrapper | `hooks/run-python-hook.js`, alle Extension-Installer | infrastruktur |
| WeasyPrint + matplotlib + numpy | PDF-/Chart-Erzeugung | `scripts/google_report.py` (2.707 Zeilen) | infrastruktur |
| openpyxl | Excel-Export | `requirements.txt` | infrastruktur |
| trafilatura, htmldate, courlan | Boilerplate-freie Textextraktion, Datumsermittlung | `requirements.txt`, genutzt in Content-Skripten | infrastruktur |

---

## 6. Ausdrücklich NICHT verwendete Dienste

Die Aufgabenstellung nennt mehrere Dienste. Für keinen davon existiert im
Repository ein Nachweis:

| Vermutet | Befund |
|---|---|
| OpenAI / ChatGPT-API | kein Code, kein Paket, keine Variable. ChatGPT kommt nur als *Analyseobjekt* in GEO-Skills vor. |
| Anthropic-API (direkt) | keine Anbindung. Claude ist die Laufzeitumgebung, nicht ein aufgerufener Dienst. |
| Apify | keinerlei Erwähnung |
| Proxy-Dienste (Rotating Proxies o. Ä.) | keinerlei Erwähnung |
| E-Mail-Dienste (SMTP, SendGrid, Mailgun …) | keinerlei Erwähnung |
| CRM (HubSpot, Pipedrive, Salesforce, Close …) | keinerlei Erwähnung |
| n8n / Make / Zapier | keinerlei Erwähnung |
| Datenbankserver (PostgreSQL, MySQL, Supabase) | keinerlei Erwähnung; einzige DB ist lokales SQLite |
| Vector-DB / Embeddings | keinerlei Erwähnung |
| Cloud Storage (S3, GCS, R2) | keinerlei Erwähnung |
| Hosting / PaaS / Container-Registry | kein Dockerfile, keine Deployment-Datei |

---

## 7. Umgebungsvariablen (nur Namen)

Vollständige Liste aller im Code gelesenen Variablen, ermittelt per
`os.environ` / `getenv`-Scan über `scripts/`, `extensions/`, `hooks/`:

**Zugangsdaten / Dienstbezug**
```
GOOGLE_API_KEY
GOOGLE_APPLICATION_CREDENTIALS
GOOGLE_AI_API_KEY
GA4_PROPERTY_ID
GSC_PROPERTY
MOZ_API_KEY
BING_WEBMASTER_API_KEY
INDEXNOW_KEY
INDEXNOW_KEY_LOCATION
DATAFORSEO_USERNAME
DATAFORSEO_PASSWORD
NANOBANANA_MODEL
```

**Laufzeit / Pfade (keine Secrets)**
```
CLAUDE_SEO_PYTHON       Pfad zum Python-Interpreter (Override)
CLAUDE_SEO_DATA_DIR     Override für das Runtime-Datenverzeichnis
CLAUDE_PLUGIN_DATA      von Claude Code gesetzt (Plugin-Modus)
CLAUDE_PLUGIN_ROOT      von Claude Code gesetzt
CLAUDE_CONFIG_DIR       von install.sh ausgewertet
XDG_DATA_HOME           Linux-Fallback
LOCALAPPDATA            Windows-Fallback
PLAYWRIGHT_BROWSERS_PATH  von runtime.py gesetzt
PYTHONUTF8 / PYTHONIOENCODING  von runtime.py gesetzt
```

---

## 8. Wo Zugangsdaten landen (Speicherorte, keine Werte)

| Ort | Rechte | Inhalt |
|---|---|---|
| `~/.config/claude-seo/google-api.json` | Standard | Pfad zum Service Account, ggf. API-Key |
| `~/.config/claude-seo/oauth-token.json` | **0600**, atomar geschrieben, Alt-Rechte werden repariert | OAuth-Access-/Refresh-Token |
| `~/.config/claude-seo/backlinks-api.json` | Standard | Moz-/Bing-Zugänge, Cache-Pfad |
| `~/.claude/settings.json` | 0600, atomar geschrieben | MCP-Server-Definitionen **inklusive Zugangsdaten im Klartext im `env`-Block** |
| Umgebungsvariablen | — | Fallback-Pfad für alle oben genannten Schlüssel |

**Bewertung:** Für einen Einzelplatz-Entwicklerrechner ist das vertretbar und
sauber umgesetzt (0600, atomare Writes, Redaction in Fehlermeldungen). Für
Serverbetrieb oder Mehrbenutzerbetrieb ist die Klartextablage in
`~/.claude/settings.json` nicht tragfähig — siehe `KNOWN_ISSUES.md`, Punkt H-1.
