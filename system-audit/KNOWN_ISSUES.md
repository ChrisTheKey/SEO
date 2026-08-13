# KNOWN ISSUES — Baustellen, technische Schulden und Risiken

**Repository:** `ChrisTheKey/SEO` · **Stand:** 2026-08-13

Priorisierung: **KRITISCH** (blockiert eine Infrastrukturentscheidung) ·
**HOCH** (vor Serverbetrieb zu lösen) · **MITTEL** (mittelfristig) ·
**NIEDRIG** (Kosmetik/Hygiene).

Jeder Punkt ist an einer Datei belegt. Punkte ohne Beleg sind nicht aufgeführt.

---

## KRITISCH

### K-1 — Das System passt nicht zum offenbar verfolgten Ziel

**Befund:** Die Aufgabenstellung fragt nach Lead-Durchlauf, CRM, Suchradius,
Ergebnisanzahl und Datenbankservern. Nichts davon existiert. Dieses Repository
ist ein Claude-Code-Plugin für interaktive SEO-Analyse: 25 Skills, 18 Agents,
53 Python-CLI-Tools. Es gibt keinen Dienst, keinen Prozess, keine Pipeline und
keinen Lead-Begriff im gesamten Code.

**Beleg:** vollständige Dateiliste (316 Dateien); Suche nach Lead-/CRM-Begriffen
ohne Treffer; `README.md`, `NOTICE`, `docs/ARCHITECTURE.md`.

**Konsequenz:** Ein Server, eine Datenbank oder ein CRM würden hier nichts
betreiben. Bevor Infrastruktur bestellt wird, muss geklärt werden, ob das
Zielsystem überhaupt dieses Projekt ist.

---

### K-2 — Kein einziger Test, keine CI

**Befund:** ~20.900 Zeilen Python ohne Test-Suite. Kein `tests/`-Verzeichnis,
kein pytest-Setup, keine GitHub-Actions-Workflows, keine Linter-Pipeline
(`pyproject.toml` konfiguriert nur `ruff`, ohne dass es jemand ausführt).

**Beleg:** `find` über das Repo; `NOTICE` bestätigt, dass Upstream-CI und Tests
bewusst nicht mitvendored wurden.

**Konsequenz:** Jede Änderung — auch ein Upstream-Update — ist unverifizierbar.
Regressionen fallen erst beim Kunden auf. Für ein System, dessen Ausgabe
Beratungsgrundlage ist, ist das der schwerwiegendste Mangel.

---

### K-3 — Kernlogik existiert nur als Prosa

**Befund:** Crawl-Parameter (500 Seiten, 5 parallel, 1 s Delay, robots.txt),
Scoring-Gewichte (Technical 22 %, Content 23 %, On-Page 20 %, Schema 10 %,
Performance 10 %, AI Search 10 %, Images 5 %), Delegationsregeln und
Schwellwerte stehen ausschließlich in Markdown und werden vom Modell
interpretiert. Es gibt keine Crawler-Implementierung und keine Scoring-Funktion.

**Beleg:** `skills/seo-audit/SKILL.md` Z. 13–55 und „Scoring Weights";
kein entsprechender Code in `scripts/`.

**Konsequenz:** Ergebnisse sind nicht deterministisch, nicht reproduzierbar,
nicht testbar. Zwei Läufe auf derselben Domain können abweichende Health Scores
liefern, ohne dass das auffällt. Rate-Limits und robots.txt werden nicht
programmatisch durchgesetzt — ein rechtliches Risiko beim Crawlen fremder Seiten.

---

### K-4 — System in dieser Umgebung nicht lauffähig

**Befund:** `./bin/claude-seo doctor --json` meldet
`ready: false`, `browser_ready: false`, Gründe: `managed environment is missing`,
`runtime_schema changed`, `requirements_sha256 changed`, `python changed`
(Exit-Code 3). Von den Kern-Abhängigkeiten ist im System-Python nur `requests`
installiert; `bs4`, `lxml`, `playwright`, `trafilatura`, `matplotlib`, `numpy`,
`googleapiclient`, `weasyprint`, `openpyxl` fehlen.

**Beleg:** ausgeführter `doctor`-Lauf und Import-Prüfung.

**Konsequenz:** **Es liegt kein Nachweis vor, dass irgendein Analyse-Skript
tatsächlich funktioniert.** Alle Aussagen zur Funktionsfähigkeit in diesem Audit
sind Code-Lesung, keine Laufzeitverifikation. Ein `/seo setup` plus ein echter
Audit-Lauf ist Voraussetzung für jede belastbare Aussage.

---

## HOCH

### H-1 — Zugangsdaten im Klartext in `~/.claude/settings.json`

**Befund:** Die Extension-Installer schreiben Zugangsdaten als
`env`-Werte in die MCP-Server-Definition. Betroffen: DataForSEO
(`DATAFORSEO_USERNAME`, `DATAFORSEO_PASSWORD`), analog Firecrawl, Ahrefs,
SE Ranking, Profound, Bing.

**Beleg:** `extensions/dataforseo/install.sh` Z. 108–151.

**Mildernd:** Datei wird atomar mit `0600` geschrieben; Credentials werden als
`argv` übergeben, nie in Quelltext interpoliert.

**Konsequenz:** Auf einem Einzelplatz vertretbar. Bei Serverbetrieb,
geteilten Maschinen, Backups oder Container-Images ist das ein direktes
Sicherheitsproblem. Vor jedem Umzug ist ein Secret-Manager erforderlich.

---

### H-2 — Vollständige Abhängigkeit von einem fremden Upstream ohne Update-Pfad

**Befund:** Der gesamte funktionale Inhalt ist eine Kopie von
`AgriciDaniel/claude-seo` v2.2.4, Commit `09d37c7b…`. Aktualisierung erfolgt
laut `README.md` durch manuelles Neukopieren von zehn Verzeichnissen unter
Beibehaltung der lokalen Änderungen. Es gibt keine Automatik, keinen Diff-Schutz,
kein Subtree/Submodule und keine Signaturprüfung.

**Beleg:** `NOTICE`, `README.md` Abschnitt „Keeping up to date".

**Konsequenz:** Sicherheitsupdates des Upstreams kommen nicht automatisch an.
Bei einem manuellen Re-Sync gehen die fünf lokalen Änderungen leicht verloren
(insbesondere `.claude-plugin/marketplace.json`, das auf dieses Repo zeigt).
Zusammen mit K-2 (keine Tests) ist ein Update ein Blindflug.

---

### H-3 — Nur ein einziger Commit in der Historie

**Befund:** `git log` zeigt exakt einen Commit
(`95b73b8 Add Claude SEO skills, agents and plugin manifests`).

**Konsequenz:** Kein Vergleichspunkt, keine Nachvollziehbarkeit, kein
Blame-Kontext. Bei einem Upstream-Update lässt sich nicht feststellen, was
lokal geändert wurde — außer über die Prosa-Liste in `NOTICE`.

---

### H-4 — Kein Logging, keine Run-IDs, keine Beobachtbarkeit

**Befund:** Skripte geben JSON auf stdout und Fehler auf stderr aus. Es gibt
kein strukturiertes Logging, keine Log-Datei, keine Korrelations-ID über einen
Audit hinweg, keine Metriken, keine Laufzeitmessung.

**Mildernd:** `runtime.py` redigiert Secrets in Fehlermeldungen
(URLs mit Credentials, Query-Strings, E-Mails, `token|password|secret|api_key`).

**Konsequenz:** Bei einem fehlgeschlagenen Audit ist nachträglich nicht
rekonstruierbar, welcher Schritt gescheitert ist. Für Serverbetrieb disqualifizierend.

---

### H-5 — Keine Idempotenz, kein Resume, kein Job-Modell

**Befund:** Ein abgebrochener Audit hinterlässt einen halben Ordner. Es gibt
keine Run-Zustandsdatei, keinen Fortschritt, keinen Wiederaufsetzpunkt. Die
einzige Nebenläufigkeitskontrolle im gesamten System ist der `.setup.lock`
für `runtime.py setup` (30-Minuten-Stale-Regel).

**Konsequenz:** Lange Audits sind fragil. Ein Kontext- oder Netzwerkabbruch
bedeutet Neustart von vorn, inklusive erneutem API-Verbrauch.

---

### H-6 — Kein `CLAUDE.md`, keine projektweiten Konventionen

**Befund:** `find . -iname "CLAUDE.md"` → leer. Kein `.claude/`-Verzeichnis,
keine `settings.json` im Repo, keine `.mcp.json`.

**Konsequenz:** Jede Claude-Session, die an diesem Repo arbeitet, startet ohne
Projektkontext: keine Konventionen zum Vendoring, kein Hinweis darauf, dass
`skills/`, `agents/`, `scripts/` fremder Code sind und nicht ohne Weiteres
editiert werden sollten. Das ist die wahrscheinlichste Ursache künftiger
versehentlicher Divergenz vom Upstream.

---

## MITTEL

### M-1 — Zwei tote Skripte

`scripts/release_sign.py` und `scripts/verify_release.py` liegen auf der Platte,
stehen aber nicht in `ALLOWED_CORE_SCRIPTS` (`scripts/runtime.py`). Über
`claude-seo run` nicht aufrufbar. Verifiziert per Mengenvergleich:
53 Skripte auf der Platte, 50 in der Allowlist, `runtime.py` selbst ausgenommen.
→ Entweder in die Allowlist aufnehmen oder entfernen.

### M-2 — Maps-Tier 0 ist Dokumentation ohne Code

`skills/seo/references/maps-free-apis.md` beschreibt Overpass API, Nominatim
und Geoapify als kostenlose Basisstufe. Es existiert **kein** Skript dafür.
Ohne DataForSEO liefert `/seo maps` faktisch nur Checklisten. Die Skill-
Beschreibung suggeriert mehr Funktionsumfang, als vorhanden ist.

### M-3 — Laufzeit-Nachladen fremder Prompts

`scripts/sync_flow.py` lädt die 36 FLOW-Prompts live von
`api.github.com/repos/AgriciDaniel/flow`. **Mildernd:** eigene Host-Allowlist,
HTTPS-Zwang, 5-MB-Größenlimit, SHA-256-Baseline in `flow-prompts.lock`.
**Trotzdem:** Laufzeitabhängigkeit von einem fremden, nicht kontrollierten
Repository, dessen Inhalt direkt in Modell-Prompts fließt.

### M-4 — `dataforseo_merchant.py` ohne URL-Validierung

Alle anderen Vendor-API-Skripte rufen `validate_url` auf (`pagespeed_check` 4×,
`crux_history` 3×, `moz_api` 2×, `bing_webmaster` 3×, `commoncrawl_graph` 2×,
`indexing_notify` 4×). `dataforseo_merchant.py`: **0 Aufrufe**. Die Auswirkung
ist begrenzt (fester Vendor-Endpunkt), die Inkonsistenz sollte trotzdem
geschlossen werden.

### M-5 — Monolith `google_report.py`

2.707 Zeilen in einer Datei — mehr als 13 % des gesamten Python-Codes.
Abhängig von WeasyPrint, matplotlib und numpy, also von Systembibliotheken
(Cairo, Pango, GObject), die auf Servern und in Containern regelmäßig fehlen.
Ohne Test die risikoreichste einzelne Datei im Projekt.

### M-6 — Audit erzeugt keine Drift-Baseline

Der Voll-Audit legt keinen Vergleichsstand an. Drift-Monitoring funktioniert nur,
wenn `/seo drift baseline <url>` vorher manuell lief. Zwei sinnvoll
zusammengehörige Funktionen sind nicht verbunden.

### M-7 — Schema-Validierungs-Hook nur im Plugin-Modus

`hooks/hooks.json` greift nur bei Plugin-Installation. Bei Installation über
`install.sh` entfällt die Validierung — `install.sh` sagt das am Ende selbst
(„best-effort"). Zwei Installationswege mit unterschiedlichem Sicherheitsniveau.

### M-8 — Common-Crawl-Cache ohne Invalidierung

`scripts/commoncrawl_graph.py` schreibt pro Domain und Release eine JSON-Datei
nach `~/.cache/claude-seo/commoncrawl/`. Kein TTL, kein Aufräumen, keine
Größenbegrenzung. Veraltete Daten werden unbemerkt weiterverwendet.

### M-9 — SQLite ohne Migrationen und ohne Backup

`CREATE TABLE IF NOT EXISTS` ist der komplette Schema-Mechanismus. Kein
`schema_version`, keine Migrationen, kein `VACUUM`, keine Aufbewahrungsregel,
kein Backup (`*.db` ist gitignored). Ein Feldwechsel bricht bestehende
Baselines still.

### M-10 — Stichtagsgebundene Referenzdaten

`data/google-updates.json` trägt `last_verified: 2026-07-02`. Ohne manuelle
Pflege veraltet der Datenbestand, während das System weiterhin so tut, als sei
er aktuell. Gleiches gilt für
`skills/seo-schema/references/deprecated-types-2024-2026.md`.

### M-11 — Pfadauflösung außerhalb des Plugin-Roots

`MANUAL_EXTENSION_SKILLS` in `runtime.py` lässt Banana-Skripte unter
`root.parent/seo-image-gen/scripts` suchen — also **oberhalb** des
Plugin-Verzeichnisses. Funktioniert nur im Kopier-Installationslayout und
untergräbt die sonst strikte Eingrenzung der Skriptauflösung.

### M-12 — Extension-Installer manipulieren globale Nutzerkonfiguration

Jeder Extension-Installer schreibt in `~/.claude/settings.json` — also in die
Konfiguration **aller** Claude-Projekte des Nutzers, nicht nur dieses. Der Merge
ist non-destruktiv umgesetzt, die Reichweite bleibt trotzdem global.

---

## NIEDRIG

### N-1 — Hardcodierte Werte

* User-Agent-String mit fixer Chrome-Version
  (`Chrome/150.0.7871.114 … ClaudeSEO/2.0`) in `scripts/fetch_page.py`
* Timeouts (30 s), Redirect-Grenzen (3), Crawl-Grenzen (500) über Skills und
  Skripte verstreut, nicht zentral konfigurierbar
* Feste Pfade `~/.config/claude-seo`, `~/.cache/claude-seo` ohne Override
  (im Gegensatz zum Runtime-Datenverzeichnis, das `CLAUDE_SEO_DATA_DIR` kennt)
* Lock-Stale-Zeit 30 Minuten fest im Code

### N-2 — Doppelte Komponenten

* Zwei Installationswege (Plugin-Marketplace vs. `install.sh`) mit
  unterschiedlichem Funktionsumfang
* Skills existieren doppelt: `skills/seo-dataforseo/` und
  `extensions/dataforseo/skills/seo-dataforseo/`; ebenso `seo-image-gen`
  (Kern + `extensions/banana/`). In `agents/` liegt `seo-image-gen.md`
  zusätzlich zu `extensions/banana/agents/seo-image-gen.md`.
  → Divergenzgefahr bei Updates.
* `install.sh` und `install.ps1` pflegen dieselbe Logik in zwei Sprachen;
  nicht alle Extensions haben beide (`banana`, `profound`, `seranking`,
  `ahrefs`, `bing-webmaster`, `unlighthouse` teilweise nur `.sh`)

### N-3 — Dokumentation beschreibt fremde Realität

`docs/WORKFLOW-public-private.md` beschreibt einen Zwei-Remote-Workflow
(`origin` = `AgriciDaniel/claude-seo`, `aimh` = `AI-Marketing-Hub/claude-seo`),
der für dieses Repository nicht gilt. `docs/MIGRATION-v1-to-v2.md` richtet sich
an Bestandsnutzer des Upstreams. Beides ist in diesem Kontext irreführend.

### N-4 — `pyproject.toml` ohne Build-Ziel

Enthält Projektmetadaten (Autor „Daniel Agrici", Upstream-URLs) und
ruff-Konfiguration, aber kein Build-Backend und keine Paketdefinition.
Das Paket ist nicht installierbar; die Datei dient faktisch nur als
Versionsträger für `runtime.py::_plugin_version()`.

### N-5 — Ungepinnte Abhängigkeiten

`requirements.txt` nutzt Bereiche (`>=x,<y`) mit sorgfältigen CVE-Kommentaren,
aber es gibt kein Lockfile. Zwei `/seo setup`-Läufe zu unterschiedlichen
Zeitpunkten erzeugen potenziell unterschiedliche Umgebungen. Immerhin erkennt
`runtime.py` Änderungen an `requirements.txt` über den SHA-256.

---

## Was ausdrücklich gut gelöst ist

Damit die Bewertung fair bleibt — diese Punkte sind überdurchschnittlich:

* **Runtime-Härtung:** Skript-Allowlist, kein Shell-Aufruf, Argument-Weitergabe
  ohne Interpolation, Pfad-Traversal-Schutz per `resolve()`-Elternvergleich,
  Schutz gegen `$HOME`/Root als Datenverzeichnis.
* **Atomarer venv-Austausch** mit Staging, Backup und vollständigem Rollback
  bei Fehlschlag der Validierung oder der Marker-Veröffentlichung.
* **SSRF-/DNS-Rebinding-Schutz** auf einem Niveau, das man selten sieht:
  Auflösung, Prüfung jeder A-Record-Adresse, IP-Pinning für die Dauer des
  Requests, Host-Header und SNI bleiben korrekt, Authority-Confusion-Abwehr.
* **Secret-Redaction** in allen Runtime-Fehlermeldungen inklusive `$HOME`-Maskierung.
* **OAuth-Token-Hygiene:** `0600`, atomar via `os.open`, aktive Reparatur
  von Alt-Rechten aus früheren Versionen.
* **Parametrisierte SQL-Zugriffe** durchgängig im Drift-Modul.
* **MCP-Versions-Pinning** aller acht Extensions gegen Supply-Chain-Drift.
* **CVE-kommentierte Abhängigkeiten** in `requirements.txt`.
* **Saubere Attribution:** `NOTICE` benennt Upstream, Version, Commit und
  jede lokale Änderung einzeln.

---

## Empfohlene Reihenfolge

| Reihenfolge | Punkt | Aufwand |
|---|---|---|
| 1 | **K-1** klären: Ist dieses Repo überhaupt das Zielsystem? | Gespräch, 0 Code |
| 2 | **K-4** beheben: `/seo setup` + ein echter Audit-Lauf gegen eine reale Domain | ½ Tag |
| 3 | **H-6** + **H-3**: `CLAUDE.md` schreiben, Vendoring-Regeln festhalten | ½ Tag |
| 4 | **K-2** angehen: Smoke-Tests für `runtime.py`, `url_safety.py`, Drift-Modul | 2–3 Tage |
| 5 | **H-1** lösen, falls Serverbetrieb geplant: Secret-Handling ersetzen | 1–2 Tage |
| 6 | **M-1**, **M-4**, **M-6** aufräumen | 1 Tag |
| 7 | **H-2**: Update-Pfad zum Upstream definieren (Subtree oder dokumentierter Re-Sync mit Diff-Prüfung) | 1 Tag |

**Erst danach** ist eine Aussage über Server-, Datenbank- oder CRM-Bedarf
überhaupt möglich — heute gibt es dafür keine Faktenbasis.
