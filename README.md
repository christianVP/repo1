# URL Activity Simulator (Windows)

This repository contains a PowerShell setup that simulates user activity by randomly accessing a list of URLs.

## Files

- `simulate-url-activity.ps1`: runs in a loop, picks a random URL, sends a request, and waits for a random delay.
- `url-activity-config.json`: configuration for URLs, delays, timeout, log file, and user agents.
- `install-startup-task.ps1`: creates a Scheduled Task so the script starts automatically at machine startup and runs in the background.
- `get-url-activity-status.ps1`: shows task status, last run result, log file path, and latest log lines.

## Usage

1. Update `url-activity-config.json`:
   - `Urls`: URLs to visit.
   - `MinDelaySeconds` and `MaxDelaySeconds`: random interval between requests.
   - `RequestTimeoutSeconds`: timeout per request.
   - `LogFile`: where logs are written.
2. Open PowerShell as Administrator.
3. Install/update the startup task:

   ```powershell
   .\install-startup-task.ps1
   ```

4. (Optional) Start the task immediately:

   ```powershell
   Start-ScheduledTask -TaskName "UrlActivitySimulator"
   ```

5. Check status/log output:

   ```powershell
   .\get-url-activity-status.ps1
   ```

For live console output during foreground testing:

```powershell
.\simulate-url-activity.ps1 -ShowConsoleOutput
```

## If you cannot find the log file

Run the status script first:

```powershell
.\get-url-activity-status.ps1
```

It shows the exact log path and whether the task has actually run.

Tips:
- With default config, the log is written to: `C:\ProgramData\UrlActivitySimulator\activity.log`
- On startup, the script logs which file path it is using.
- If the configured log path cannot be created/written, the script falls back to `activity.log` in the script directory.

If `Last code` is `2147942667` (0x8007010B), it usually means an invalid working directory.
Reinstall the task from the script directory so `WorkingDirectory` is set correctly:

```powershell
cd C:\Path\To\UserActivity
.\install-startup-task.ps1
Start-ScheduledTask -TaskName "UrlActivitySimulator"
.\get-url-activity-status.ps1
```

## Stop/remove the task

```powershell
Stop-ScheduledTask -TaskName "UrlActivitySimulator"
Unregister-ScheduledTask -TaskName "UrlActivitySimulator" -Confirm:$false
```

## Logging

The script logs status to `LogFile` (or fallback file), for example:

- `OK | URL=... | Status=200 | NextDelay=...s`
- `ERROR | URL=... | Message=... | NextDelay=...s`

## Notes

This solution simulates activity via HTTP requests (not visible browser interaction). If you need real browser automation with clicks/scrolling, extend it with a browser engine (for example Playwright/Selenium).
