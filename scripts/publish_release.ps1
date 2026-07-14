# publish_release.ps1 - build Femboy zip and create GitHub release.
# Run: pwsh -NoProfile -File scripts/publish_release.ps1 -Version 0.1.6
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Version,
    [string]$Tag = "",
    [switch]$SkipBuild,
    [switch]$Draft
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
if (-not $Tag) { $Tag = "v$Version" }

if (-not $SkipBuild) {
    & pwsh -NoProfile -File (Join-Path $repoRoot "scripts\build_release.ps1")
}

$pluginZip = Join-Path $repoRoot "releases\STLT-Rewired-Femboy.zip"
if (-not (Test-Path -LiteralPath $pluginZip)) { throw "Missing release asset: $pluginZip" }

$notes = @"
STLT-Rewired Femboy Edition $Version (Linux)

Full stack install:
  curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash

Launch Steam:
  curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/launch-steam.sh | bash

Plugin-only update:
  curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/update.sh | bash
"@

$bodyFile = Join-Path $env:TEMP ("femboy-release-notes-" + [guid]::NewGuid().ToString("N") + ".md")
Set-Content -Path $bodyFile -Value $notes -Encoding UTF8

try {
    if ($Draft) {
        gh release create $Tag $pluginZip --title "Rewired Femboy Edition $Version" --notes-file $bodyFile --draft
    } else {
        gh release create $Tag $pluginZip --title "Rewired Femboy Edition $Version" --notes-file $bodyFile
    }
    Write-Host "Release $Tag published." -ForegroundColor Green
}
finally {
    Remove-Item -LiteralPath $bodyFile -Force -ErrorAction SilentlyContinue
}
