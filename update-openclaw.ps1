# update-openclaw.ps1
# Run this from PowerShell to manage your OpenClaw deployment

$VPS = "root@31.220.20.111"
$LOCAL_CONFIG = "C:\Users\xsing\Projects\openclaw-deploy\openclaw.json"

function Show-Menu {
    Write-Host ""
    Write-Host "OpenClaw Manager" -ForegroundColor Cyan
    Write-Host "================" -ForegroundColor Cyan
    Write-Host "1. Update OpenClaw to latest version"
    Write-Host "2. Download config for editing"
    Write-Host "3. Upload config and restart"
    Write-Host "4. Restart gateway"
    Write-Host "5. View live logs"
    Write-Host "6. Check status"
    Write-Host "Q. Quit"
    Write-Host ""
}

do {
    Show-Menu
    $choice = Read-Host "Choose an option"

    switch ($choice) {
        "1" {
            Write-Host "Updating OpenClaw..." -ForegroundColor Yellow
            ssh $VPS "cd /opt/openclaw && docker compose pull && docker compose restart openclaw-gateway"
            Write-Host "Done." -ForegroundColor Green
        }
        "2" {
            Write-Host "Downloading config..." -ForegroundColor Yellow
            scp "${VPS}:/root/.openclaw/openclaw.json" $LOCAL_CONFIG
            Write-Host "Saved to $LOCAL_CONFIG" -ForegroundColor Green
            Write-Host "Open it in VS Code, edit, then choose option 3 to upload." -ForegroundColor Cyan
        }
        "3" {
            Write-Host "Uploading config..." -ForegroundColor Yellow
            scp $LOCAL_CONFIG "${VPS}:/root/.openclaw/openclaw.json"
            Write-Host "Restarting gateway..." -ForegroundColor Yellow
            ssh $VPS "cd /opt/openclaw && docker compose restart openclaw-gateway"
            Write-Host "Done." -ForegroundColor Green
        }
        "4" {
            Write-Host "Restarting gateway..." -ForegroundColor Yellow
            ssh $VPS "cd /opt/openclaw && docker compose restart openclaw-gateway"
            Write-Host "Done." -ForegroundColor Green
        }
        "5" {
            Write-Host "Streaming logs (Ctrl+C to stop)..." -ForegroundColor Yellow
            ssh $VPS "cd /opt/openclaw && docker compose logs -f openclaw-gateway"
        }
        "6" {
            ssh $VPS "cd /opt/openclaw && docker compose ps && tailscale serve status"
        }
        "Q" { break }
        "q" { break }
        default { Write-Host "Invalid option" -ForegroundColor Red }
    }
} while ($choice -ne "Q" -and $choice -ne "q")
