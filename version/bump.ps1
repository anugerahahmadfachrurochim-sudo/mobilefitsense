#Requires -Version 7.0
<#
.SYNOPSIS
  Bump versi aplikasi FitSense Mobile (MAJOR.MINOR.PATCH+BUILD) dan jalankan checklist rilis.

.DESCRIPTION
  Menjalankan langkah checklist rilis mobilefitsense secara otomatis:
    1. Validasi konsistensi versi saat ini (verify.ps1), tag Git belum ada,
       dan working tree bersih.
    2. Hitung versi baru: major | minor | patch, BUILD selalu +1.
    3. Siapkan branch rilis X.Y.Z: pindah ke branch itu bila sudah ada (hanya boleh
       bila branch tersebut tidak punya commit di luar HEAD), atau buat branch baru
       dari HEAD. Branch rilis selalu mengikuti versi X.Y.Z, bukan nama branch aktif.
    4. Update version/version.json, pubspec.yaml, VERSION.md,
       version/README.md, version/MAJOR.md, version/MINOR.md, version/PATCH.md.
    5. Update versi yang ditampilkan di layar aplikasi (file Dart).
    6. Tambah baris riwayat versi di VERSION.md dan version/README.md.
    7. Jalankan flutter analyze dan flutter test.
    8. Commit di branch rilis, buat annotated tag vX.Y.Z di commit rilis,
       verifikasi dengan verify.ps1 -Tag vX.Y.Z -CheckGit, push branch rilis,
       lalu push tag.
       Jika test/verifikasi gagal sebelum push, perubahan file, commit, tag, dan
       branch rilis dikembalikan ke kondisi semula.

.PARAMETER Part
  Jenis kenaikan versi: major, minor, atau patch.

.PARAMETER Message
  Deskripsi perubahan untuk baris riwayat versi. Default: "Rilis X.Y.Z+N".

.PARAMETER DryRun
  Tampilkan rencana perubahan tanpa menulis file, test, atau git.

.PARAMETER SkipTests
  Lewati flutter analyze dan flutter test.

.PARAMETER NoCommit
  Update file saja di branch aktif; jangan pindah/buat branch rilis, commit, push, atau tag.

.PARAMETER NoPush
  Pindah/buat branch rilis, commit, dan tag lokal, tetapi jangan push ke remote.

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

function Invoke-VersionVerify {
    param([string]$ExpectedTag = '')
    $verifyScript = Join-Path $VersionDir 'verify.ps1'
    if (-not (Test-Path -LiteralPath $verifyScript -PathType Leaf)) {
        throw 'File tidak ditemukan: version/verify.ps1'
    }
    $verifyArgs = @('-NoProfile', '-File', $verifyScript)
    if ($ExpectedTag) {
        $verifyArgs += @('-Tag', $ExpectedTag, '-CheckGit')
    }
    & pwsh @verifyArgs
    if ($LASTEXITCODE -ne 0) {
        throw 'Verifikasi versioning gagal (version/verify.ps1).'
    }
}

function Initialize-ReleaseBranch {
    param(
        [string]$CurrentBranch,
        [string]$OriginalHead
    )

    $state = [pscustomobject]@{
        ReleaseBranch       = $releaseBranch
        OriginalBranch      = $CurrentBranch
        OriginalHead        = $OriginalHead
        Switched            = $false
        CreatedLocal        = $false
        ExistingLocalOldSha = $null
    }

    if ($CurrentBranch -eq $releaseBranch) {
        Write-Host "  Branch rilis: sudah berada di branch '$releaseBranch'"
        return $state
    }

    $hasOrigin = $false
    & git -C $RepoRoot remote get-url origin *> $null
    if ($LASTEXITCODE -eq 0) { $hasOrigin = $true }

    if ($hasOrigin) {
        $remoteOutput = & git -C $RepoRoot ls-remote --heads origin "refs/heads/$releaseBranch" 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "Tidak dapat memeriksa branch remote '$releaseBranch': $($remoteOutput -join ' ')"
        }
        if ($remoteOutput) {
            & git -C $RepoRoot fetch --no-tags origin "+refs/heads/$($releaseBranch):refs/remotes/origin/$releaseBranch" 2>&1 | Out-Null
            if ($LASTEXITCODE -ne 0) {
                throw "Gagal mengambil branch remote '$releaseBranch'."
            }
            & git -C $RepoRoot merge-base --is-ancestor "refs/remotes/origin/$releaseBranch" $OriginalHead 2>$null
            if ($LASTEXITCODE -ne 0) {
                throw "Branch rilis '$releaseBranch' sudah ada di origin dan memiliki commit yang tidak ada di HEAD. Pindah ke branch '$releaseBranch' lalu jalankan ulang, atau periksa manual."
            }
        }
    }

    $localSha = (& git -C $RepoRoot rev-parse --verify --quiet "refs/heads/$releaseBranch" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $localSha) {
        & git -C $RepoRoot merge-base --is-ancestor "refs/heads/$releaseBranch" $OriginalHead 2>$null
        if ($LASTEXITCODE -ne 0) {
            throw "Branch lokal '$releaseBranch' sudah ada dan memiliki commit yang tidak ada di HEAD. Pindah ke branch itu atau hapus jika sudah tidak dipakai."
        }
        if ($localSha -ne $OriginalHead) {
            & git -C $RepoRoot branch -f $releaseBranch $OriginalHead
            if ($LASTEXITCODE -ne 0) { throw "Gagal memindahkan branch '$releaseBranch' ke HEAD." }
            $state.ExistingLocalOldSha = $localSha
        }
        & git -C $RepoRoot switch $releaseBranch 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Gagal berpindah ke branch '$releaseBranch'." }
    } else {
        & git -C $RepoRoot switch -c $releaseBranch --no-track 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Gagal membuat branch '$releaseBranch'." }
        $state.CreatedLocal = $true
    }

    $state.Switched = $true
    Write-Host "  Branch rilis: pindah dari '$CurrentBranch' ke '$releaseBranch'"
    return $state
}

function Undo-ReleaseBranchPrep {
    param($State)
    if ($null -eq $State -or -not $State.Switched) { return }
    if ($State.OriginalBranch) {
        & git -C $RepoRoot switch $State.OriginalBranch *> $null
    } else {
        & git -C $RepoRoot switch --detach $State.OriginalHead *> $null
    }
    if ($State.CreatedLocal) {
        & git -C $RepoRoot branch -D $State.ReleaseBranch *> $null
    } elseif ($State.ExistingLocalOldSha) {
        & git -C $RepoRoot branch -f $State.ReleaseBranch $State.ExistingLocalOldSha *> $null
    }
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

$releaseBranch = $newVersion
$currentBranch = ''
$originalHead = ''

Write-Host ''
Write-Host 'FitSense Mobile - version bump'
Write-Host "  Jenis        : $partLabel"
Write-Host "  Sebelum      : $oldFull"
Write-Host "  Sesudah      : $newFull"
Write-Host "  Branch rilis : $releaseBranch"
Write-Host "  Tag Git      : $tag"
Write-Host "  Riwayat      : $Message"
if ($DryRun) {
    Write-Host '  Mode         : DryRun (tidak menulis file, tidak test, tidak git)'
}
Write-Host ''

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
    $originalHead = (& git -C $RepoRoot rev-parse HEAD 2>$null | Out-String).Trim()

    if (-not $DryRun -and -not $NoCommit -and -not $NoTag -and -not $NoPush) {
        $remoteTag = & git -C $RepoRoot ls-remote --tags origin "refs/tags/$tag" 2>$null
        if ($LASTEXITCODE -eq 0 -and $remoteTag) {
            throw "Tag Git $tag sudah ada di origin. Naikkan versi atau hapus tag remote terlebih dahulu."
        }
    }
}

if (-not $DryRun) {
    Write-Host 'Memeriksa konsistensi versioning saat ini...'
    Invoke-VersionVerify
}

$branchPrep = $null
if ($isGit -and -not $DryRun -and -not $NoCommit) {
    $branchPrep = Initialize-ReleaseBranch -CurrentBranch $currentBranch -OriginalHead $originalHead
} else {
    if ($isGit -and $currentBranch) {
        Write-Host "  Branch rilis : $releaseBranch (belum dipindah/dibuat; branch aktif '$currentBranch')"
    } else {
        Write-Host "  Branch rilis : $releaseBranch (belum dipindah/dibuat)"
    }
}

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
$versionData.branch = $releaseBranch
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
$versionMd = Set-Regex $versionMd '(?m)^\| Branch \| `[^`\r\n]+` \|' ('| Branch | `' + $releaseBranch + '` |') 'Branch di VERSION.md'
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
        Write-Warning 'Test gagal; mengembalikan perubahan file dan branch yang dibuat script...'
        if ($isGit) {
            $paths = $script:ModifiedFiles.ToArray()
            & git -C $RepoRoot checkout -- $paths | Out-Null
            Undo-ReleaseBranchPrep $branchPrep
        } else {
            Write-Warning 'Bukan repo Git; file yang sudah diubah tidak dikembalikan otomatis.'
        }
        throw
    } finally {
        Pop-Location
    }
}

# ---------------------------------------------------------------------------
# 12. Commit di branch rilis, tag, verifikasi, push branch, push tag
# ---------------------------------------------------------------------------

if ($isGit -and -not $NoCommit) {
    $paths = $script:ModifiedFiles.ToArray()
    $committed = $false
    $tagCreated = $false
    try {
        & git -C $RepoRoot add -- $paths
        if ($LASTEXITCODE -ne 0) {
            throw 'git add gagal.'
        }

        $commitMessage = "chore(release): $newFull ($partLabel)"
        & git -C $RepoRoot commit -m $commitMessage
        if ($LASTEXITCODE -ne 0) {
            throw 'git commit gagal.'
        }
        $committed = $true

        if (-not $NoTag) {
            & git -C $RepoRoot tag -a $tag -m "Release $newFull"
            if ($LASTEXITCODE -ne 0) {
                throw "git tag $tag gagal."
            }
            $tagCreated = $true
        }

        Write-Host ''
        Write-Host 'Memverifikasi versi, branch rilis, dan tag...'
        if ($tagCreated) {
            Invoke-VersionVerify -ExpectedTag $tag
        } else {
            Invoke-VersionVerify
        }
    } catch {
        Write-Warning 'Tahap commit/tag/verifikasi gagal; mengembalikan commit, tag, file, dan branch...'
        if ($tagCreated) {
            & git -C $RepoRoot tag -d $tag | Out-Null
        }
        if ($committed) {
            & git -C $RepoRoot reset --hard $branchPrep.OriginalHead | Out-Null
        } else {
            & git -C $RepoRoot checkout -- $paths | Out-Null
        }
        Undo-ReleaseBranchPrep $branchPrep
        throw
    }

    if (-not $NoPush) {
        & git -C $RepoRoot push -u origin $releaseBranch
        if ($LASTEXITCODE -ne 0) {
            throw "git push branch $releaseBranch gagal. Commit dan tag lokal sudah dibuat; jalankan 'git push -u origin $releaseBranch' lalu 'git push origin $tag' manual dari $RepoRoot."
        }
        if ($tagCreated) {
            & git -C $RepoRoot push origin $tag
            if ($LASTEXITCODE -ne 0) {
                throw "git push tag $tag gagal. Commit sudah ter-push; jalankan 'git push origin $tag' manual dari $RepoRoot."
            }
        }
    } else {
        Write-Host "NoPush: branch '$releaseBranch' dan tag '$tag' hanya dibuat lokal."
        Write-Host "  Push manual: git push -u origin $releaseBranch && git push origin $tag"
    }
} elseif (-not $isGit) {
    Write-Warning 'Bukan repo Git; pindah/buat branch, commit, push, dan tag dilewati.'
} elseif ($NoCommit) {
    Write-Host 'NoCommit: perubahan file tidak dipindah/dibuat branch-nya, tidak di-commit/di-push/di-tag.'
}

Write-Host ''
Write-Host "Selesai: $oldFull -> $newFull (branch rilis $releaseBranch, tag $tag)"
Write-Host 'File yang diperbarui:'
foreach ($f in $script:ModifiedFiles) {
    Write-Host "  - $f"
}
