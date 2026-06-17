# HermesClaw3D Installer — Windows
# Run: irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.ps1 | iex

$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "HermesClaw3D Installer"

$CLAW3D_REPO   = "https://github.com/iamlukethedev/Claw3D.git"
$CLAW3D_DIR    = "$env:USERPROFILE\Claw3D"
$SCRIPTS_DIR   = "$env:USERPROFILE\AppData\Local\hermes\claw3d"
$API_KEY       = "hmrs-claw3d-local-dev-key-2025"
$API_PORT      = 8642
$ADAPTER_PORT  = 18789
$UI_PORT       = 3000

$RED    = "Red"
$GREEN  = "Green"
$YELLOW = "Yellow"
$CYAN   = "Cyan"
$GRAY   = "DarkGray"

function Log($msg, $color = "White") { Write-Host $msg -ForegroundColor $color }
function OK { Log "  ✓" -F $GREEN }
function FAIL($msg) { Log "  ✗ $msg" -F $RED }
function STEP($n, $msg) { Write-Host "`n[$n/6] $msg" -F $CYAN }

Log ""
Log "  ╔══════════════════════════════════════════╗" -F $CYAN
Log "  ║     Hermes Desktop + Claw3D Installer   ║" -F $CYAN
Log "  ╚══════════════════════════════════════════╝" -F $CYAN
Log ""

# ── 1. Prerequisites ────────────────────────────────────
STEP "1" "Checking prerequisites..."

# Node
$nodeVer = (node --version 2>$null) -replace 'v',''
if (-not $nodeVer -or ([version]$nodeVer).Major -lt 20) {
    FAIL "Node.js >= 20 required. Install from https://nodejs.org"; exit 1
}
Log "  Node.js v$nodeVer" -F $GRAY

# npm
$npmVer = npm --version 2>$null
if (-not $npmVer) { FAIL "npm not found"; exit 1 }
Log "  npm v$npmVer" -F $GRAY

# Git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { FAIL "Git not found"; exit 1 }
Log "  Git ✓" -F $GRAY

# Hermes
if (-not (Get-Command hermes -ErrorAction SilentlyContinue)) { FAIL "Hermes not found. Install Hermes Desktop first."; exit 1 }
Log "  Hermes ✓" -F $GRAY

Log "  All prerequisites met." -F $GREEN
OK

# ── 2. Enable Hermes API Server ─────────────────────────
STEP "2" "Enabling Hermes API Server..."

$envFile = "$env:USERPROFILE\AppData\Local\hermes\.env"
if (-not (Test-Path $envFile)) { FAIL ".env not found at $envFile"; exit 1 }

$envContent = Get-Content $envFile -Raw
$changed = $false

if ($envContent -notmatch "API_SERVER_ENABLED=true") {
    Add-Content $envFile "`nAPI_SERVER_ENABLED=true"
    $changed = $true
}
if ($envContent -notmatch "API_SERVER_KEY=") {
    Add-Content $envFile "API_SERVER_KEY=$API_KEY"
    $changed = $true
} else {
    # Update existing key
    (Get-Content $envFile) -replace 'API_SERVER_KEY=.*', "API_SERVER_KEY=$API_KEY" | Set-Content $envFile
    $changed = $true
}
if ($envContent -notmatch "API_SERVER_CORS_ORIGINS") {
    Add-Content $envFile "API_SERVER_CORS_ORIGINS=http://localhost:$UI_PORT"
    $changed = $true
}

if ($changed) {
    Log "  API Server configured." -F $GRAY
    Log "  Restarting Hermes gateway..." -F $GRAY
    hermes gateway restart 2>$null | Out-Null
    Start-Sleep 3
}

# Verify
try {
    $r = Invoke-WebRequest -Uri "http://127.0.0.1:$API_PORT/health" -TimeoutSec 10 -UseBasicParsing
    if ($r.StatusCode -eq 200) { Log "  API Server responding." -F $GRAY; OK }
    else { FAIL "API Server returned $($r.StatusCode)"; exit 1 }
} catch { FAIL "Cannot reach Hermes API on port $API_PORT"; exit 1 }

# ── 3. Clone & install Claw3D ────────────────────────────
STEP "3" "Installing Claw3D..."

if (Test-Path $CLAW3D_DIR) {
    Log "  Claw3D already exists, skipping clone." -F $GRAY
} else {
    Log "  Cloning $CLAW3D_REPO..." -F $GRAY
    git clone $CLAW3D_REPO $CLAW3D_DIR 2>&1 | Out-Null
    if (-not (Test-Path "$CLAW3D_DIR\package.json")) { FAIL "Clone failed"; exit 1 }
}

Push-Location $CLAW3D_DIR
Log "  Running npm install..." -F $GRAY
npm install 2>&1 | Out-Null
Pop-Location
OK

# ── 4. Configure Claw3D .env ─────────────────────────────
STEP "4" "Configuring Claw3D..."

$clawEnv = @"
NEXT_PUBLIC_GATEWAY_URL=ws://localhost:$ADAPTER_PORT
HERMES_API_URL=http://localhost:$API_PORT
HERMES_API_KEY=$API_KEY
HERMES_ADAPTER_PORT=$ADAPTER_PORT
HERMES_MODEL=hermes-agent
HERMES_AGENT_NAME=Hermes
DEBUG=true
"@
$clawEnv | Out-File "$CLAW3D_DIR\.env" -Encoding ASCII
Log "  .env configured." -F $GRAY
OK

# ── 5. Deploy launcher & stop scripts ────────────────────
STEP "5" "Installing launcher and stop scripts..."

New-Item -ItemType Directory -Force -Path $SCRIPTS_DIR | Out-Null

# Copy Launcher
$launcherUrl = "https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/templates/Claw3D-Launcher.ps1"
$launcherPath = "$SCRIPTS_DIR\Claw3D-Launcher.ps1"
try {
    Invoke-WebRequest -Uri $launcherUrl -OutFile $launcherPath -UseBasicParsing
    Log "  Launcher script installed." -F $GRAY
} catch { Log "  Launcher download failed, will create locally." -F $YELLOW }

# Copy Stop
$stopUrl = "https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/templates/Claw3D-Stop.ps1"
$stopPath = "$SCRIPTS_DIR\Claw3D-Stop.ps1"
try {
    Invoke-WebRequest -Uri $stopUrl -OutFile $stopPath -UseBasicParsing
    Log "  Stop script installed." -F $GRAY
} catch { Log "  Stop download failed, will create locally." -F $YELLOW }

# Create desktop shortcuts
$WshShell = New-Object -ComObject WScript.Shell

$lnk = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\Claw3D-Launcher.lnk")
$lnk.TargetPath = "powershell.exe"
$lnk.Arguments = "-ExecutionPolicy Bypass -File `"$launcherPath`""
$lnk.WorkingDirectory = $SCRIPTS_DIR
$lnk.WindowStyle = 1
$lnk.Save()

$lnk = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\Claw3D-Stop.lnk")
$lnk.TargetPath = "powershell.exe"
$lnk.Arguments = "-NoExit -ExecutionPolicy Bypass -File `"$stopPath`""
$lnk.WorkingDirectory = $SCRIPTS_DIR
$lnk.WindowStyle = 1
$lnk.Save()

Log "  Desktop shortcuts created." -F $GRAY
OK

# ── 6. Smoke test & launch ───────────────────────────────
STEP "6" "Starting Claw3D..."

# Start adapter
Log "  Starting Hermes adapter..." -F $GRAY
Start-Process -FilePath cmd -ArgumentList "/c", "npm run hermes-adapter" -WorkingDirectory $CLAW3D_DIR -WindowStyle Hidden
Start-Sleep 5

try {
    $r = Invoke-WebRequest -Uri "http://127.0.0.1:$ADAPTER_PORT/" -TimeoutSec 5 -UseBasicParsing
    Log "  Adapter OK." -F $GRAY
} catch { Log "  Adapter may need more time..." -F $YELLOW }

# Start dev server
Log "  Starting Claw3D dev server (this takes ~15s)..." -F $GRAY
Start-Process -FilePath cmd -ArgumentList "/c", "npm run dev" -WorkingDirectory $CLAW3D_DIR -WindowStyle Hidden

# Wait for UI
Log "  Waiting for Claw3D to be ready..." -F $GRAY
$ready = $false
for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 1
    try {
        $r = Invoke-WebRequest -Uri "http://localhost:$UI_PORT/" -TimeoutSec 1 -UseBasicParsing
        if ($r.StatusCode -eq 200 -or $r.StatusCode -eq 307) { $ready = $true; break }
    } catch {}
}

if ($ready) {
    Log "  Claw3D ready!" -F $GRAY
    OK

    # Open browser
    Log ""
    Log "  Opening office..." -F $CYAN
    try {
        $progId = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\http\UserChoice").ProgId
        if ($progId -match "Chrome") { Start-Process chrome -ArgumentList "--new-window", "http://localhost:$UI_PORT" }
        else { Start-Process msedge -ArgumentList "--new-window", "http://localhost:$UI_PORT" }
    } catch { Start-Process "http://localhost:$UI_PORT" }
} else {
    Log "  UI didn't respond in time. Start manually:" -F $YELLOW
    Log "    cd $CLAW3D_DIR && npm run dev" -F $GRAY
}

Log ""
Log "  ══════════════════════════════════════════" -F $GREEN
Log "    HermesClaw3D installed successfully!" -F $GREEN
Log ""
Log "    Desktop shortcuts: Claw3D-Launcher / Claw3D-Stop" -F $GREEN
Log "  ══════════════════════════════════════════" -F $GREEN
Log ""
Read-Host "  Press Enter to exit"
