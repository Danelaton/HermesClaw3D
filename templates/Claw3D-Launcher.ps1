$ErrorActionPreference = "Continue"
$Host.UI.RawUI.WindowTitle = "Claw3D Launcher"

$apiUrl="http://127.0.0.1:8642/health"; $adapterUrl="http://127.0.0.1:18789"; $uiUrl="http://localhost:3000"
$claw3dDir="C:\Users\User\Claw3D"
$settingsPath="$env:USERPROFILE\.openclaw\claw3d\settings.json"

function Test-Url($url,$t=3){try{$r=Invoke-WebRequest -Uri $url -TimeoutSec $t -UseBasicParsing;return $r.StatusCode}catch{return 0}}
function Kill-Port($p){netstat -ano 2>$null|Select-String ":$p .*LISTENING"|%{($_-split'\s+')[-1]}|Select-Object -Unique|%{taskkill /PID $_ /T /F 2>$null|Out-Null}}
function Wait-Url($url,$s,$c=@(200,307)){$d=(Get-Date).AddSeconds($s);while((Get-Date)-lt$d){$x=Test-Url $url 1;if($x -in $c){return $true};Start-Sleep -Milliseconds 500};return $false}

Write-Host ""; Write-Host "  ======================================" -F Cyan
Write-Host "       Claw3D Office Launcher" -F Cyan
Write-Host "  ======================================" -F Cyan; Write-Host ""

# 1. API
Write-Host "[1/4] Hermes API " -NoNewline
if((Test-Url $apiUrl 5)-eq200){Write-Host "OK" -F Green}else{
Write-Host "DOWN, restarting..." -NoNewline -F Yellow;hermes gateway restart 2>$null|Out-Null
if(Wait-Url $apiUrl 25){Write-Host "OK" -F Green}else{Write-Host "FAILED" -F Red;Read-Host "Enter";return}}

# 2. Settings repair
Write-Host "[2/4] Studio    " -NoNewline
$repaired=$false
if(Test-Path $settingsPath){try{$s=Get-Content $settingsPath -Raw|ConvertFrom-Json -Depth 20
if(-not$s.gateway.url){$s.gateway|Add-Member -Name url -Value "ws://localhost:18789" -Force;$repaired=$true}
if($s.gateway.adapterType -ne"hermes"){$s.gateway.adapterType="hermes";$repaired=$true}
$aid=$s.activeFloorId;$fl=$s.officeFloors
if($aid -and $fl.$aid){$f=$fl.$aid;if(-not$f.gatewayUrl -or$f.status -eq"disconnected"){$f.gatewayUrl="ws://localhost:18789";$f.status="connecting";$f.lastErrorCode=$null;$f.lastErrorMessage=$null;$repaired=$true}}
$s.gateway.lastKnownGood=[PSCustomObject]@{url="ws://localhost:18789";token="";adapterType="hermes"}
if($repaired){$s|ConvertTo-Json -Depth 20|Set-Content $settingsPath -Encoding UTF8}}catch{}}
if($repaired){Write-Host "REPAIRED" -F Yellow}else{Write-Host "OK" -F Green}

# 3. Adapter
Write-Host "[3/4] Adapter   " -NoNewline
if((Test-Url $adapterUrl 2)-eq200){Write-Host "OK" -F Green}else{
Kill-Port 18789;Start-Sleep -Milliseconds 300;Write-Host "starting..." -NoNewline -F Yellow
Start-Process -FilePath cmd -ArgumentList "/c","npm run hermes-adapter" -WorkingDirectory $claw3dDir -WindowStyle Hidden
if(Wait-Url $adapterUrl 15){Write-Host "OK" -F Green}else{Write-Host "FAILED" -F Red;Read-Host "Enter";return}}

# 4. UI
Write-Host "[4/4] Claw3D UI " -NoNewline
if((Test-Url $uiUrl 2)-in@(200,307)){Write-Host "OK" -F Green}else{
Kill-Port 3000;Start-Sleep -Milliseconds 300;Write-Host "starting (~15s)..." -NoNewline -F Yellow
Start-Process -FilePath cmd -ArgumentList "/c","npm run dev" -WorkingDirectory $claw3dDir -WindowStyle Hidden
if(Wait-Url $uiUrl 60 @(200,307)){Write-Host "OK" -F Green}else{Write-Host "FAILED" -F Red;Read-Host "Enter";return}}

# Done
Write-Host ""; Write-Host "  Opening office..." -F Cyan
$b="msedge";try{$p=(Get-ItemProperty "HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\http\UserChoice").ProgId;if($p -match"Chrome"){$b="chrome"}}catch{}
if($b -eq"chrome"){$bp=Start-Process chrome -ArgumentList "--new-window","http://localhost:3000" -PassThru}else{$bp=Start-Process msedge -ArgumentList "--new-window","http://localhost:3000" -PassThru}
Start-Sleep 2
$l=netstat -ano 2>$null|Select-String ":3000 .*LISTENING"|%{($_-split'\s+')[-1]}
$c=netstat -ano 2>$null|Select-String ":3000 .*ESTABLISHED"|%{($_-split'\s+')[-1]}
$bpid=$c|Where-Object{$_ -notin$l}|Select-Object -First 1
if($bpid){$bpid|Out-File "$env:TEMP\claw3d-active.flag" -Encoding ASCII}
Write-Host "  Welcome!" -F Green; Write-Host ""
Read-Host "  Presiona Enter para cerrar"
