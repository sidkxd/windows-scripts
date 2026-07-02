# Privilege check and escalation
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]"Administrator")) {
    Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}
Write-Host "Script to toggle Hyper-V feature in Windows"
# Get current value
$match = bcdedit /enum "{current}" | Select-String "hypervisorlaunchtype"
if ($match -match "Auto") { $current = "Auto" }
elseif ($match -match "Off") { $current = "Off" }
else { Write-Warning "Could not determine current hypervisorlaunchtype"; exit }
Write-Host "Current hypervisorlaunchtype: $current"

# Ask to switch
$switch = Read-Host "Switch value? (y/n)"
if ($switch -ne "y") {
    Write-Host "No changes made. Exiting."
    exit
}

# Toggle
if ($current -eq "Auto") {
    bcdedit /set hypervisorlaunchtype Off | Out-Null
    Write-Host "Changed to: Off"
}
else {
    bcdedit /set hypervisorlaunchtype Auto | Out-Null
    Write-Host "Changed to: Auto"
}

# Ask for restart
$restart = Read-Host "Restart now to apply changes? (y/n)"
if ($restart -eq "y") {
    for ($i = 5; $i -gt 0; $i--) {
        Write-Host "Restarting in $i seconds..."
        Start-Sleep -Seconds 1
    }
    Restart-Computer
}
else {
    Write-Warning "Manual restart required to reflect changes."
}