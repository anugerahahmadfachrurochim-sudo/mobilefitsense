#Requires -Version 7.0
<#
.SYNOPSIS
  Bump versi aplikasi FitSense Mobile (MAJOR.MINOR.PATCH+BUILD) dan jalankan checklist rilis.

.DESCRIPTION
  Menjalankan langkah checklist rilis mobilefitsense secara otomatis:
    1. Validasi version/version.json, tag Git belum ada, dan working tree bersih.
    2. Hitung versi baru: major | minor | patch, BUILD selalu +1.
    3. Update version/version.json, pubspec.yaml, VERSION.md,
       version/README.md, version/MAJOR.md, version/MINOR.md, version/PATCH.md.
    4. Update versi yang ditampilkan di layar aplikasi (file Dart).
    5. Tambah baris riwayat versi di VERSION.md dan version/README.md.
    6. Jalankan flutter analyze dan flutter test.
    7. Commit, push ke branch aktif, buat tag vX.Y.Z, dan push tag.
       Jika test gagal, perubahan file yang dibuat script dikembalikan.

.PARAMETER Part
  Jenis kenaikan versi: major, minor, atau patch.

.PARAMETER Message
  Deskripsi perubahan untuk baris riwayat versi. Default: "Rilis X.Y.Z+N".

.PARAMETER DryRun
  Tampilkan rencana perubahan tanpa menulis file, test, atau git.

.PARAMETER SkipTests
  Lewati flutter analyze dan flutter test.

.PARAMETER NoCommit
  Update file saja; jangan commit/push/tag.

.PARAMETER NoPush
  Commit dan tag lokal, tetapi jangan push ke remote.

.PARAMETER NoTag
  Jangan buat atau push tag Git.

.PARAMETER AllowDirty
  Izinkan script berjalan walau working tree tidak bersih.

.EXAMPLE
  pwsh version/bump.ps1 -Part patch -Message "Perbaiki crash pada layar tidur"

.EXAMPLE
  pwsh version/bump.ps1 -Part minor -Message "Tambah ringkasan nutrisi" -DryRun
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet('major', 'minor', 'patch')]
    [string]$Part,

    [string]$Message = '',

    [switch]$DryRun,
    [switch]$SkipTests,
    [switch]$NoCommit,
    [switch]$NoPush,
    [switch]$NoTag,
    [switch]$AllowDirty
)

$ErrorActionPreference = 'Stop'

$VersionDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $VersionDir
$script:ModifiedFiles = [System.Collections.Generic.List[string]]::new()

function Get-Text {
    param([Parameter(Mandatory)][string]$RelativePath)
    $full = Join-Path $RepoRoot $RelativePath
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
        throw "File tidak ditemukan: $RelativePath"
    }
    return [System.IO.File]::ReadAllText($full)
}

function Set-Text {
    param(
        [Parameter(Mandatory)][string]$RelativePath,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Content
    )
    $full = Join-Path $RepoRoot $RelativePath
    if (-not $DryRun) {
        [System.IO.File]::WriteAllText($full, $Content, [System.Text.UTF8Encoding]::new($false))
    }
    if (-not $script:ModifiedFiles.Contains($RelativePath)) {
        [void]$script:ModifiedFiles.Add($RelativePath)
    }
}

function Set-Regex {
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string]$Text,
        [Parameter(Mandatory)][string]$Pattern,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Replacement,
        [Parameter(Mandatory)][string]$Label
    )
    $found = [regex]::Matches($Text, $Pattern)
    if ($found.Count -eq 0) {
        throw "Pola untuk '$Label' tidak ditemukan (format dokumen mungkin berubah)."
    }
    $sb = { param($m) $Replacement }.GetNewClosure()
    return [regex]::Replace($Text, $Pattern, [System.Text.RegularExpressions.MatchEvaluator]$sb)
}

function Add-HistoryRow {
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string]$Text,
        [Parameter(Mandatory)][string]$Row
    )
    $pattern = '(?m)^(\| Versi \| Jenis \| Perubahan \|[ \t]*\r?\n\|[^\r\n]*\|[ \t]*\r?\n)'
    $m = [regex]::Match($Text, $pattern)
    if (-not $m.Success) {
        throw 'Tabel riwayat versi (| Versi | Jenis | Perubahan |) tidak ditemukan.'
    }
    $nl = if ($Text.Contains("`r`n")) { "`r`n" } else { "`n" }
    return $Text.Insert($m.Index + $m.Length, $Row + $nl)
}

# ---------------------------------------------------------------------------
# 1. Deteksi repo Git dan baca versi saat ini
# ---------------------------------------------------------------------------

$isGit = $false
if (Get-Command git -ErrorAction SilentlyContinue) {
    $gitCheck = & git -C $RepoRoot rev-parse --is-inside-work-tree 2>$null
    $isGit = ($LASTEXITCODE -eq 0 -and "$gitCheck".Trim() -eq 'true')
}

$versionData = (Get-Text 'version/version.json') | ConvertFrom-Json
$oldMajor = [int]$versionData.major
$oldMinor = [int]$versionData.minor
$oldPatch = [int]$versionData.patch
$oldBuild = [int]$versionData.build
$oldVersion = "$oldMajor.$oldMinor.$oldPatch"
$oldFull = "${oldVersion}+${oldBuild}"

# ---------------------------------------------------------------------------
# 2. Hitung versi baru
# ---------------------------------------------------------------------------

$newMajor = $oldMajor
$newMinor = $oldMinor
$newPatch = $oldPatch
switch ($Part) {
    'major' { $newMajor = $oldMajor + 1; $newMinor = 0; $newPatch = 0 }
    'minor' { $newMinor = $oldMinor + 1; $newPatch = 0 }
    'patch' { $newPatch = $oldPatch + 1 }
}
$newBuild = $oldBuild + 1
$newVersion = "$newMajor.$newMinor.$newPatch"
$newFull = "${newVersion}+${newBuild}"
$tag = "v$newVersion"
$partLabel = $Part.ToUpperInvariant()

if ([string]::IsNullOrWhiteSpace($Message)) {
    $Message = "Rilis $newFull"
}
$historyMessage = ($Message -replace '\r?\n', ' ') -replace '\|', '\|'

# ---------------------------------------------------------------------------
# 3. Validasi prasyarat Git
# ---------------------------------------------------------------------------

if ($isGit) {
    $existingTag = & git -C $RepoRoot tag --list $tag
    if ($LASTEXITCODE -eq 0 -and $existingTag) {
        throw "Tag Git $tag sudah ada. Naikkan versi atau hapus tag lama terlebih dahulu."
    }

    if (-not $DryRun -and -not $AllowDirty) {
        $dirty = & git -C $RepoRoot status --porcelain
        if ($dirty) {
            throw "Working tree tidak bersih. Commit/stash perubahan dulu, atau jalankan dengan -AllowDirty.`n$($dirty -join "`n")"
        }
    }

    $currentBranch = (& git -C $RepoRoot branch --show-current 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $currentBranch) {
        $branchName = $currentBranch
    } else {
        $branchName = [string]$versionData.branch
    }
} else {
    $branchName = [string]$versionData.branch
}

Write-Host ''
Write-Host 'FitSense Mobile - version bump'
Write-Host "  Jenis     : $partLabel"
Write-Host "  Sebelum   : $oldFull"
Write-Host "  Sesudah   : $newFull"
Write-Host "  Tag Git   : $tag"
Write-Host "  Branch    : $branchName"
Write-Host "  Riwayat   : $Message"
if ($DryRun) {
    Write-Host '  Mode      : DryRun (tidak menulis file, tidak test, tidak git)'
}
Write-Host ''

# ---------------------------------------------------------------------------
# 4. Update version/version.json
# ---------------------------------------------------------------------------

$versionData.major = $newMajor
$versionData.minor = $newMinor
$versionData.patch = $newPatch
$versionData.build = $newBuild
$versionData.version = $newVersion
$versionData.fullVersion = $newFull
$versionData.flutterVersion = $newFull
$versionData.branch = $branchName
$versionData.gitTag = $tag
$versionData.updatedAt = Get-Date -Format 'yyyy-MM-dd'
$jsonText = ($versionData | ConvertTo-Json -Depth 10) + "`n"
Set-Text 'version/version.json' $jsonText

# ---------------------------------------------------------------------------
# 5. Update pubspec.yaml
# ---------------------------------------------------------------------------

$pubspec = Get-Text 'pubspec.yaml'
$pubspec = Set-Regex $pubspec '(?m)^version:[ \t]*[^\r\n]+' "version: $newFull" 'version di pubspec.yaml'
Set-Text 'pubspec.yaml' $pubspec

# ---------------------------------------------------------------------------
# 6. Update VERSION.md
# ---------------------------------------------------------------------------

$versionMd = Get-Text 'VERSION.md'
$versionMd = Set-Regex $versionMd '(?m)^\| Versi \| \*\*[^*\r\n]+\*\* \|' ('| Versi | **' + $newFull + '** |') 'Versi di VERSION.md'
$versionMd = Set-Regex $versionMd '(?m)^\| Branch \| `[^`\r\n]+` \|' ('| Branch | `' + $branchName + '` |') 'Branch di VERSION.md'
$versionMd = Set-Regex $versionMd '(?m)^\| Tag Git \| `[^`\r\n]+` \|' ('| Tag Git | `' + $tag + '` |') 'Tag Git di VERSION.md'
$versionMd = Set-Regex $versionMd '(?m)^\| Sumber versi di kode \|[^\r\n]*' ('| Sumber versi di kode | `pubspec.yaml` → `version: ' + $newFull + '` |') 'Sumber versi di VERSION.md'
$versionMd = Set-Regex $versionMd '(?m)^\| Mobile \(`mobilefitsense`\) \|[^\r\n]*' ('| Mobile (`mobilefitsense`) | ' + $newFull + ' | Klien untuk Android & Wear OS |') 'Kompatibilitas mobile di VERSION.md'
$versionMd = Add-HistoryRow $versionMd ("| $newFull | $partLabel | $historyMessage |")
Set-Text 'VERSION.md' $versionMd

# ---------------------------------------------------------------------------
# 7. Update version/README.md
# ---------------------------------------------------------------------------

$readme = Get-Text 'version/README.md'
$readme = Set-Regex $readme '(?m)^\| MAJOR \| \*\*\d+\*\* \|' ('| MAJOR | **' + $newMajor + '** |') 'MAJOR di version/README.md'
$readme = Set-Regex $readme '(?m)^\| MINOR \| \*\*\d+\*\* \|' ('| MINOR | **' + $newMinor + '** |') 'MINOR di version/README.md'
$readme = Set-Regex $readme '(?m)^\| PATCH \| \*\*\d+\*\* \|' ('| PATCH | **' + $newPatch + '** |') 'PATCH di version/README.md'
$readme = Set-Regex $readme '(?m)^\| BUILD \| \*\*\d+\*\* \|' ('| BUILD | **' + $newBuild + '** |') 'BUILD di version/README.md'
$readme = Set-Regex $readme '(?m)^\| Versi lengkap \|[^\r\n]*' ('| Versi lengkap | **' + $newFull + '** | Ditulis di `pubspec.yaml` → `version: ' + $newFull + '` |') 'Versi lengkap di version/README.md'
$readme = Add-HistoryRow $readme ("| $newFull | $partLabel | $historyMessage |")
Set-Text 'version/README.md' $readme

# ---------------------------------------------------------------------------
# 8. Update version/MAJOR.md, version/MINOR.md, version/PATCH.md
# ---------------------------------------------------------------------------

$nextMajorVersion = "$($newMajor + 1).0.0+$($newBuild + 1)"
$nextMinorVersion = "$newMajor.$($newMinor + 1).0+$($newBuild + 1)"
$nextPatchVersion = "$newMajor.$newMinor.$($newPatch + 1)+$($newBuild + 1)"

$majorMd = Get-Text 'version/MAJOR.md'
$majorMd = Set-Regex $majorMd '(?m)^\| MAJOR \| \*\*\d+\*\* \|' ('| MAJOR | **' + $newMajor + '** |') 'MAJOR di version/MAJOR.md'
$majorMd = Set-Regex $majorMd '(?m)^\| Contoh versi \| `[^`\r\n]+` \|' ('| Contoh versi | `' + $newFull + '` |') 'Contoh versi di version/MAJOR.md'
$majorMd = Set-Regex $majorMd '(?m)^\| Jika naik \|[^\r\n]*' ('| Jika naik | `' + $newFull + '` → `' + $nextMajorVersion + '` |') 'Jika naik di version/MAJOR.md'
Set-Text 'version/MAJOR.md' $majorMd

$minorMd = Get-Text 'version/MINOR.md'
$minorMd = Set-Regex $minorMd '(?m)^\| MINOR \| \*\*\d+\*\* \|' ('| MINOR | **' + $newMinor + '** |') 'MINOR di version/MINOR.md'
$minorMd = Set-Regex $minorMd '(?m)^\| Contoh versi \| `[^`\r\n]+` \|' ('| Contoh versi | `' + $newFull + '` |') 'Contoh versi di version/MINOR.md'
$minorMd = Set-Regex $minorMd '(?m)^\| Jika naik \|[^\r\n]*' ('| Jika naik | `' + $newFull + '` → `' + $nextMinorVersion + '` |') 'Jika naik di version/MINOR.md'
Set-Text 'version/MINOR.md' $minorMd

$patchMd = Get-Text 'version/PATCH.md'
$patchMd = Set-Regex $patchMd '(?m)^\| PATCH \| \*\*\d+\*\* \|' ('| PATCH | **' + $newPatch + '** |') 'PATCH di version/PATCH.md'
$patchMd = Set-Regex $patchMd '(?m)^\| Contoh versi \| `[^`\r\n]+` \|' ('| Contoh versi | `' + $newFull + '` |') 'Contoh versi di version/PATCH.md'
$patchMd = Set-Regex $patchMd '(?m)^\| Jika naik \|[^\r\n]*' ('| Jika naik | `' + $newFull + '` → `' + $nextPatchVersion + '` |') 'Jika naik di version/PATCH.md'
Set-Text 'version/PATCH.md' $patchMd

# ---------------------------------------------------------------------------
# 9. Update versi yang ditampilkan di layar aplikasi
# ---------------------------------------------------------------------------

$oldEsc = [regex]::Escape($oldVersion)
$appVersionTargets = @(
    @{
        Path    = 'lib/features/personalization/screens/settings/help/help_about_screen.dart'
        Pattern = "(static const _appVersion = ')$oldEsc(')"
    },
    @{
        Path    = 'lib/features/personalization/screens/settings/licenses_screen.dart'
        Pattern = "(static const appVersion = ')$oldEsc(')"
    },
    @{
        Path    = 'lib/features/personalization/screens/settings/help/support/support_form.dart'
        Pattern = "(appVersion: ')$oldEsc(')"
    },
    @{
        Path    = 'lib/features/personalization/screens/settings/help/support/technical/technical_issue_screen.dart'
        Pattern = '(\$\{l10n\.supportAppVersion\}: )' + $oldEsc + "(')"
    },
    @{
        Path    = 'lib/features/wear/screens/wear_settings_pages.dart'
        Pattern = "(l10n\.wearSettingsAppVersion, ')$oldEsc(')"
    }
)
foreach ($target in $appVersionTargets) {
    $rel = $target.Path
    $dartText = Get-Text $rel
    $count = ([regex]::Matches($dartText, $target.Pattern)).Count
    if ($count -eq 0) {
        throw "Versi $oldVersion tidak ditemukan di $rel. Perbarui pola di version/bump.ps1 atau cek konsistensi versi aplikasi."
    }
    $dartText = [regex]::Replace($dartText, $target.Pattern, ('${1}' + $newVersion + '${2}'))
    Set-Text $rel $dartText
    Write-Host "  update $rel ($count occurrence(s))"
}

# ---------------------------------------------------------------------------
# 10. DryRun berhenti di sini
# ---------------------------------------------------------------------------

if ($DryRun) {
    Write-Host ''
    Write-Host 'DryRun selesai. File yang akan diubah:'
    foreach ($f in $script:ModifiedFiles) {
        Write-Host "  - $f"
    }
    exit 0
}

# ---------------------------------------------------------------------------
# 11. Jalankan flutter analyze dan flutter test
# ---------------------------------------------------------------------------

if (-not $SkipTests) {
    Push-Location $RepoRoot
    try {
        Write-Host ''
        Write-Host 'Menjalankan flutter analyze...'
        & flutter analyze
        if ($LASTEXITCODE -ne 0) {
            throw "flutter analyze gagal (exit code $LASTEXITCODE)."
        }

        Write-Host 'Menjalankan flutter test...'
        & flutter test
        if ($LASTEXITCODE -ne 0) {
            throw "flutter test gagal (exit code $LASTEXITCODE)."
        }
    } catch {
        Write-Warning 'Test gagal; mengembalikan perubahan file yang dibuat script...'
        if ($isGit) {
            $paths = $script:ModifiedFiles.ToArray()
            & git -C $RepoRoot checkout -- $paths | Out-Null
        } else {
            Write-Warning 'Bukan repo Git; file yang sudah diubah tidak dikembalikan otomatis.'
        }
        throw
    } finally {
        Pop-Location
    }
}

# ---------------------------------------------------------------------------
# 12. Commit, push, tag, push tag
# ---------------------------------------------------------------------------

if ($isGit -and -not $NoCommit) {
    $paths = $script:ModifiedFiles.ToArray()
    & git -C $RepoRoot add -- $paths
    if ($LASTEXITCODE -ne 0) {
        throw 'git add gagal.'
    }

    $commitMessage = "chore(release): $newFull ($partLabel)"
    & git -C $RepoRoot commit -m $commitMessage
    if ($LASTEXITCODE -ne 0) {
        throw 'git commit gagal.'
    }

    if (-not $NoTag) {
        & git -C $RepoRoot tag -a $tag -m "Release $newFull"
        if ($LASTEXITCODE -ne 0) {
            throw "git tag $tag gagal."
        }
    }

    if (-not $NoPush) {
        & git -C $RepoRoot push
        if ($LASTEXITCODE -ne 0) {
            throw "git push gagal. Jalankan 'git push' manual dari $RepoRoot."
        }
        if (-not $NoTag) {
            & git -C $RepoRoot push origin $tag
            if ($LASTEXITCODE -ne 0) {
                throw "git push tag $tag gagal. Jalankan 'git push origin $tag' manual."
            }
        }
    }
} elseif (-not $isGit) {
    Write-Warning 'Bukan repo Git; commit, push, dan tag dilewati.'
} elseif ($NoCommit) {
    Write-Host 'NoCommit: perubahan file tidak di-commit/di-push/di-tag.'
}

Write-Host ''
Write-Host "Selesai: $oldFull -> $newFull"
Write-Host 'File yang diperbarui:'
foreach ($f in $script:ModifiedFiles) {
    Write-Host "  - $f"
}
