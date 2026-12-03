<#
    deploy.ps1 - Copy GuildSpy into the Forever AddOns folder.

    The repo keeps "## Version: @project-version@" for the packager; the deployed
    copy gets "dev". The repo copy is never modified.

    The glass material is the embedded LibGlass-1.0. The packager fetches it
    into Libs\LibGlass-1.0 (.pkgmeta externals); for a dev copy this script hands
    that job to the LibGlass checkout's own deploy.ps1, which checks the checkout,
    copies only the shipped files and prints its commit. The checkout is
    $env:LIBGLASS, else ..\LibGlass.

    GuildSpyProbe (Tools\GuildSpyProbe) is a ForeverProbe module, never shipped:
    the guild API's shapes (/fp steps gs guild, was /gspy probe until #67) and
    what GRM sends (#8, /fp steps gs grm). -Probe and -ProbeOnly hand both to
    the ForeverProbe checkout's deploy.ps1 -Module ($env:FOREVERPROBE, else
    ..\ForeverProbe): the host, then the module, checked, linted and stamped
    with the commit (## X-FP-Commit), or nothing at all when it refuses.

    Usage:
        pwsh Tools/deploy.ps1
        pwsh Tools/deploy.ps1 -Probe        # ...and GuildSpyProbe
        pwsh Tools/deploy.ps1 -ProbeOnly    # just GuildSpyProbe
        pwsh Tools/deploy.ps1 -AddOnsPath "D:\...\_forever_\Interface\AddOns"
#>

param(
    [string]$AddOnsPath = "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns",
    [switch]$Probe,
    [switch]$ProbeOnly
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path $AddOnsPath)) { Write-Error "AddOns path not found: $AddOnsPath"; exit 1 }

$ForeverProbe = if ($env:FOREVERPROBE) { $env:FOREVERPROBE } else { Join-Path (Split-Path -Parent $RepoRoot) "ForeverProbe" }
function Deploy-Probe {
    # The host first: GuildSpyProbe has ## Dependencies: ForeverProbe, so
    # without it the client loads no GuildSpyProbe at all.
    $fpDeploy = Join-Path $ForeverProbe "Tools\deploy.ps1"
    if (-not (Test-Path -LiteralPath $fpDeploy)) {
        Write-Error "ForeverProbe checkout not found at $ForeverProbe (clone github.com/Spotnick2/ForeverProbe there, or set `$env:FOREVERPROBE)"
        exit 1
    }
    # A checkout from before -Module (ForeverProbe#47) ignores the argument and
    # succeeds, deploying the host but not GuildSpyProbe (#126 review): read
    # its parameters first, without running it.
    $fpParams = (Get-Command -Name $fpDeploy -ErrorAction SilentlyContinue).Parameters
    if (-not ($fpParams -and $fpParams.ContainsKey("Module"))) {
        Write-Error "the ForeverProbe checkout at $ForeverProbe predates deploy.ps1 -Module (ForeverProbe#47): pull it, then deploy again. Stopped before deploying ForeverProbe or GuildSpyProbe."
        exit 1
    }
    # ForeverProbe's -Module (#118): the host, then the module after checking
    # it (its TOC depends on ForeverProbe, every listed file is inside its
    # folder, luac -p), with nothing copied when those checks refuse. It lints
    # the module's globals, stamps the copy's TOC with the commit and the time,
    # and removes files the module no longer lists.
    & pwsh -NoProfile -File $fpDeploy -AddOnsPath $AddOnsPath -Module (Join-Path $RepoRoot "Tools\GuildSpyProbe")
    if ($LASTEXITCODE -ne 0) {
        # Its checks run before any copy, but a copy can still fail after the
        # host is written: the folders may be partly updated.
        Write-Error ("the probe deploy failed: see ForeverProbe's error above. If it failed while copying, " +
            "AddOns\ForeverProbe may be updated and AddOns\GuildSpyProbe partly copied: fix the cause and deploy again.")
        exit 1
    }
    Write-Host "Probe: /reload is enough, a brand-new addon folder included. Then /fp steps gs guild (or grm)" -ForegroundColor Green
}
if ($ProbeOnly) { Deploy-Probe; exit 0 }

# A relative $env:LIBGLASS is from the repo root, as in the tests.
$LibGlass = if ($env:LIBGLASS) { $env:LIBGLASS } else { Join-Path (Split-Path -Parent $RepoRoot) "LibGlass" }
if (-not [System.IO.Path]::IsPathRooted($LibGlass)) { $LibGlass = Join-Path $RepoRoot $LibGlass }
if (-not (Test-Path -LiteralPath (Join-Path $LibGlass "Tools\deploy.ps1"))) {
    Write-Error "LibGlass checkout not found at $LibGlass (clone github.com/Spotnick2/LibGlass there, or set `$env:LIBGLASS)"
    exit 1
}

# The tag .pkgmeta pins is what the packager will ship. A dev checkout elsewhere
# is legitimate (trying a library change before a pin bump), but an in-game check
# then tests something the release won't carry: say so. For each embedded library
# (LibGlass, and LibAccountSync since #37), its own entry's pin, as
# tests/fetch_libglass.sh reads it.
function Test-LibPin([string]$Name, [string]$Checkout) {
    $pin = $null; $inLib = $false
    foreach ($line in Get-Content -LiteralPath (Join-Path $RepoRoot ".pkgmeta")) {
        if ($line -match ('^  Libs/' + [regex]::Escape($Name) + ':')) { $inLib = $true; continue }
        if ($inLib -and $line -match '^\s{0,2}\S') { break }
        if ($inLib -and $line -match '^\s+(commit|tag):\s*(\S+)\s*$') { $pin = $Matches[2]; break }
    }
    $want = $null; $head = $null; $dirty = $null
    try {
        $want = (git -C $Checkout rev-parse --verify --quiet "$pin^{commit}" 2>$null)
        $head = (git -C $Checkout rev-parse HEAD 2>$null)
        $dirty = (git -C $Checkout status --porcelain 2>$null)
    } catch { }
    if (-not $pin -or -not $want -or $want -ne $head -or $dirty) {
        Write-Host "WARNING: the $Name checkout is not at the .pkgmeta pin ($pin)$(if ($dirty) { ', or has uncommitted changes' }):" -ForegroundColor Yellow
        Write-Host "this deploy tests a library the release won't ship." -ForegroundColor Yellow
    }
}
Test-LibPin "LibGlass-1.0" $LibGlass

# The library first: its deploy checks the checkout and may refuse, and a refusal
# must leave the deployed addon as it was (a new TOC naming a library that never
# arrived would load no glass at all).
& pwsh -NoProfile -File (Join-Path $LibGlass "Tools\deploy.ps1") -Addon GuildSpy -AddOnsPath $AddOnsPath
if ($LASTEXITCODE -ne 0) { Write-Error "LibGlass deploy refused; GuildSpy was not touched"; exit 1 }

# LibAccountSync-1.0 (#37), the same way, from $env:LIBACCOUNTSYNC, else ..\LibAccountSync.
$LibAcct = if ($env:LIBACCOUNTSYNC) { $env:LIBACCOUNTSYNC } else { Join-Path (Split-Path -Parent $RepoRoot) "LibAccountSync" }
if (-not [System.IO.Path]::IsPathRooted($LibAcct)) { $LibAcct = Join-Path $RepoRoot $LibAcct }
if (-not (Test-Path -LiteralPath (Join-Path $LibAcct "Tools\deploy.ps1"))) {
    Write-Error "LibAccountSync checkout not found at $LibAcct (clone github.com/Spotnick2/LibAccountSync there, or set `$env:LIBACCOUNTSYNC)"
    exit 1
}
Test-LibPin "LibAccountSync-1.0" $LibAcct
& pwsh -NoProfile -File (Join-Path $LibAcct "Tools\deploy.ps1") -Addon GuildSpy -AddOnsPath $AddOnsPath
if ($LASTEXITCODE -ne 0) { Write-Error "LibAccountSync deploy refused; GuildSpy was not touched"; exit 1 }

$dest = Join-Path $AddOnsPath "GuildSpy"
Write-Host "Deploying GuildSpy -> $dest" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$files = @("GuildSpy.toc", "LICENSE") + (Get-ChildItem -LiteralPath $RepoRoot -File |
    Where-Object { $_.Extension -in ".lua", ".xml" } | Select-Object -ExpandProperty Name)
# A /reload picks up new files, new textures and TOC changes
# (References\Docs\PORTING-TBC-TO-FOREVER.md §5, re-measured 2026-11-16, #97).
foreach ($f in $files) {
    $src = Join-Path $RepoRoot $f
    if ($f -like "*.toc") {
        (Get-Content -LiteralPath $src -Raw) -replace '## Version: @project-version@', '## Version: dev' |
            Set-Content -LiteralPath (Join-Path $dest $f) -NoNewline
    } else {
        Copy-Item -LiteralPath $src -Destination (Join-Path $dest $f) -Force
    }
    Write-Host "  $f"
}
# A file removed from the repo must not linger where the client finds it.
Get-ChildItem -LiteralPath $dest -File | Where-Object { $files -notcontains $_.Name } | ForEach-Object {
    Write-Host "  removing stale $($_.Name)" -ForegroundColor DarkYellow
    Remove-Item -LiteralPath $_.FullName -Force
}

# Libs: the vendored libraries, mirrored exactly, so a library dropped from
# the repo doesn't linger where the client would still load it. Libs\LibGlass-1.0
# is LibGlass's deploy's (above), never touched here.
$libsSrc = Join-Path $RepoRoot "Libs"
$libsDest = Join-Path $dest "Libs"
$glassLib = "LibGlass-1.0"
$externals = @($glassLib, "LibAccountSync-1.0")      # each deployed by its own script (above)
if (Test-Path -LiteralPath $libsDest) {
    Get-ChildItem -LiteralPath $libsDest | Where-Object { $externals -notcontains $_.Name } |
        ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force }
}
if (Test-Path -LiteralPath $libsSrc) {
    New-Item -ItemType Directory -Force -Path $libsDest | Out-Null
    $vendored = Get-ChildItem -LiteralPath $libsSrc | Where-Object { $externals -notcontains $_.Name }
    foreach ($lib in $vendored) { Copy-Item -LiteralPath $lib.FullName -Destination $libsDest -Recurse -Force }
    Write-Host "  Libs\  ($(($vendored | Get-ChildItem -Recurse -File).Count) vendored files, and LibGlass-1.0)"
}

# Every file the TOC lists must be in the deployed copy: a TOC entry in a folder
# this script doesn't copy would otherwise only show as a load error in game.
$missing = Get-Content -LiteralPath (Join-Path $RepoRoot "GuildSpy.toc") |
    ForEach-Object { $_.Trim() } | Where-Object { $_ -match '\.(lua|xml)$' -and $_ -notmatch '^#' } |
    Where-Object { -not (Test-Path -LiteralPath (Join-Path $dest $_)) }
if ($missing) {
    $missing | ForEach-Object { Write-Host "  MISSING in the deployed copy: $_" -ForegroundColor Red }
    Write-Error "Deploy is incomplete: the TOC lists files that weren't copied."
    exit 1
}
Write-Host "  every TOC file is in place" -ForegroundColor DarkGray

# Media: our own textures (the logo, #97), mirrored exactly.
$mediaSrc = Join-Path $RepoRoot "Media"
$mediaDest = Join-Path $dest "Media"
$textures = @(if (Test-Path -LiteralPath $mediaSrc) { Get-ChildItem -LiteralPath $mediaSrc -File -Filter *.tga })
if ($textures.Count -gt 0) { New-Item -ItemType Directory -Force -Path $mediaDest | Out-Null }
foreach ($t in $textures) {
    $to = Join-Path $mediaDest $t.Name
    Copy-Item -LiteralPath $t.FullName -Destination $to -Force
    Write-Host "  Media\$($t.Name)"
}
if (Test-Path -LiteralPath $mediaDest) {
    Get-ChildItem -LiteralPath $mediaDest -File | Where-Object { ($textures | ForEach-Object Name) -notcontains $_.Name } |
        ForEach-Object { Write-Host "  removing stale Media\$($_.Name)" -ForegroundColor DarkYellow; Remove-Item -LiteralPath $_.FullName -Force }
}

Write-Host ""
Write-Host "In game:  /console scriptErrors 1   then   /reload   then   /gspy" -ForegroundColor Green

if ($Probe) { Write-Host ""; Deploy-Probe }
