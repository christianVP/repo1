param(
    [string]$ConfigPath = "$PSScriptRoot\url-activity-config.json",
    [switch]$ShowConsoleOutput
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -Path $ConfigPath)) {
    throw "Konfigurationsfil ikke fundet: $ConfigPath"
}

$config = Get-Content -Path $ConfigPath -Raw | ConvertFrom-Json

if (-not $config.Urls -or $config.Urls.Count -eq 0) {
    throw 'Konfigurationen skal indeholde mindst én URL i "Urls".'
}

if ($config.MinDelaySeconds -lt 1 -or $config.MaxDelaySeconds -lt $config.MinDelaySeconds) {
    throw 'Ugyldig delay-konfiguration. Sørg for at MaxDelaySeconds >= MinDelaySeconds >= 1.'
}

$script:logFile = $config.LogFile
if ([string]::IsNullOrWhiteSpace($script:logFile)) {
    $script:logFile = Join-Path $PSScriptRoot 'activity.log'
}

try {
    $logDir = Split-Path -Path $script:logFile -Parent
    if (-not [string]::IsNullOrWhiteSpace($logDir) -and -not (Test-Path -Path $logDir)) {
        New-Item -Path $logDir -ItemType Directory -Force | Out-Null
    }

    if (-not (Test-Path -Path $script:logFile)) {
        New-Item -Path $script:logFile -ItemType File -Force | Out-Null
    }
}
catch {
    $fallbackPath = Join-Path $PSScriptRoot 'activity.log'
    $script:logFile = $fallbackPath
    if (-not (Test-Path -Path $script:logFile)) {
        New-Item -Path $script:logFile -ItemType File -Force | Out-Null
    }
}

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $line = "$timestamp | $Message"
    $line | Out-File -FilePath $script:logFile -Append -Encoding utf8

    if ($ShowConsoleOutput) {
        Write-Host $line
    }
}

Write-Log "Starter URL-aktivitetssimulator med config: $ConfigPath"
Write-Log "Logfil: $script:logFile"

while ($true) {
    $selectedUrl = Get-Random -InputObject $config.Urls
    $delay = Get-Random -Minimum $config.MinDelaySeconds -Maximum ($config.MaxDelaySeconds + 1)

    $headers = @{}
    if ($config.UserAgents -and $config.UserAgents.Count -gt 0) {
        $headers['User-Agent'] = Get-Random -InputObject $config.UserAgents
    }

    try {
        $response = Invoke-WebRequest -Uri $selectedUrl -Headers $headers -TimeoutSec $config.RequestTimeoutSeconds -UseBasicParsing
        Write-Log "OK | URL=$selectedUrl | Status=$($response.StatusCode) | NextDelay=${delay}s"
    }
    catch {
        Write-Log "ERROR | URL=$selectedUrl | Message=$($_.Exception.Message) | NextDelay=${delay}s"
    }

    Start-Sleep -Seconds $delay
}
