# Fix Cursor login: browser succeeds but app stays on Log In screen
# Run in PowerShell: Right-click -> Run with PowerShell, or:
#   powershell -ExecutionPolicy Bypass -File fix-cursor-login.ps1

$ErrorActionPreference = "Stop"

$settingsDir = Join-Path $env:APPDATA "Cursor\User"
$settingsPath = Join-Path $settingsDir "settings.json"

Write-Host "=== Cursor Login Fix ===" -ForegroundColor Cyan
Write-Host ""

# 1. Check Cursor is installed
$cursorExe = Join-Path $env:LOCALAPPDATA "Programs\cursor\Cursor.exe"
if (-not (Test-Path $cursorExe)) {
    Write-Host "[WARN] Cursor not found at: $cursorExe" -ForegroundColor Yellow
    Write-Host "       Install from https://cursor.com/download" -ForegroundColor Yellow
} else {
    Write-Host "[OK] Cursor found: $cursorExe" -ForegroundColor Green
}

# 2. Close Cursor if running
$cursorProcs = Get-Process -Name "Cursor" -ErrorAction SilentlyContinue
if ($cursorProcs) {
    Write-Host "[INFO] Closing Cursor..." -ForegroundColor Yellow
    $cursorProcs | Stop-Process -Force
    Start-Sleep -Seconds 2
}

# 3. Create User folder if missing
if (-not (Test-Path $settingsDir)) {
    New-Item -ItemType Directory -Path $settingsDir -Force | Out-Null
    Write-Host "[OK] Created: $settingsDir" -ForegroundColor Green
}

# 4. Update settings.json
$fixes = @{
    "http.proxySupport"           = "on"
    "cursor.general.disableHttp2" = $true
}

$settings = @{}
if (Test-Path $settingsPath) {
    try {
        $raw = Get-Content $settingsPath -Raw -Encoding UTF8
        if ($raw.Trim()) {
            $settings = $raw | ConvertFrom-Json -AsHashtable
        }
    } catch {
        Write-Host "[WARN] settings.json invalid, will overwrite with fixes" -ForegroundColor Yellow
        $settings = @{}
    }
}

foreach ($key in $fixes.Keys) {
    $settings[$key] = $fixes[$key]
}

$json = ($settings | ConvertTo-Json -Depth 10)
[System.IO.File]::WriteAllText($settingsPath, $json, [System.Text.UTF8Encoding]::new($false))
Write-Host "[OK] Updated: $settingsPath" -ForegroundColor Green
Write-Host "     - http.proxySupport = on" -ForegroundColor Gray
Write-Host "     - cursor.general.disableHttp2 = true" -ForegroundColor Gray

# 5. Quick network check
Write-Host ""
Write-Host "=== Network check ===" -ForegroundColor Cyan
try {
    $tcp = Test-NetConnection -ComputerName "api2.cursor.sh" -Port 443 -WarningAction SilentlyContinue
    if ($tcp.TcpTestSucceeded) {
        Write-Host "[OK] api2.cursor.sh:443 reachable" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] Cannot reach api2.cursor.sh:443" -ForegroundColor Red
        Write-Host "       Check VPN, firewall, or try another network" -ForegroundColor Yellow
    }
} catch {
    Write-Host "[WARN] Network test failed: $_" -ForegroundColor Yellow
}

# 6. Check cursor:// protocol
Write-Host ""
Write-Host "=== Protocol check ===" -ForegroundColor Cyan
$regPath = "HKCU:\Software\Classes\cursor"
if (Test-Path $regPath) {
    Write-Host "[OK] cursor:// protocol registered" -ForegroundColor Green
} else {
    Write-Host "[WARN] cursor:// not registered" -ForegroundColor Yellow
    Write-Host "       Run Cursor once as Administrator, then try login again" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Done ===" -ForegroundColor Cyan
Write-Host "1. Start Cursor" -ForegroundColor White
Write-Host "2. Click Log In (do NOT open login page manually in browser)" -ForegroundColor White
Write-Host "3. Complete login in browser, click Open Cursor if prompted" -ForegroundColor White
Write-Host ""
Write-Host "If still stuck: email hi@cursor.com with logs from %APPDATA%\Cursor\logs" -ForegroundColor Gray
