# Cursor login fix (Windows)

If browser login shows "All set!" but the app stays on Log In:

## Quick fix

1. Download `fix-cursor-login.ps1` from this folder.
2. Right-click → **Run with PowerShell** (or open PowerShell and run):

```powershell
powershell -ExecutionPolicy Bypass -File fix-cursor-login.ps1
```

3. Start Cursor and sign in again.

The script sets `http.proxySupport` to `on` and `cursor.general.disableHttp2` to `true` in `%APPDATA%\Cursor\User\settings.json`.
