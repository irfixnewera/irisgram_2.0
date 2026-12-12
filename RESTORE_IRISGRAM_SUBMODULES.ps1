$ErrorActionPreference = 'Stop'

Write-Host '=== Irisgram: restore Git submodules ===' -ForegroundColor Cyan

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git was not found. Install Git for Windows, reopen PowerShell, and run this script again.'
}

if (-not (Test-Path -LiteralPath '.gitmodules')) {
    throw 'The .gitmodules file was not found. Run this script from the Irisgram project root.'
}

if (-not (Test-Path -LiteralPath '.git')) {
    git init
    if ($LASTEXITCODE -ne 0) { throw 'git init failed.' }
}

if (-not (Test-Path -LiteralPath 'secrets_for_ci.env') -and (Test-Path -LiteralPath 'secrets_for_ci.env.example')) {
    Copy-Item -LiteralPath 'secrets_for_ci.env.example' -Destination 'secrets_for_ci.env'
    Write-Host 'Created secrets_for_ci.env from the example. No API keys were added.' -ForegroundColor Yellow
}

$entries = @(git config -f .gitmodules --get-regexp '^submodule\..*\.path$')
if ($LASTEXITCODE -ne 0 -or $entries.Count -eq 0) {
    throw 'Could not read submodule paths from .gitmodules.'
}

foreach ($entry in $entries) {
    $parts = $entry -split '\s+', 2
    if ($parts.Count -ne 2) { throw "Could not parse .gitmodules entry: $entry" }

    $key = $parts[0]
    $path = $parts[1]
    $name = $key.Substring('submodule.'.Length, $key.Length - 'submodule.'.Length - '.path'.Length)
    $url = git config -f .gitmodules --get "submodule.$name.url"
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($url)) {
        throw "URL is missing for submodule '$name'."
    }

    $gitMarker = Join-Path $path '.git'
    if (Test-Path -LiteralPath $gitMarker) {
        Write-Host "ALREADY PRESENT: $path" -ForegroundColor DarkGreen
        continue
    }

    if ((Test-Path -LiteralPath $path) -and @(Get-ChildItem -LiteralPath $path -Force -ErrorAction SilentlyContinue).Count -gt 0) {
        throw "Folder '$path' already contains files but is not a Git submodule. Stop here; do not delete it."
    }

    Write-Host "ADDING: $path" -ForegroundColor Cyan
    git submodule add --force --name $name $url $path
    if ($LASTEXITCODE -ne 0) { throw "Failed while adding '$path'. You can rerun this script after fixing the reported issue." }
}

Write-Host '=== Initializing and updating all submodules ===' -ForegroundColor Cyan
git submodule update --init --recursive
if ($LASTEXITCODE -ne 0) { throw 'Submodule update did not finish successfully. Keep this folder; rerun the script or share the error.' }

Write-Host '=== Submodule status ===' -ForegroundColor Cyan
git submodule status --recursive
if ($LASTEXITCODE -ne 0) { throw 'Could not read submodule status.' }

Write-Host 'Finished. Check that all expected modules have a commit hash and no line starts with - or +.' -ForegroundColor Green
