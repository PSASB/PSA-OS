param([string]$Source,[string]$Destination=$env:TEMP,[switch]$Check,[switch]$Preview)
$ErrorActionPreference='Stop'
$tool=(Get-Command oscdimg.exe -ErrorAction SilentlyContinue).Source
if(!$tool){$tool=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe'}
$folder=Get-Item -LiteralPath $Destination
$ready=(Test-Path -LiteralPath $tool) -and $folder.PSDrive.Free -ge 22GB
if($Check){@{ready=$ready;freeBytes=$folder.PSDrive.Free;oscdimg=(Test-Path $tool)}|ConvertTo-Json -Compress;return}
function Compile-Selector([string]$outDir){
 $framework=Join-Path $env:windir 'Microsoft.NET\Framework64\v4.0.30319'
 $exe=Join-Path $outDir 'PSA-OS.exe'
 & "$framework\csc.exe" /nologo /codepage:65001 /target:winexe /optimize+ /platform:x64 "/resource:$PSScriptRoot\art\scene0.png,scene0.png" "/resource:$PSScriptRoot\art\scene1.png,scene1.png" "/out:$exe" "/lib:$framework\WPF" /r:PresentationCore.dll,PresentationFramework.dll,WindowsBase.dll,System.Xaml.dll,System.Xml.dll (Join-Path $PSScriptRoot 'Selector.cs') | Out-Host
 if($LASTEXITCODE){throw 'Selector compilation failed'}
 $process=Start-Process -FilePath $exe -ArgumentList '--test' -WorkingDirectory $outDir -PassThru
 if(!$process.WaitForExit(45000)){throw 'Selector test timeout'}
 if($process.ExitCode -ne 0){Get-Content (Join-Path $outDir 'selector-error.txt') -ErrorAction SilentlyContinue | Out-Host;throw "Selector test failed $($process.ExitCode)"}
 if((Get-Item (Join-Path $outDir 'Selector.png')).Length -lt 5000){throw 'Preview missing'}
}
if($Preview){Compile-Selector $PSScriptRoot;return}
if(!$ready -or !$Source){throw 'Supply -Source, Windows ADK Deployment Tools and 22 GiB free after download'}
$iso=(Get-Item -LiteralPath $Source).FullName
if((Get-FileHash -LiteralPath $iso).Hash -ne 'BD4307DF32BC8AF33B39CCECB1174AEB345386630F89A2B86C7A4E36B55EA650'){throw 'Unexpected Windows image'}
$root=Join-Path $folder.FullName ([guid]::NewGuid().ToString())
$stage=Join-Path $root 'media'
$out=Join-Path $root 'PSA-test.iso'
New-Item -ItemType Directory -Path $stage | Out-Null
$image=Get-DiskImage -ImagePath $iso
$own=!$image.Attached
if($own){$image=Mount-DiskImage -ImagePath $iso -PassThru}
try{
  $letter=($image | Get-Volume).DriveLetter
  if(!$letter){throw 'No mounted volume'}
  robocopy ($letter + ':\.') $stage /E /R:1 /W:1 /COPY:DT /NFL /NDL | Out-Host
  if($LASTEXITCODE -ge 8){throw 'Copy failed'}
}finally{if($own){Dismount-DiskImage -ImagePath $iso | Out-Null}}
$payload=Join-Path $stage 'sources\$OEM$\$1\PSA-Core'
New-Item -ItemType Directory -Path $payload | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'PSA.ps1') $payload
foreach($item in 'Performance.ps1','Connect-Shells.ps1'){Copy-Item (Join-Path $PSScriptRoot $item) $payload}
@'
@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Connect-Shells.ps1"
pause
'@ | Set-Content (Join-Path $payload 'Set up PSA OS.cmd') -Encoding ascii
Compile-Selector $root
Copy-Item (Join-Path $root 'PSA-OS.exe') $payload
Copy-Item $payload (Join-Path $stage 'PSA-Core') -Recurse
$bios=Join-Path $stage 'boot\etfsboot.com'
$efi=Join-Path $stage 'efi\microsoft\boot\efisys.bin'
foreach($path in $bios,$efi){if(!(Test-Path $path)){throw 'Missing boot image'}}
& $tool -m -o -u2 -udfver102 -lPSA_TWILIGHT "-bootdata:2#p0,e,b$bios#pEF,e,b$efi" $stage $out | Out-Host
if($LASTEXITCODE){throw 'ISO creation failed'}
Get-FileHash $out | ConvertTo-Json -Compress
