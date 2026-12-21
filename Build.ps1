param([string]$Source,[string]$Destination=$env:TEMP,[switch]$Check)
$ErrorActionPreference='Stop'
$tool=(Get-Command oscdimg.exe -ErrorAction SilentlyContinue).Source
if(!$tool){$tool=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe'}
$folder=Get-Item -LiteralPath $Destination
$ready=(Test-Path -LiteralPath $tool) -and $folder.PSDrive.Free -ge 22GB
if($Check){@{ready=$ready;freeBytes=$folder.PSDrive.Free;oscdimg=(Test-Path $tool)}|ConvertTo-Json -Compress;return}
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
$bios=Join-Path $stage 'boot\etfsboot.com'
$efi=Join-Path $stage 'efi\microsoft\boot\efisys.bin'
foreach($path in $bios,$efi){if(!(Test-Path $path)){throw 'Missing boot image'}}
& $tool -m -o -u2 -udfver102 -lPSA_TEST "-bootdata:2#p0,e,b$bios#pEF,e,b$efi" $stage $out | Out-Host
if($LASTEXITCODE){throw 'ISO creation failed'}
Get-FileHash $out | ConvertTo-Json -Compress
