param(
    [string]$TaskName = 'UrlActivitySimulator',
    [string]$ScriptPath = "$PSScriptRoot\simulate-url-activity.ps1",
    [string]$ConfigPath = "$PSScriptRoot\url-activity-config.json",
    [string]$WorkingDirectory = (Split-Path -Path "$PSScriptRoot\simulate-url-activity.ps1" -Parent)
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -Path $ScriptPath)) {
    throw "Script ikke fundet: $ScriptPath"
}

if (-not (Test-Path -Path $ConfigPath)) {
    throw "Konfiguration ikke fundet: $ConfigPath"
}

if (-not (Test-Path -Path $WorkingDirectory)) {
    throw "WorkingDirectory ikke fundet: $WorkingDirectory"
}

$escapedScriptPath = $ScriptPath.Replace('"', '""')
$escapedConfigPath = $ConfigPath.Replace('"', '""')

$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"$escapedScriptPath\" -ConfigPath \"$escapedConfigPath\"" -WorkingDirectory $WorkingDirectory

$trigger = New-ScheduledTaskTrigger -AtStartup
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -RunLevel Highest -LogonType ServiceAccount
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
Write-Host "Scheduled Task '$TaskName' oprettet/opdateret."
Write-Host "Den starter automatisk ved opstart og kører i baggrunden som SYSTEM."
Write-Host "WorkingDirectory: $WorkingDirectory"
