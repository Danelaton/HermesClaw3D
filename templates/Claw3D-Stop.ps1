$Host.UI.RawUI.WindowTitle = "Claw3D - Stop"
$ErrorActionPreference = "Continue"
$settingsPath = "$env:USERPROFILE\.openclaw\claw3d\settings.json"
$stopped = 0

Write-Host ""
Write-Host "  ======================================" -F Cyan
Write-Host "        Claw3D - Shutdown" -F Cyan
Write-Host "  ======================================" -F Cyan
Write-Host ""

# Adapter (:18789)
foreach ($id in (netstat -ano 2>$null | Select-String ":18789 .*LISTENING" | ForEach-Object { ($_ -split '\s+')[-1] } | Select-Object -Unique)) {
    $proc = Get-Process -Id $id -ErrorAction SilentlyContinue
    if ($proc) {
        Write-Host "  Adapter - $($proc.ProcessName) (PID $id)" -F Yellow
        taskkill /PID $id /T /F 2>$null | Out-Null
        $stopped++
    }
}

# Dev server (:3000)
foreach ($id in (netstat -ano 2>$null | Select-String ":3000 .*LISTENING" | ForEach-Object { ($_ -split '\s+')[-1] } | Select-Object -Unique)) {
    $proc = Get-Process -Id $id -ErrorAction SilentlyContinue
    if ($proc) {
        Write-Host "  Dev server - $($proc.ProcessName) (PID $id)" -F Yellow
        taskkill /PID $id /T /F 2>$null | Out-Null
        $stopped++
    }
}

# Floors
if (Test-Path $settingsPath) {
    try {
        $s = Get-Content $settingsPath -Raw | ConvertFrom-Json -Depth 20
        $changed = $false
        foreach ($key in $s.officeFloors.PSObject.Properties.Name) {
            if ($s.officeFloors.$key.status -in @("connected","connecting")) {
                $s.officeFloors.$key.status = "disconnected"
                $changed = $true
            }
        }
        if ($changed) { $s | ConvertTo-Json -Depth 20 | Set-Content $settingsPath -Encoding UTF8 }
    } catch { }
}

# Summary
Write-Host ""
if ($stopped -eq 0) {
    Write-Host "  Nothing to stop." -F DarkGray
} else {
    Write-Host "  Stopped $stopped component(s)." -F Green
}
Write-Host "  Hermes Desktop untouched." -F Green
Write-Host ""
Read-Host "  Presiona Enter para cerrar"

# Close browser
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
