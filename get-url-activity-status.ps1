param(
    [string]$TaskName = 'UrlActivitySimulator',
    [string]$ConfigPath = "$PSScriptRoot\url-activity-config.json",
    [int]$TailLines = 20
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -Path $ConfigPath)) {
    throw "Konfigurationsfil ikke fundet: $ConfigPath"
}

$config = Get-Content -Path $ConfigPath -Raw | ConvertFrom-Json
$logFile = $config.LogFile
if ([string]::IsNullOrWhiteSpace($logFile)) {
    $logFile = Join-Path $PSScriptRoot 'activity.log'
}

function Get-TaskResultHint {
    param([int]$Code)

    switch ($Code) {
        0 { return 'Success' }
        267 { return 'The directory name is invalid (0x8007010B)' }
        2147942667 { return 'The directory name is invalid (0x8007010B)' }
        default { return 'No built-in hint for this code' }
    }
}

Write-Host "Task name : $TaskName"
try {
    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction Stop
    $taskInfo = Get-ScheduledTaskInfo -TaskName $TaskName -ErrorAction Stop
    $hint = Get-TaskResultHint -Code $taskInfo.LastTaskResult
    Write-Host "Task state: $($task.State)"
    Write-Host "Last run  : $($taskInfo.LastRunTime)"
    Write-Host "Last code : $($taskInfo.LastTaskResult)"
    Write-Host "Hint      : $hint"
}
catch {
    Write-Host "Task state: Ikke fundet ($TaskName)"
}

Write-Host "Log file  : $logFile"
if (Test-Path -Path $logFile) {
    Write-Host "Log exists: Ja"
    Write-Host "--- Seneste loglinjer ---"
    Get-Content -Path $logFile -Tail $TailLines
}
else {
    Write-Host "Log exists: Nej"
}
