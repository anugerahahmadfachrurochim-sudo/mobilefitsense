#Requires -Version 7.0
<#
.SYNOPSIS
  Verifikasi konsistensi versioning FitSense Mobile (versi, branch rilis, dan tag Git).

.DESCRIPTION
  Membaca version/version.json sebagai sumber kebenaran lalu memastikan:
    - pubspec.yaml, VERSION.md, version/README.md, dan versi di layar aplikasi cocok.
    - Branch rilis di version.json sama dengan versi X.Y.Z.
    - Tag Git di version.json sama dengan vX.Y.Z.
  Jika -Tag diisi, tag yang diberikan harus sama dengan versi di version.json.
  Jika -CheckGit dipakai bersama -Tag, skrip juga memastikan tag berupa annotated tag,
  commit tag termasuk dalam branch rilis X.Y.Z, dan commit HEAD juga termasuk
  dalam branch rilis X.Y.Z (lokal atau origin).

.PARAMETER Tag
  Tag rilis yang diverifikasi, contoh: v2.0.0.

.PARAMETER CheckGit
  Verifikasi Git: tag annotated, commit tag dan HEAD termasuk dalam branch rilis X.Y.Z.

.EXAMPLE
  pwsh version/verify.ps1

.EXAMPLE
  pwsh version/verify.ps1 -Tag v2.0.0 -CheckGit
#>
[CmdletBinding()]
param(
    [string]$Tag = '',
    [switch]$CheckGit
)

$ErrorActionPreference = 'Stop'
$VersionDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $VersionDir

$errors = [System.Collections.Generic.List[string]]::new()
function Add-Error {
    param([Parameter(Mandatory)][string]$Message)
    [void]$errors.Add($Message)
}

function Read-RepoText {
    param([Parameter(Mandatory)][string]$RelativePath)
    $full = Join-Path $RepoRoot $RelativePath
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
        Add-Error "File tidak ditemukan: $RelativePath"
        return ''
    }
    return [System.IO.File]::ReadAllText($full)
}

function Get-FirstMatch {
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string]$Text,
        [Parameter(Mandatory)][string]$Pattern
    )
    $m = [regex]::Match($Text, $Pattern, [System.Text.RegularExpressions.RegexOptions]::Multiline)
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# ---------------------------------------------------------------------------
# 1. version/version.json
# ---------------------------------------------------------------------------

$versionJson = Read-RepoText 'version/version.json'
$data = $null
if ($versionJson) {
    try {
        $data = $versionJson | ConvertFrom-Json
    } catch {
        Add-Error "version/version.json bukan JSON yang valid: $($_.Exception.Message)"
    }
}
if ($null -eq $data) {
    $errors | ForEach-Object { Write-Host "ERROR: $_" -ForegroundColor Red }
    exit 1
}

foreach ($field in @('major', 'minor', 'patch', 'build', 'version', 'fullVersion', 'flutterVersion', 'branch', 'gitTag')) {
    if ($null -eq $data.$field) {
        Add-Error "version/version.json tidak memiliki field '$field'."
    }
}

$major = [int]$data.major
$minor = [int]$data.minor
$patch = [int]$data.patch
$build = [int]$data.build
$version = "$major.$minor.$patch"
$full = "$version+$build"
$expectedTag = "v$version"

if ($build -lt 1) {
    Add-Error "version/version.json: build number harus >= 1 (sekarang $build)."
}
if ([string]$data.version -ne $version) {
    Add-Error "version/version.json: 'version' bernilai '$($data.version)', seharusnya '$version'."
}
if ([string]$data.fullVersion -ne $full) {
    Add-Error "version/version.json: 'fullVersion' bernilai '$($data.fullVersion)', seharusnya '$full'."
}
if ([string]$data.flutterVersion -ne $full) {
    Add-Error "version/version.json: 'flutterVersion' bernilai '$($data.flutterVersion)', seharusnya '$full'."
}
if ([string]$data.branch -ne $version) {
    Add-Error "version/version.json: 'branch' bernilai '$($data.branch)', seharusnya '$version' (branch rilis mengikuti versi X.Y.Z)."
}
if ([string]$data.gitTag -ne $expectedTag) {
    Add-Error "version/version.json: 'gitTag' bernilai '$($data.gitTag)', seharusnya '$expectedTag'."
}

# ---------------------------------------------------------------------------
# 2. pubspec.yaml
# ---------------------------------------------------------------------------

$pubspec = Read-RepoText 'pubspec.yaml'
$pubVersion = Get-FirstMatch $pubspec '^version:\s*(\S+)\s*$'
if ($pubVersion -ne $full) {
    Add-Error "pubspec.yaml: version bernilai '$pubVersion', seharusnya '$full'."
}

# ---------------------------------------------------------------------------
# 3. VERSION.md
# ---------------------------------------------------------------------------

$versionMd = Read-RepoText 'VERSION.md'
$mdVersion = Get-FirstMatch $versionMd '^\| Versi \| \*\*([^*]+)\*\* \|'
$mdBranch = Get-FirstMatch $versionMd '^\| Branch \| `([^`]+)` \|'
$mdTag = Get-FirstMatch $versionMd '^\| Tag Git \| `([^`]+)` \|'
if ($mdVersion -ne $full) {
    Add-Error "VERSION.md: baris '| Versi |' bernilai '$mdVersion', seharusnya '$full'."
}
if ($mdBranch -ne $version) {
    Add-Error "VERSION.md: baris '| Branch |' bernilai '$mdBranch', seharusnya '$version'."
}
if ($mdTag -ne $expectedTag) {
    Add-Error "VERSION.md: baris '| Tag Git |' bernilai '$mdTag', seharusnya '$expectedTag'."
}
if ($versionMd -notmatch [regex]::Escape("version: $full")) {
    Add-Error "VERSION.md: tidak menemukan 'version: $full' pada baris sumber versi."
}
if (-not $versionMd.Contains(('| Mobile (`mobilefitsense`) | ' + $full + ' |'))) {
    Add-Error "VERSION.md: baris kompatibilitas mobile bukan '$full'."
}
if (-not $versionMd.Contains("| $full |")) {
    Add-Error "VERSION.md: riwayat versi tidak memuat baris untuk '$full'."
}

# ---------------------------------------------------------------------------
# 4. version/README.md
# ---------------------------------------------------------------------------

$readme = Read-RepoText 'version/README.md'
$readmeFields = @(
    @{ Pattern = '^\| MAJOR \| \*\*(\d+)\*\* \|'; Expected = "$major"; Label = 'MAJOR' },
    @{ Pattern = '^\| MINOR \| \*\*(\d+)\*\* \|'; Expected = "$minor"; Label = 'MINOR' },
    @{ Pattern = '^\| PATCH \| \*\*(\d+)\*\* \|'; Expected = "$patch"; Label = 'PATCH' },
    @{ Pattern = '^\| BUILD \| \*\*(\d+)\*\* \|'; Expected = "$build"; Label = 'BUILD' },
    @{ Pattern = '^\| Versi lengkap \| \*\*([^*]+)\*\* \|'; Expected = $full; Label = 'Versi lengkap' }
)
foreach ($field in $readmeFields) {
    $value = Get-FirstMatch $readme $field.Pattern
    if ($value -ne $field.Expected) {
        Add-Error "version/README.md: baris '| $($field.Label) |' bernilai '$value', seharusnya '$($field.Expected)'."
    }
}
if (-not $readme.Contains("| $full |")) {
    Add-Error "version/README.md: riwayat versi tidak memuat baris untuk '$full'."
}

# ---------------------------------------------------------------------------
# 5. Versi yang ditampilkan di layar aplikasi
# ---------------------------------------------------------------------------

$versionEsc = [regex]::Escape($version)
$appVersionTargets = @(
    @{
        Path    = 'lib/features/personalization/screens/settings/help/help_about_screen.dart'
        Pattern = "(static const _appVersion = ')$versionEsc(')"
    },
    @{
        Path    = 'lib/features/personalization/screens/settings/licenses_screen.dart'
        Pattern = "(static const appVersion = ')$versionEsc(')"
    },
    @{
        Path    = 'lib/features/personalization/screens/settings/help/support/support_form.dart'
        Pattern = "(appVersion: ')$versionEsc(')"
    },
    @{
        Path    = 'lib/features/personalization/screens/settings/help/support/technical/technical_issue_screen.dart'
        Pattern = '(\$\{l10n\.supportAppVersion\}: )' + $versionEsc + "(')"
    },
    @{
        Path    = 'lib/features/wear/screens/wear_settings_pages.dart'
        Pattern = "(l10n\.wearSettingsAppVersion, ')$versionEsc(')"
    }
)
foreach ($target in $appVersionTargets) {
    $text = Read-RepoText $target.Path
    if ($text -and -not [regex]::IsMatch($text, $target.Pattern)) {
        Add-Error "$($target.Path): versi tampilan '$version' tidak ditemukan."
    }
}

# ---------------------------------------------------------------------------
# 6. Tag Git (opsional)
# ---------------------------------------------------------------------------

if ($Tag) {
    if ($Tag -ne $expectedTag) {
        Add-Error "Tag '$Tag' tidak sesuai dengan versi di version.json ('$expectedTag')."
    }

    if ($CheckGit) {
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
            Add-Error 'Git tidak ditemukan di PATH; verifikasi Git tidak dapat dijalankan.'
        } else {
            $inside = (& git -C $RepoRoot rev-parse --is-inside-work-tree 2>$null | Out-String).Trim()
            if ($LASTEXITCODE -ne 0 -or $inside -ne 'true') {
                Add-Error "Bukan repositori Git: $RepoRoot"
            } else {
                $tagType = (& git -C $RepoRoot cat-file -t "refs/tags/$Tag" 2>$null | Out-String).Trim()
                $tagCommit = ''
                if ($LASTEXITCODE -ne 0 -or $tagType -ne 'tag') {
                    Add-Error "Tag '$Tag' tidak ditemukan atau bukan annotated tag (buat dengan 'git tag -a')."
                } else {
                    $tagCommit = (& git -C $RepoRoot rev-parse "$Tag^{commit}" 2>$null | Out-String).Trim()
                    if ($LASTEXITCODE -ne 0 -or -not $tagCommit) {
                        Add-Error "Tidak dapat membaca commit dari tag '$Tag'."
                    }
                }

                $checkedRefs = 0
                $branchContainsHead = $false
                $branchContainsTag = $false
                foreach ($candidate in @("refs/heads/$version", "refs/remotes/origin/$version")) {
                    $branchSha = (& git -C $RepoRoot rev-parse --verify --quiet $candidate 2>$null | Out-String).Trim()
                    if ($LASTEXITCODE -ne 0 -or -not $branchSha) { continue }
                    $checkedRefs++
                    if (-not $branchContainsHead) {
                        & git -C $RepoRoot merge-base --is-ancestor HEAD $candidate 2>$null
                        if ($LASTEXITCODE -eq 0) { $branchContainsHead = $true }
                    }
                    if ($tagCommit -and -not $branchContainsTag) {
                        & git -C $RepoRoot merge-base --is-ancestor $tagCommit $candidate 2>$null
                        if ($LASTEXITCODE -eq 0) { $branchContainsTag = $true }
                    }
                }
                if ($checkedRefs -eq 0) {
                    Add-Error "Branch rilis '$version' tidak ditemukan (lokal maupun origin)."
                } else {
                    if (-not $branchContainsHead) {
                        Add-Error "Commit HEAD tidak termasuk dalam branch rilis '$version' (lokal maupun origin)."
                    }
                    if ($tagCommit -and -not $branchContainsTag) {
                        Add-Error "Commit tag '$Tag' ($tagCommit) tidak termasuk dalam branch rilis '$version' (lokal maupun origin)."
                    }
                }
            }
        }
    }
}

# ---------------------------------------------------------------------------
# Hasil
# ---------------------------------------------------------------------------

if ($errors.Count -gt 0) {
    Write-Host ''
    Write-Host 'Verifikasi versioning GAGAL:' -ForegroundColor Red
    foreach ($e in $errors) {
        Write-Host "  - $e" -ForegroundColor Red
    }
    exit 1
}

Write-Host "OK: versi $full | branch rilis $version | tag $expectedTag"
if ($Tag) {
    $suffix = if ($CheckGit) { ', commit, dan branch rilis' } else { '' }
    Write-Host "OK: tag $Tag cocok dengan versi$suffix"
}
exit 0
