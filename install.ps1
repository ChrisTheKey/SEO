# Claude SEO - local installer (Windows / PowerShell)
#
# Copies the skills, agents, scripts and extensions vendored in THIS repository
# into %USERPROFILE%\.claude so they are available in every Claude Code session.
# Nothing is downloaded.
#
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1

$ErrorActionPreference = 'Stop'

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$SkillRoot = Join-Path $ClaudeDir 'skills'
$SkillDir = Join-Path $SkillRoot 'seo'
$AgentDir = Join-Path $ClaudeDir 'agents'

Write-Host '========================================'
Write-Host '  Claude SEO - local install'
Write-Host "  source: $RepoDir"
Write-Host "  target: $ClaudeDir"
Write-Host '========================================'
Write-Host ''

if (-not (Test-Path (Join-Path $RepoDir 'skills'))) {
    Write-Error "$RepoDir\skills is missing - run this script from inside the repository."
}

New-Item -ItemType Directory -Force -Path $SkillRoot, $AgentDir | Out-Null

function Copy-Tree($Source, $Target) {
    New-Item -ItemType Directory -Force -Path $Target | Out-Null
    Copy-Item -Path (Join-Path $Source '*') -Destination $Target -Recurse -Force
}

Write-Host '-> Installing skills...'
foreach ($skill in Get-ChildItem -Path (Join-Path $RepoDir 'skills') -Directory) {
    Copy-Tree $skill.FullName (Join-Path $SkillRoot $skill.Name)
    Write-Host "    $($skill.Name)"
}

Write-Host '-> Installing subagents...'
Copy-Item -Path (Join-Path $RepoDir 'agents\*.md') -Destination $AgentDir -Force

Write-Host '-> Installing bundled tooling...'
foreach ($asset in @('scripts', 'schema', 'data', 'pdf', 'hooks', 'bin')) {
    $src = Join-Path $RepoDir $asset
    if (Test-Path $src) { Copy-Tree $src (Join-Path $SkillDir $asset) }
}
foreach ($req in @('requirements.txt', 'pyproject.toml')) {
    $src = Join-Path $RepoDir $req
    if (Test-Path $src) { Copy-Item -Path $src -Destination (Join-Path $SkillDir $req) -Force }
}
# The plugin manifest carries the version the runtime reports.
$manifestDir = Join-Path $SkillDir '.claude-plugin'
New-Item -ItemType Directory -Force -Path $manifestDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir '.claude-plugin\plugin.json') -Destination $manifestDir -Force

Write-Host '-> Installing optional MCP extensions...'
$extRoot = Join-Path $RepoDir 'extensions'
if (Test-Path $extRoot) {
    foreach ($ext in Get-ChildItem -Path $extRoot -Directory) {
        $extSkills = Join-Path $ext.FullName 'skills'
        if (Test-Path $extSkills) {
            foreach ($extSkill in Get-ChildItem -Path $extSkills -Directory) {
                Copy-Tree $extSkill.FullName (Join-Path $SkillRoot $extSkill.Name)
            }
        }
        $extAgents = Join-Path $ext.FullName 'agents'
        if (Test-Path $extAgents) {
            Copy-Item -Path (Join-Path $extAgents '*.md') -Destination $AgentDir -Force
        }
        foreach ($sub in @('references', 'scripts', 'docs')) {
            $src = Join-Path $ext.FullName $sub
            if (Test-Path $src) {
                Copy-Tree $src (Join-Path $SkillDir "extensions\$($ext.Name)\$sub")
            }
        }
        Write-Host "    $($ext.Name)"
    }
}

Write-Host ''
Write-Host 'Installed.'
Write-Host ''
Write-Host 'Next steps:'
Write-Host '  1. Restart Claude Code.'
Write-Host '  2. Run: /seo setup      (creates the isolated Python env + Playwright Chromium)'
Write-Host '  3. Run: /seo doctor     (verifies the runtime)'
Write-Host '  4. Run: /seo audit https://example.com'
Write-Host ''
Write-Host 'Note: PostToolUse hook enforcement only loads through a plugin install;'
Write-Host '      the hook files are copied here on a best-effort basis.'
