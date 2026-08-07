#!/usr/bin/env bash
set -euo pipefail

# Claude SEO — local installer (macOS / Linux)
#
# Copies the skills, agents, scripts and extensions vendored in THIS repository
# into ~/.claude so they are available in every Claude Code session.
#
# Nothing is downloaded: the files installed are the files you can read in this
# checkout. Prefer the plugin install (see README.md) if you want hook
# enforcement and automatic /seo command registration.

main() {
    REPO_DIR="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
    CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-${HOME}/.claude}"
    SKILL_ROOT="${CLAUDE_DIR}/skills"
    SKILL_DIR="${SKILL_ROOT}/seo"
    AGENT_DIR="${CLAUDE_DIR}/agents"

    echo "════════════════════════════════════════"
    echo "  Claude SEO — local install"
    echo "  source: ${REPO_DIR}"
    echo "  target: ${CLAUDE_DIR}"
    echo "════════════════════════════════════════"
    echo ""

    [ -d "${REPO_DIR}/skills" ] || { echo "✗ ${REPO_DIR}/skills is missing — run this script from inside the repository."; exit 1; }

    mkdir -p "${SKILL_ROOT}" "${AGENT_DIR}"

    echo "→ Installing skills..."
    for skill_dir in "${REPO_DIR}/skills"/*/; do
        skill_name="$(basename "${skill_dir}")"
        mkdir -p "${SKILL_ROOT}/${skill_name}"
        cp -R "${skill_dir}." "${SKILL_ROOT}/${skill_name}/"
        echo "    ${skill_name}"
    done

    echo "→ Installing subagents..."
    cp -R "${REPO_DIR}/agents/"*.md "${AGENT_DIR}/"

    echo "→ Installing bundled tooling..."
    for asset in scripts schema data pdf hooks bin; do
        [ -d "${REPO_DIR}/${asset}" ] || continue
        mkdir -p "${SKILL_DIR}/${asset}"
        cp -R "${REPO_DIR}/${asset}/." "${SKILL_DIR}/${asset}/"
    done
    [ -f "${SKILL_DIR}/bin/claude-seo" ] && chmod +x "${SKILL_DIR}/bin/claude-seo"
    for req in requirements.txt pyproject.toml; do
        [ -f "${REPO_DIR}/${req}" ] && cp "${REPO_DIR}/${req}" "${SKILL_DIR}/${req}"
    done
    # The plugin manifest carries the version the runtime reports.
    mkdir -p "${SKILL_DIR}/.claude-plugin"
    cp "${REPO_DIR}/.claude-plugin/plugin.json" "${SKILL_DIR}/.claude-plugin/plugin.json"

    echo "→ Installing optional MCP extensions..."
    for ext_dir in "${REPO_DIR}/extensions"/*/; do
        [ -d "${ext_dir}" ] || continue
        ext_name="$(basename "${ext_dir}")"
        if [ -d "${ext_dir}skills" ]; then
            for ext_skill in "${ext_dir}skills"/*/; do
                [ -d "${ext_skill}" ] || continue
                ext_skill_name="$(basename "${ext_skill}")"
                mkdir -p "${SKILL_ROOT}/${ext_skill_name}"
                cp -R "${ext_skill}." "${SKILL_ROOT}/${ext_skill_name}/"
            done
        fi
        [ -d "${ext_dir}agents" ] && cp -R "${ext_dir}agents/"*.md "${AGENT_DIR}/" 2>/dev/null || true
        for sub in references scripts docs; do
            [ -d "${ext_dir}${sub}" ] || continue
            mkdir -p "${SKILL_DIR}/extensions/${ext_name}/${sub}"
            cp -R "${ext_dir}${sub}/." "${SKILL_DIR}/extensions/${ext_name}/${sub}/"
        done
        echo "    ${ext_name}"
    done

    echo ""
    echo "✓ Installed."
    echo ""
    echo "Next steps:"
    echo "  1. Restart Claude Code."
    echo "  2. Run: /seo setup      (creates the isolated Python env + Playwright Chromium)"
    echo "  3. Run: /seo doctor     (verifies the runtime)"
    echo "  4. Run: /seo audit https://example.com"
    echo ""
    echo "Note: PostToolUse hook enforcement only loads through a plugin install;"
    echo "      the hook files are copied here on a best-effort basis."
}

main "$@"
