# HermesClaw3D Uninstaller — Windows
# Run: irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/uninstall.ps1 | iex

$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "HermesClaw3D Uninstaller"

$CLAW3D_DIR   = "$env:USERPROFILE\Claw3D"
$SCRIPTS_DIR  = "$env:USERPROFILE\AppData\Local\hermes\claw3d"
$HISTORY_FILE = "$env:USERPROFILE\AppData\Local\hermes\claw3d-history.json"
$STUDIO_DIR   = "$env:USERPROFILE\.openclaw\claw3d"
$API_KEY      = "hmrs...$RED    = "Red"
$GREEN  = "Green"
$YELLOW = "Yellow"
$CYAN   = "Cyan"
$GRAY   = "DarkGray"

function Log($msg, $color = "White") { Write-Host $msg -ForegroundColor $color }

Log ""
Log "  ╔══════════════════════════════════════════╗" -F $CYAN
Log "  ║   HermesClaw3D Uninstaller              ║" -F $CYAN
Log "  ╚══════════════════════════════════════════╝" -F $CYAN
Log ""

$removed = 0

# ── 1. Stop running services ─────────────────────────────
Log "[1/5] Stopping Claw3D services..."

foreach ($port in @(18789, 3000)) {
    $pids = netstat -ano 2>$null | Select-String ":$port .*LISTENING" | ForEach-Object { ($_ -split '\s+')[-1] } | Select-Object -Unique
    foreach ($id in $pids) {
        $proc = Get-Process -Id $id -ErrorAction SilentlyContinue
        if ($proc) {
            Log "  Stopping $($proc.ProcessName) (PID $id)..." -F $GRAY
            taskkill /PID $id /T /F 2>$null | Out-Null
        }
    }
}
Log "  Done." -F $GREEN

# Close Claw3D browser windows
Add-Type -Name W32 -Namespace C3D -MemberDefinition @'
[DllImport("user32.dll")]public static extern bool EnumWindows(EnumWindowsProc e,IntPtr l);
[DllImport("user32.dll")]public static extern int GetWindowText(IntPtr h,System.Text.StringBuilder s,int n);
[DllImport("user32.dll")]public static extern int GetWindowTextLength(IntPtr h);
[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
public delegate bool EnumWindowsProc(IntPtr h,IntPtr l);
'@
$cb={param($h,$l)if([C3D.W32]::IsWindowVisible($h)){$n=[C3D.W32]::GetWindowTextLength($h);if($n -gt 0){$s=New-Object System.Text.StringBuilder($n+1);[C3D.W32]::GetWindowText($h,$s,$n+1)|Out-Null;if($s.ToString() -match '^Claw3D\b'){[C3D.W32]::PostMessage($h,0x0010,0,0)|Out-Null}}};return $true}
[C3D.W32]::EnumWindows([C3D.W32+EnumWindowsProc]$cb,[IntPtr]::Zero)|Out-Null

# ── 2. Remove Claw3D repo ────────────────────────────────
Log "[2/5] Removing Claw3D..."
if (Test-Path $CLAW3D_DIR) {
    Remove-Item -Recurse -Force $CLAW3D_DIR
    Log "  Removed $CLAW3D_DIR" -F $GRAY
    $removed++
} else {
    Log "  Not found." -F $GRAY
}

# ── 3. Remove Claw3D state ───────────────────────────────
Log "[3/5] Removing Claw3D state..."
$stateFiles = @($HISTORY_FILE, $STUDIO_DIR)
foreach ($f in $stateFiles) {
    if (Test-Path $f) {
        Remove-Item -Recurse -Force $f -ErrorAction SilentlyContinue
        Log "  Removed $f" -F $GRAY
    }
}

# ── 4. Remove scripts & shortcuts ────────────────────────
Log "[4/5] Removing scripts and desktop shortcuts..."
if (Test-Path $SCRIPTS_DIR) { Remove-Item -Recurse -Force $SCRIPTS_DIR; Log "  Removed $SCRIPTS_DIR" -F $GRAY }

$shortcuts = @(
    "$env:USERPROFILE\Desktop\Claw3D-Launcher.lnk",
    "$env:USERPROFILE\Desktop\Claw3D-Stop.lnk"
)
foreach ($s in $shortcuts) {
    if (Test-Path $s) { Remove-Item -Force $s; Log "  Removed $s" -F $GRAY }
}

# ── 5. Ask about API Server ──────────────────────────────
Log "[5/5] Hermes API Server..."
Log ""
$answer = Read-Host "  Disable Hermes API Server? (y/N)"
if ($answer -eq 'y' -or $answer -eq 'Y') {
    $envFile = "$env:USERPROFILE\AppData\Local\hermes\.env"
    if (Test-Path $envFile) {
        $content = Get-Content $envFile
        $content = $content -replace 'API_SERVER_ENABLED=true', 'API_SERVER_ENABLED=false'
        $content | Set-Content $envFile
        Log "  API Server disabled." -F $GRAY
    }
}

Log ""
Log "  ══════════════════════════════════════════" -F $GREEN
Log "    HermesClaw3D uninstalled." -F $GREEN
Log "    Hermes Desktop untouched." -F $GREEN
Log "  ══════════════════════════════════════════" -F $GREEN
Log ""
Read-Host "  Press Enter to exit"
