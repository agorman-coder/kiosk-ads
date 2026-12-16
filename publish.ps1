<#
.SYNOPSIS
    Generates playlist.json (with SHA-256 hashes) from local .mp4 files and pushes to GitHub.
.EXAMPLE
    .\publish.ps1
    .\publish.ps1 -Rotation 270 -Muted $false
#>
param(
    [ValidateSet(0, 90, 180, 270)]
    [int]$Rotation = 270,
    [bool]$Muted = $true,
    [string]$Branch = "main",
    [switch]$NoPush
)

$ErrorActionPreference = "Stop"
Push-Location $PSScriptRoot
try {
    $mp4s = Get-ChildItem -File -Filter *.mp4 | Sort-Object Name
    foreach ($f in $mp4s) {
        $mb = [math]::Round($f.Length / 1MB, 1)
        if ($mb -ge 95) {
            throw "File '$($f.Name)' is $mb MB (GitHub rejects files >100 MB in git). Compress it or host as a GitHub Release asset."
        }
    }

    $items = @()
    foreach ($f in $mp4s) {
        $sha = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash.ToLower()
        $items += [ordered]@{
            title    = $f.BaseName
            url      = $f.Name
            filename = $f.Name
            sha256   = $sha
            enabled  = $true
        }
    }

    $manifest = [ordered]@{
        version  = (Get-Date -Format "yyyy-MM-dd-HHmmss")
        rotation = $Rotation
        muted    = $Muted
        items    = $items
    }

    $manifestPath = Join-Path $PSScriptRoot "playlist.json"
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($manifestPath, ($manifest | ConvertTo-Json -Depth 4) + "`n", $utf8NoBom)
    Write-Host "Updated playlist.json with $($items.Count) ad(s)." -ForegroundColor Green

    if (-not $NoPush) {
        git add -A
        $status = git status --porcelain
        if (-not $status) {
            Write-Host "No changes to push." -ForegroundColor Yellow
        } else {
            git commit -m "Update kiosk ads ($($manifest.version))"
            git push -u origin $Branch
            Write-Host "Pushed to GitHub ($Branch)! Kiosks will sync automatically." -ForegroundColor Cyan
        }
    }
} finally {
    Pop-Location
}
