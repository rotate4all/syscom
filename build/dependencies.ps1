<#
.SYNOPSIS
  Compares the components pinned in versions.json with their latest stable releases and, with -Apply, bumps them.

.DESCRIPTION
  Checked: LibreHardwareMonitorLib and Microsoft.Extensions.Hosting.WindowsServices (NuGet, newest stable release in
  the .NET channel's major version), Inno Setup (GitHub releases) and the .NET channel's support phase. The .NET runtime
  and PawnIO are pinned as "latest" and resolved when the package is built, so they never fall behind.

  Without -Apply it only reports: a pin that is behind is a bump, a .NET channel that is out of support is a problem
  (it needs a code change, not a version bump). Exits with 1 when there are problems, or bumps and -FailOnBumps.

  With -Apply it writes the bumps: versions.json, the example in docs/UPDATES.md, the SYSCOM patch version and a
  CHANGELOG.md section. The Dependencies workflow (.github/workflows/dependencies.yml) runs this every week and opens
  a pull request with the result, so an update only has to be merged.

  In GitHub Actions it also writes step outputs: bumps (how many), version (the new SYSCOM version, with -Apply),
  title and body (for the pull request; the body goes to the file in -BodyFile).

.EXAMPLE
  pwsh build/dependencies.ps1               # report only
  pwsh build/dependencies.ps1 -Apply        # bump what is behind
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$FailOnBumps,
    [string]$BodyFile,
    [string]$Root = (Split-Path $PSScriptRoot -Parent)
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$versionsPath = Join-Path $Root 'versions.json'
$versionsText = Get-Content $versionsPath -Raw
$pinned = $versionsText | ConvertFrom-Json
$problems = @()
$warnings = @()
$bumps = @()

function Latest-NuGet([string]$id, [string]$prefix = '') {
    $all = (Invoke-RestMethod "https://api.nuget.org/v3-flatcontainer/$($id.ToLower())/index.json").versions
    @($all | Where-Object { $_ -notmatch '-' -and $_.StartsWith($prefix) })[-1]
}

function Add-Bump([string]$key, [string]$name, [string]$latest) {
    $from = $pinned.$key
    if ($from -ne $latest) {
        $script:bumps += [pscustomobject]@{ Key = $key; Name = $name; From = $from; To = $latest }
    }
}

# .NET: the channel must be supported; its latest runtime goes into the package by itself ("runtime": "latest").
$channel = $pinned.dotnet.channel
$index = (Invoke-RestMethod 'https://builds.dotnet.microsoft.com/dotnet/release-metadata/releases-index.json').'releases-index'
$ours = $index | Where-Object { $_.'channel-version' -eq $channel }
if (-not $ours) { $problems += ".NET $channel is not a known release channel" }
elseif ($ours.'support-phase' -eq 'eol') { $problems += ".NET $channel is out of support" }
$newerLts = $index | Where-Object { $_.'release-type' -eq 'lts' -and $_.'support-phase' -eq 'active' -and [version]$_.'channel-version' -gt [version]$channel } | Select-Object -First 1
if ($newerLts) { $warnings += ".NET $($newerLts.'channel-version') LTS is out; SYSCOM is on $channel ($($ours.'support-phase'))." }
$runtime = if ($ours) { $ours.'latest-runtime' } else { '?' }

$lhm = Latest-NuGet 'LibreHardwareMonitorLib'
Add-Bump 'librehardwaremonitor' 'LibreHardwareMonitorLib' $lhm

$hosting = Latest-NuGet 'Microsoft.Extensions.Hosting.WindowsServices' "$($channel.Split('.')[0])."
Add-Bump 'windowsServices' 'Microsoft.Extensions.Hosting.WindowsServices' $hosting

# Inno Setup (builds SYSCOM-Setup.exe): its GitHub releases are tagged is-x_y_z.
$headers = @{ 'User-Agent' = 'SYSCOM-ci' }
if ($env:GH_TOKEN) { $headers.Authorization = "Bearer $env:GH_TOKEN" }
$inno = (Invoke-RestMethod 'https://api.github.com/repos/jrsoftware/issrc/releases/latest' -Headers $headers).tag_name -replace '^is-', '' -replace '_', '.'
Add-Bump 'innosetup' 'Inno Setup' $inno

Write-Output "LibreHardwareMonitorLib $lhm · Windows service hosting $hosting · .NET $channel runtime $runtime ($($ours.'support-phase')) · PawnIO: $($pinned.pawnio) · Inno Setup $inno"

function Set-Output([string]$name, [string]$value) {
    if (-not $env:GITHUB_OUTPUT) { return }
    $delimiter = "EOF_$([guid]::NewGuid().ToString('N'))"
    Add-Content $env:GITHUB_OUTPUT "$name<<$delimiter`n$value`n$delimiter" -Encoding utf8
}

# Replaces the value of "key": "..." in place, so the file keeps its formatting. Versions are digits and dots only.
function Set-Pin([string]$text, [string]$key, [string]$value, [switch]$IfPresent) {
    $pattern = "(`"$([regex]::Escape($key))`"\s*:\s*`")[^`"]*(`")"
    if ($text -notmatch $pattern) { if ($IfPresent) { return $text } else { throw "`"$key`" not found" } }
    $text -replace $pattern, "`${1}$value`${2}"
}

if ($Apply -and $bumps -and -not $problems) {
    $old = [version]$pinned.syscom
    $version = "$($old.Major).$($old.Minor).$($old.Build + 1)"
    $date = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd')

    # versions.json and its copy in docs/UPDATES.md: replace the values in place, so the formatting stays.
    $text = Set-Pin $versionsText 'syscom' $version
    foreach ($b in $bumps) { $text = Set-Pin $text $b.Key $b.To }
    [IO.File]::WriteAllText($versionsPath, $text)

    $docPath = Join-Path $Root 'docs/UPDATES.md'
    if (Test-Path $docPath) {
        $doc = Get-Content $docPath -Raw
        $doc = Set-Pin $doc 'syscom' $version -IfPresent
        foreach ($b in $bumps) { $doc = Set-Pin $doc $b.Key $b.To -IfPresent }
        [IO.File]::WriteAllText($docPath, $doc)
    }

    # CHANGELOG.md: a section for the new version above the newest one.
    $lines = foreach ($b in $bumps) {
        switch ($b.Key) {
            'windowsServices' {
                "- **Updated Windows service hosting from $($b.From) to $($b.To).** It's the library that runs SYSCOM as a Windows"
                "  service (Microsoft.Extensions.Hosting.WindowsServices), and it comes out with every .NET $channel update. The setup"
                "  and full package carry that update's .NET runtime ($runtime). On an installed PC the runtime is a separate"
                "  component: **Update all** in the tray app installs it (or set **Install updates automatically** to"
                "  **Every component**)."
            }
            'librehardwaremonitor' {
                "- **Updated LibreHardwareMonitor, which reads the sensors, from $($b.From) to $($b.To).** SYSCOM is built against it"
                "  and the setup carries it. On an installed PC it is a separate component: **Update all** in the tray app installs"
                "  it (or set **Install updates automatically** to **Every component**)."
            }
            'innosetup' {
                "- **Built the setup with Inno Setup $($b.To)** (was $($b.From)). Nothing changes on installed PCs."
            }
        }
    }
    $section = @("## [$version] - $date", '', '### Changed') + $lines + @("- The weekly dependency check found the newer release$(if ($bumps.Count -gt 1) { 's' }) and opened this update.", '', '')
    $changelogPath = Join-Path $Root 'CHANGELOG.md'
    $changelog = Get-Content $changelogPath -Raw
    $nl = if ($changelog -match "`r`n") { "`r`n" } else { "`n" }
    $at = [regex]::Match($changelog, '(?m)^## \[')
    if (-not $at.Success) { throw 'CHANGELOG.md has no version section' }
    $changelog = $changelog.Insert($at.Index, ($section -join $nl))
    [IO.File]::WriteAllText($changelogPath, $changelog)

    $names = ($bumps | ForEach-Object { "$($_.Name) $($_.To)" }) -join ', '
    $title = "Update $names ($version)"
    $rows = ($bumps | ForEach-Object { "| $($_.Name) | $($_.From) | $($_.To) |" }) -join "`n"
    $body = @"
The weekly **Dependencies** check found newer releases of components pinned in ``versions.json``:

| Component | Pinned | Latest |
|---|---|---|
$rows

This pull request bumps them, raises SYSCOM to **$version** (a patch release) and adds its ``CHANGELOG.md`` section.
Merging it publishes the release ``v$version``, and installed PCs update to it by themselves.

CI was started on this branch by the same workflow: a pull request opened by a workflow doesn't start workflows on
its own, so the checks below come from that run. The workflow updates this pull request if more updates come out
before it's merged.
"@
    Write-Output "Bumped to $version`: $names"
    Set-Output 'version' $version
    Set-Output 'title' $title
    if ($BodyFile) { [IO.File]::WriteAllText($BodyFile, $body) }
}

Set-Output 'bumps' "$($bumps.Count)"
foreach ($w in $warnings) { Write-Output "::warning::$w" }
foreach ($p in $problems) { Write-Output "::error::$p" }
foreach ($b in $bumps) { Write-Output "::$(if ($FailOnBumps) { 'error' } else { 'notice' })::$($b.Name): versions.json pins $($b.From), latest is $($b.To)" }
if ($problems -or ($FailOnBumps -and $bumps)) { exit 1 }
