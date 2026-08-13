# DATA STORAGE — Datenspeicherung und Datenmodelle

**Repository:** `ChrisTheKey/SEO` · **Stand:** 2026-08-13

Keine Zugangsdaten in diesem Dokument — nur Speicherorte, Strukturen und Zwecke.

---

## 1. Gesamtbild

**Es gibt keinen Datenbankserver.** Alle Daten liegen als Dateien im
Home-Verzeichnis desjenigen Benutzers, der Claude Code ausführt, plus
Ergebnisdateien im jeweiligen Arbeitsverzeichnis.

```
~/
├── .config/claude-seo/                 Konfiguration + Zugangsdaten
│   ├── google-api.json                 Google-Konfiguration
│   ├── oauth-token.json                OAuth-Token (0600)
│   └── backlinks-api.json              Moz/Bing-Konfiguration
│
├── .cache/claude-seo/                  Zustand + Zwischenspeicher
│   ├── drift/baselines.db              SQLite — EINZIGE echte Datenbank
│   └── commoncrawl/*.json              Common-Crawl-Cache pro Domain
│
├── .claude/settings.json               MCP-Server + Zugangsdaten (0600)
│
├── <data_dir>/                         Runtime (Ort je nach Installationsmodus)
│   ├── .venv/                          isolierte Python-Umgebung
│   ├── ms-playwright/                  Chromium
│   ├── runtime-state.json              Zustandsmarker
│   └── .setup.lock                     Lock während des Setups
│
└── <arbeitsverzeichnis>/
    └── {domain}-audit/                 Ergebnisse eines Audits (gitignored)
```

`<data_dir>` wird von `scripts/runtime.py::_data_dir()` bestimmt:
`CLAUDE_SEO_DATA_DIR` → `CLAUDE_PLUGIN_DATA` → Plattform-Standard
(`%LOCALAPPDATA%\claude-seo`, `~/Library/Application Support/claude-seo`,
`$XDG_DATA_HOME/claude-seo` bzw. `~/.local/share/claude-seo`) → Repo-Root.

---

## 2. Die einzige Datenbank: `baselines.db` (SQLite)

**Ort:** `~/.cache/claude-seo/drift/baselines.db`
**Erzeugt/verwaltet von:** `scripts/drift_baseline.py`, `drift_compare.py`,
`drift_history.py`
**Zweck:** SEO-Veränderungen einer URL über die Zeit erkennen (Drift-Monitoring).

### Tabelle `baselines`

Ein Snapshot der SEO-relevanten Elemente einer URL zu einem Zeitpunkt.

| Feld | Typ | Bedeutung |
|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | Baseline-ID, wird im Output zurückgegeben |
| `url` | TEXT NOT NULL | normalisierte URL |
| `url_hash` | TEXT NOT NULL | Hash der normalisierten URL, **indiziert** (`idx_url_hash`) |
| `timestamp` | TEXT NOT NULL | ISO-8601, UTC |
| `title` | TEXT | `<title>` |
| `meta_description` | TEXT | Meta-Description |
| `canonical` | TEXT | Canonical-URL |
| `robots` | TEXT | Meta-Robots |
| `h1` | TEXT | H1-Text |
| `h2_json` | TEXT | JSON-Array aller H2 |
| `h3_json` | TEXT | JSON-Array aller H3 |
| `schema_json` | TEXT | JSON-Array aller JSON-LD-Blöcke |
| `og_json` | TEXT | JSON-Objekt der Open-Graph-Tags |
| `cwv_json` | TEXT | Core Web Vitals (leer bei `--skip-cwv`) |
| `html_hash` | TEXT | SHA-256 über den HTML-Body |
| `schema_hash` | TEXT | SHA-256 über den Schema-Inhalt |
| `status_code` | INTEGER | HTTP-Statuscode beim Abruf |

### Tabelle `comparisons`

Ergebnis eines Vergleichs gegen eine Baseline.

| Feld | Typ | Bedeutung |
|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | Vergleichs-ID |
| `url` | TEXT NOT NULL | normalisierte URL |
| `url_hash` | TEXT NOT NULL | **indiziert** (`idx_comp_url_hash`) |
| `baseline_id` | INTEGER NOT NULL | **FK → `baselines(id)`** |
| `timestamp` | TEXT NOT NULL | Zeitpunkt des Vergleichs |
| `results_json` | TEXT NOT NULL | vollständiges Diff-Ergebnis mit ausgelösten Regeln |
| `critical_count` | INTEGER DEFAULT 0 | Anzahl CRITICAL-Befunde |
| `warning_count` | INTEGER DEFAULT 0 | Anzahl WARNING-Befunde |
| `info_count` | INTEGER DEFAULT 0 | Anzahl INFO-Befunde |

### Beziehung

```
baselines (1) ──< comparisons (n)
     via comparisons.baseline_id → baselines.id
     beide über url_hash gruppierbar (je ein Index)
```

### URL-Normalisierung (`normalize_url()` in `drift_baseline.py`)

Damit derselbe Seitenaufruf immer denselben `url_hash` erzeugt:
Schema und Host kleingeschrieben · Standardports (80/443) entfernt ·
Query-Parameter sortiert · UTM-Parameter entfernt (`utm_source`, `utm_medium`,
`utm_campaign`, `utm_term`, `utm_content`) · Trailing Slash entfernt
(außer bei der nackten Domain).

### Sicherheit

Alle SQL-Zugriffe sind parametrisiert (`?`), keine String-Interpolation —
dokumentiert in `skills/seo-drift/SKILL.md` und im Docstring von
`drift_compare.py`.

### Grenzen

* Keine Migrationen, keine Schemaversionierung — `CREATE TABLE IF NOT EXISTS`
  ist der gesamte Mechanismus. Ein Feldwechsel bricht bestehende DBs still.
* Keine Aufbewahrungsregel, kein Aufräumen, kein `VACUUM`.
* Kein Backup. `.gitignore` enthält `*.db` — die Datei existiert nur lokal.
* Single-Writer: SQLite ohne WAL-Konfiguration, kein Nebenläufigkeitskonzept.

---

## 3. Dateibasierte Speicherorte

### 3.1 Konfiguration (`~/.config/claude-seo/`)

| Datei | Erzeuger | Inhalt | Sensibel |
|---|---|---|---|
| `google-api.json` | `scripts/google_auth.py` | Pfad zum Service-Account-JSON, ggf. API-Key, Pfad zur OAuth-Client-Datei | **ja** |
| `oauth-token.json` | `scripts/google_auth.py` | Access-/Refresh-Token. Wird atomar über `os.open(..., 0o600)` geschrieben; Alt-Rechte `0644` werden beim Laden korrigiert | **ja** |
| `backlinks-api.json` | `scripts/backlinks_auth.py` | Moz-/Bing-Zugänge, verifizierte Bing-Sites, Cache-Verzeichnis | **ja** |

`google_auth.py` speichert ausdrücklich **nur den Pfad** zur
`client_secret*.json`, nie deren Inhalt (Kommentar Z. 252–254).

### 3.2 Zwischenspeicher (`~/.cache/claude-seo/`)

| Pfad | Erzeuger | Inhalt | Invalidierung |
|---|---|---|---|
| `commoncrawl/<domain>-<release>-combined.json` | `scripts/commoncrawl_graph.py` | Web-Graph-Daten pro Domain und Crawl-Release | **keine** — Cache läuft nie ab, wird nie aufgeräumt |
| `drift/baselines.db` | Drift-Skripte | siehe Abschnitt 2 | — |

### 3.3 Kosten-Ledger (DataForSEO)

`scripts/dataforseo_costs.py` führt eine JSON-Konfiguration und ein
JSON-Ledger mit Datei-Lock (`open(lock_path, "w")`), um API-Kosten pro Endpunkt
zu erfassen, Schwellwerte zu prüfen (`always` / `threshold` / `none`) und
Ausgaben zu protokollieren. **Das ist die einzige Kostenerfassung im gesamten
System** — Google-, Moz- und Bing-Quotas werden nicht getrackt.

### 3.4 Runtime-Zustand (`<data_dir>/`)

| Datei/Ordner | Inhalt |
|---|---|
| `.venv/` | isolierte Python-Umgebung mit allen `requirements.txt`-Paketen |
| `ms-playwright/` | Chromium-Binaries (`chromium-*`, `chromium_headless_shell-*`) |
| `runtime-state.json` | `runtime_schema`, `plugin_version`, `requirements_sha256`, `python`, `browser_ready` |
| `.setup.lock` | PID + Zeitstempel; gilt nach 30 Minuten als abgestanden und wird übernommen |
| `.venv.previous` | Rückfallkopie während des atomaren Austauschs |

### 3.5 MCP-Konfiguration (`~/.claude/settings.json`)

Von den Extension-Installern gepflegt. Struktur (Beispiel DataForSEO, Werte
durch Platzhalter ersetzt):

```json
{
  "mcpServers": {
    "dataforseo": {
      "command": "npx",
      "args": ["-y", "dataforseo-mcp-server@2.8.10"],
      "env": {
        "DATAFORSEO_USERNAME": "<WERT>",
        "DATAFORSEO_PASSWORD": "<WERT>",
        "ENABLED_MODULES": "SERP,KEYWORDS_DATA,ONPAGE,DATAFORSEO_LABS,BACKLINKS,DOMAIN_ANALYTICS,BUSINESS_DATA,CONTENT_ANALYSIS,AI_OPTIMIZATION",
        "FIELD_CONFIG_PATH": "<Pfad zu dataforseo-field-config.json>"
      }
    }
  }
}
```

Die Datei wird atomar via `tempfile.mkstemp` + `os.chmod(0o600)` + `os.replace`
geschrieben, Zugangsdaten werden als `argv` übergeben und nie in den Quelltext
interpoliert. **Trotzdem stehen die Werte danach im Klartext in der Datei.**

---

## 4. Ergebnisdaten eines Laufs

Alles im **aktuellen Arbeitsverzeichnis** der Claude-Session, nicht in einer
Datenbank:

```
{domain}-audit/
├── FULL-AUDIT-REPORT.md      Gesamtbefund
├── ACTION-PLAN.md            Critical > High > Medium > Low
├── audit-data.json           strukturierter Envelope (Schema unten)
├── findings/
│   ├── technical.md  content.md  schema.md  performance.md  visual.md  …
├── screenshots/              Desktop + Mobile (nur mit Playwright)
└── <domain>-report.pdf       optional, via google_report.py
```

### Schema `audit-data.json` (wörtlich aus `skills/seo-audit/SKILL.md`)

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

**Alle diese Pfade sind in `.gitignore` ausgeschlossen** (`output/`, `charts/`,
`report.html`, `*-AUDIT-REPORT.md`, `ACTION-PLAN.md`, `*.db`, diverse
Report-Muster). Im Repository liegt deshalb kein einziges reales Ergebnis.

---

## 5. Mitgelieferte statische Daten (im Repo)

| Datei | Größe | Inhalt |
|---|---|---|
| `data/google-updates.json` | 12,8 KB | Historie von Google-Core-/Spam-Updates. Enthält `source_of_truth`, `secondary_sources`, `last_verified: 2026-07-02` und eine Policy: jeder Eintrag muss belegt sein. Gelesen von `scripts/seo_updates.py`. |
| `schema/templates.json` | 9,6 KB | JSON-LD-Vorlagen für Schema.org-Typen |
| `pdf/google-seo-reference.md` | 8,2 KB | Referenztext Google-SEO-Grundlagen |
| `extensions/dataforseo/field-config.json` | — | Feldauswahl für den DataForSEO-MCP-Server (Antwortgröße begrenzen) |
| `skills/seo-flow/references/flow-prompts.lock` | — | SHA-256-Baseline der von `sync_flow.py` synchronisierten Prompts |
| `skills/*/references/*.md` (~60 Dateien) | — | Fachliches Referenzwissen, on-demand geladen |

**`data/google-updates.json` ist stichtagsgebunden** (`last_verified: 2026-07-02`)
und veraltet ohne manuelle Pflege.

---

## 6. Was es NICHT gibt

| Erwartet | Befund |
|---|---|
| PostgreSQL / MySQL / MSSQL | nicht vorhanden |
| Supabase | nicht vorhanden |
| Google Sheets | nicht vorhanden |
| CRM-Anbindung jeder Art | nicht vorhanden |
| Vector-DB / Embeddings-Store | nicht vorhanden |
| Cloud Storage (S3, GCS, R2) | nicht vorhanden |
| ORM / Migrationsframework | nicht vorhanden |
| Backup- oder Retention-Konzept | nicht vorhanden |
| Verschlüsselung ruhender Daten | nicht vorhanden (nur Dateirechte 0600) |
| Personenbezogene Daten im Repo | keine gefunden |

---

## 7. Datenschutz- und DSGVO-relevante Beobachtungen

1. **Scraping-Daten** landen unstrukturiert als Markdown/JSON im
   Arbeitsverzeichnis. Kein Löschkonzept, keine Aufbewahrungsfrist.
2. **Local-SEO- und Maps-Skills** können Geschäftsdaten Dritter erfassen
   (Bewertungen, NAP-Daten, Wettbewerber). Bei Personenbezug (z. B. Rezensenten-
   namen) fehlt jede Verarbeitungsgrundlage im Projekt.
3. **`runtime.py` redigiert** E-Mail-Adressen, Tokens, Passwörter, Secrets und
   Query-Strings in Fehlermeldungen — gute Grundlage, greift aber nur für
   Runtime-Fehler, nicht für Skript-Output.
4. **Common-Crawl-Cache** wächst unbegrenzt und wird nie invalidiert.
5. **OAuth-Token mit Refresh-Token** liegen unverschlüsselt (wenn auch `0600`)
   im Home-Verzeichnis. Bei einem Serverumzug muss das durch einen
   Secret-Manager ersetzt werden.
