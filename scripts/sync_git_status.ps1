param(
    [string]$RemoteProject = "/share/home/tjfbb/data/chenzhiyu/DTE-FedKD",
    [string]$Bridge = "C:\Users\35801\scripts\dscp_home.ps1"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
$OutputEncoding = [System.Text.UTF8Encoding]::new()

function Show-LocalStatus {
    Write-Host "LOCAL"
    git rev-parse --show-toplevel
    if (git remote get-url origin 2>$null) {
        git fetch --prune origin
    }
    git branch --show-current
    git rev-parse --short HEAD
    git status --short --branch
    git remote -v
}

function Show-RemoteStatus {
    Write-Host "REMOTE"
    $remoteCommand = @"
cd '$RemoteProject' || exit 2
pwd
if git remote get-url origin >/dev/null 2>&1; then
  git fetch --prune origin
fi
git branch --show-current 2>/dev/null || true
git rev-parse --short HEAD 2>/dev/null || true
git status --short --branch 2>&1 || true
git remote -v 2>&1 || true
"@
    powershell -NoProfile -ExecutionPolicy Bypass -File $Bridge $remoteCommand
}

Show-LocalStatus
Show-RemoteStatus
