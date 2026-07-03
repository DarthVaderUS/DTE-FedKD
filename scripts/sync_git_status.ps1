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
git branch --show-current 2>/dev/null || true
git rev-parse --short HEAD 2>/dev/null || true
git status --short --branch 2>&1 || true
git remote -v 2>&1 || true
"@
    powershell -NoProfile -ExecutionPolicy Bypass -File $Bridge $remoteCommand
}

Show-LocalStatus
Show-RemoteStatus
