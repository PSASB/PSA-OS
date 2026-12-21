param([Parameter(Mandatory)][string]$Source)
$ErrorActionPreference='Stop'
if($env:RUNNER_ENVIRONMENT -ne 'github-hosted'){throw 'Hosted runner only'}
if((Get-FileHash $Source).Hash -ne '7bec588c0c425fc9a40e418da0051e7472c2ae5d28b22c95b3d526640b9fe796'){throw 'Wrong base'}
$stage=Join-Path $env:RUNNER_TEMP 'media'
$out=Join-Path $env:RUNNER_TEMP 'Twilight-0.4.1.iso'
$tool=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe'
$image=Mount-DiskImage -ImagePath $Source -PassThru
try{
 $letter=($image|Get-Volume).DriveLetter
 if(!$letter){throw 'No mounted volume'}
 robocopy ($letter+':\.') $stage /E /R:1 /W:1 /COPY:DT /NFL /NDL
 if($LASTEXITCODE -ge 8){throw 'Copy failed'}
}finally{Dismount-DiskImage -ImagePath $Source}
$paths='sources\$OEM$\$1\PSA-Core','PSA-Core'
foreach($path in $paths){
 $d=Join-Path $stage $path
 if(!(Test-Path "$d\PSA-OS.exe")){throw 'Missing Twilight selector'}
 foreach($file in 'PSA-OS.exe','Connect-Shells.ps1','PSA.ps1','Performance.ps1'){
  Copy-Item (Join-Path $PSScriptRoot $file) $d -Force
 }
 $cmd=Join-Path $d 'Set up PSA OS.cmd'
 $body=(Get-Content $cmd -Raw).Replace('Connect-Shells.ps1"','Connect-Shells.ps1" -ExplorerDesktop')
 if(!$body.Contains('-ExplorerDesktop')){throw 'Launcher mismatch'}
 Set-Content $cmd $body -Encoding ascii -Force
}
if(Test-Path "$stage\Autounattend.xml"){throw 'Unexpected unattended setup'}
$bios=Join-Path $stage 'boot\etfsboot.com'
$efi=Join-Path $stage 'efi\microsoft\boot\efisys.bin'
& $tool -m -o -u2 -udfver102 -lPSA_TWILIGHT "-bootdata:2#p0,e,b$bios#pEF,e,b$efi" $stage $out
if($LASTEXITCODE){throw 'ISO creation failed'}
$built=Mount-DiskImage -ImagePath $out -PassThru
try{
 $drive=($built|Get-Volume).DriveLetter+':\'
 foreach($path in $paths){
  foreach($file in 'PSA-OS.exe','Connect-Shells.ps1','Set up PSA OS.cmd'){
   if((Get-FileHash "$drive$path\$file").Hash -ne (Get-FileHash "$stage\$path\$file").Hash){throw 'Payload mismatch'}
  }
 }
}finally{Dismount-DiskImage -ImagePath $out}
Get-FileHash $out