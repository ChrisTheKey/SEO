#!/usr/bin/env bash
set -euo pipefail

# Claude SEO — local uninstaller (macOS / Linux).
# Removes the skills and agents that install.sh copied into ~/.claude.
# Does not touch anything in this repository.

main() {
    REPO_DIR="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
    CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-${HOME}/.claude}"
    SKILL_ROOT="${CLAUDE_DIR}/skills"
    AGENT_DIR="${CLAUDE_DIR}/agents"

    echo "Removing Claude SEO from ${CLAUDE_DIR}..."

    for skill_dir in "${REPO_DIR}/skills"/*/ "${REPO_DIR}/extensions"/*/skills/*/; do
        [ -d "${skill_dir}" ] || continue
        skill_name="$(basename "${skill_dir}")"
        target="${SKILL_ROOT}/${skill_name}"
        if [ -d "${target}" ]; then
            rm -rf -- "${target}"
            echo "  removed skill ${skill_name}"
        fi
    done

    for agent in "${REPO_DIR}/agents"/*.md "${REPO_DIR}/extensions"/*/agents/*.md; do
        [ -f "${agent}" ] || continue
        target="${AGENT_DIR}/$(basename "${agent}")"
        if [ -f "${target}" ]; then
            rm -f -- "${target}"
            echo "  removed agent $(basename "${agent}")"
        fi
    done

    echo ""
    echo "✓ Uninstalled. The managed Python environment under Claude's plugin data"
    echo "  directory (if /seo setup created one) can be removed separately."
}

main "$@"
