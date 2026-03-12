# download-from-openclaw.ps1
# One-click file downloader from OpenClaw container

$VPS = "root@31.220.20.111"
$SSH_KEY = "C:\Users\xsing\.ssh\openclaw_key"
$CONTAINER = "openclaw-openclaw-gateway-1"
$WORKSPACE = "/home/node/.openclaw/workspace"
$DOWNLOADS = "C:\Users\xsing\Downloads"

# Step 1 - List files in workspace
Write-Host ""
Write-Host "Fetching file list from OpenClaw workspace..." -ForegroundColor Cyan
$files = ssh -i $SSH_KEY $VPS "docker exec $CONTAINER ls $WORKSPACE"
Write-Host ""
Write-Host "Files available:" -ForegroundColor Green
Write-Host $files
Write-Host ""

# Step 2 - Ask which file to download
$filename = Read-Host "Enter filename to download (e.g. gtm-engineers-stack-ebook.pdf)"

# Step 3 - Copy from container to VPS host
Write-Host "Copying from container to VPS..." -ForegroundColor Yellow
ssh -i $SSH_KEY $VPS "docker cp ${CONTAINER}:${WORKSPACE}/${filename} /root/${filename}"

# Step 4 - Download from VPS to local machine
Write-Host "Downloading to your computer..." -ForegroundColor Yellow
scp -i $SSH_KEY "${VPS}:/root/${filename}" "${DOWNLOADS}\${filename}"

Write-Host ""
Write-Host "Done! File saved to: $DOWNLOADS\$filename" -ForegroundColor Green
Write-Host "Opening Downloads folder..." -ForegroundColor Cyan
Start-Process explorer.exe $DOWNLOADS
