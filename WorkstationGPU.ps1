[CmdletBinding()]
param([ValidateSet('Status','Open','Test')][string]$Mode='Status')
$ErrorActionPreference='Stop'
$root=Join-Path $PSScriptRoot 'third_party\windows-gpu-unlock'
$entry=Join-Path $root 'tools\gpu_unlock_utility\GpuUnlockUtility.ps1'
if(!(Test-Path -LiteralPath $entry -PathType Leaf)){throw 'Initialize the pinned Windows submodule before using Workstation GPU.'}
if($Mode -eq 'Test'){
 $errors=$null
 [void][System.Management.Automation.Language.Parser]::ParseFile($entry,[ref]$null,[ref]$errors)
 if($errors){throw ($errors -join [Environment]::NewLine)}
 'Windows utility entry point resolved and parsed'
 return
}
if($Mode -eq 'Status'){
 $cards=Get-CimInstance Win32_VideoController
 [pscustomobject]@{Adapter=@($cards.Name);Driver=@($cards.DriverVersion);HardwareValidation='Unverified';Tool=$entry}|ConvertTo-Json
 return
}
if($env:OS -ne 'Windows_NT'){throw 'Windows required'}
if($env:CI){throw 'Interactive utility disabled in CI'}
if((Read-Host 'Experimental hardware utility. Review upstream risks first. Type OPEN to launch the UI') -cne 'OPEN'){return}
& powershell.exe -NoProfile -STA -File $entry
if($LASTEXITCODE){throw "Utility exited with $LASTEXITCODE"}