<#
Alert Triage Shift: events for WKS01. Lab VM only.
  .\Run-Shift-WKS01.ps1 -Part 1      writes the change calendar, a mistyped logon, and an approved new account
  .\Run-Shift-WKS01.ps1 -Part 2      a burst of failed SSH logins aimed at WATCHTOWER
  .\Run-Shift-WKS01.ps1 -Cleanup     removes the account Part 1 created
Run in an ELEVATED PowerShell. Read this script first; it is short.
#>
param(
  [ValidateSet(1,2)][int]$Part,
  [switch]$Cleanup
)

if ($env:COMPUTERNAME -ne 'WKS01') {
  Write-Error "This script only runs on the lab VM named WKS01 (this one is '$env:COMPUTERNAME'). Stopping."; exit 1
}
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Write-Error "Run this in an elevated (Administrator) PowerShell. Stopping."; exit 1
}

$Account = 'ivy.contractor'
$Target  = '10.10.10.30'     # WATCHTOWER. The only address this script ever contacts.

if ($Cleanup) {
  Remove-LocalUser -Name $Account -ErrorAction SilentlyContinue
  Write-Host "Removed $Account (if it existed)."; return
}

switch ($Part) {
  1 {
    $today = Get-Date -Format 'yyyy-MM-dd'
    $cal = @"
# Change Calendar for $today

Approved changes for today. Anything not listed here was not approved.

| ID | Change | Where | Who may do it | When |
|---|---|---|---|---|
| CHG-1042 | Create local account ``ivy.contractor`` for a 3-month contractor | WKS01 | Helpdesk / lab administrator | Today, any time |
| CHG-1043 | Apply monthly operating-system updates | WATCHTOWER | ``analyst`` | Today, any time |
"@
    Set-Content -Path "$PSScriptRoot\Change-Calendar.md" -Value $cal -Encoding UTF8
    Write-Host "Wrote Change-Calendar.md next to this script."

    Write-Host "Mistyped logon (a typo of the real account name)..."
    cmd /c "net use \\127.0.0.1\IPC$ /user:labadmim NotTheRightPassword" 2>$null | Out-Null

    Write-Host "Creating the approved contractor account..."
    $pw = ConvertTo-SecureString ([guid]::NewGuid().ToString() + 'aA1!') -AsPlainText -Force
    New-LocalUser -Name $Account -Password $pw -FullName 'Ivy (contractor)' -Description 'CHG-1042' | Out-Null
    Write-Host "Part 1 done. Wait a minute, then continue with the shift guide."
  }
  2 {
    $ssh = Get-Command ssh.exe -ErrorAction SilentlyContinue
    if (-not $ssh) { Write-Error "ssh.exe not found. Install the optional 'OpenSSH Client' Windows feature and try again."; exit 1 }
    $names = 'admin','test','oracle','postgres','ubuntu','guest','user','backup','support','deploy','git','jenkins'
    Write-Host "Failed SSH logins to $Target using made-up usernames (no passwords are sent)..."
    foreach ($n in $names) {
      & ssh.exe -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL "$n@$Target" exit 2>$null | Out-Null
      Start-Sleep -Milliseconds 800
    }
    Write-Host "Part 2 done."
  }
  default { Write-Host "Usage: -Part 1 | -Part 2 | -Cleanup" }
}
