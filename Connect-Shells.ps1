[CmdletBinding()]
param([string]$Packages,[switch]$VMTest,[switch]$VerifyRestart,[switch]$ExplorerDesktop)
$ErrorActionPreference='Stop'
$base=Join-Path $env:LOCALAPPDATA 'PSA-OS'
$wa=Join-Path $env:LOCALAPPDATA 'Programs\WacOS'
$game=Join-Path $base 'WPS5-1.1.7'
$selector=Join-Path $PSScriptRoot 'PSA-OS.exe'
$work=Join-Path $env:TEMP ('PSA-'+[guid]::NewGuid())
function Report([string]$line){Write-Host $line;if($VMTest){$serial.WriteLine($line)}}
function Fetch($name,$url,$hash){
 $file=Join-Path $work $name
 if($Packages){$file=Join-Path $Packages $name}else{curl.exe -fsSL --retry 2 $url -o $file;if($LASTEXITCODE){throw "Download $name"}}
 if((Get-FileHash -LiteralPath $file).Hash -ne $hash){throw "Digest $name"}
 return $file
}
function ExpandPackage($path,$dest){
 New-Item -ItemType Directory -Path $dest | Out-Null
 & tar.exe -xf $path -C $dest
 if($LASTEXITCODE){throw "Could not unpack $path"}
}
function WindowTest($exe,$name,[bool]$launch=$true){
 if($launch){$p=Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -PassThru}
 for($i=0;$i -lt 60;$i++){
  Start-Sleep 2
  $proc=Get-Process -Name ([IO.Path]::GetFileNameWithoutExtension($exe)) -ErrorAction SilentlyContinue | Where-Object {$_.Path -eq $exe -and $_.MainWindowHandle -ne 0 -and $_.Responding} | Select-Object -First 1
  if($proc){Report "WINDOW $name";Start-Sleep 10;return $proc}
 }
 throw "No responsive window for $name"
}
if($VMTest){
 if($env:USERNAME -ne 'PSATest' -or (Get-CimInstance Win32_ComputerSystem).Manufacturer -notmatch 'QEMU|PSALab'){throw 'Disposable guest only'}
 $serial=New-Object System.IO.Ports.SerialPort 'COM1',115200,None,8,one
 $serial.Open()
}else{
 Write-Host 'Full WacOS changes Explorer integration and adds user apps. Use only in a backed-up test account. WPS5 will be installed in portable mode.'
 if((Read-Host 'Type INSTALL to proceed') -cne 'INSTALL'){return}
}
try{
 if($VMTest -and $VerifyRestart){
  Report 'RESTART AUTOLOGIN'
  $ui=WindowTest $selector 'PSA' $false
  $keys=New-Object -ComObject WScript.Shell
  [xml]$settings=Get-Content (Join-Path $base 'settings.xml') -Raw -Encoding UTF8
  $paths=$settings.SelectNodes('/Preferences/Apps/string')
  if(Get-Process WacOSShell -ErrorAction SilentlyContinue){Report 'WORKSTATION ALREADY ACTIVE'}
  Report 'SELECTOR READY'
  Start-Sleep 2
  Add-Type -Name State -Namespace Lab -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool IsIconic(System.IntPtr hwnd);'
  function VerifyHome($name){
   for($j=0;$j -lt 35;$j++){
    Start-Sleep 2
    $ui.Refresh()
    if($ui.HasExited){throw 'Selector exited'}
    if($ui.MainWindowHandle -ne 0 -and $ui.Responding -and ![Lab.State]::IsIconic($ui.MainWindowHandle) -and !(Get-Process WacOSShell -ErrorAction SilentlyContinue) -and (Get-Process explorer -ErrorAction SilentlyContinue)){
     Report "HOME VERIFIED $name";Start-Sleep 6;return
    }
   }
   throw "No return from $name"
  }
  Report 'INPUT WORK'
  $w=WindowTest $paths[0].InnerText 'WacOS' $false
  Start-Sleep 30
  Report 'INPUT HOME WORK'
  VerifyHome 'WORK'
  Report 'INPUT GAME'
  $g=WindowTest $paths[1].InnerText 'WPS5' $false
  Report 'INPUT HOME GAME'
  VerifyHome 'GAME'
  function CheckVisible($app,$label){
   for($k=0;$k -lt 25;$k++){
    $app.Refresh();$ui.Refresh()
    if(!$app.HasExited -and $app.Responding -and $app.MainWindowHandle -ne 0 -and ![Lab.State]::IsIconic($app.MainWindowHandle) -and [Lab.State]::IsIconic($ui.MainWindowHandle)){
     Report "ACTIVE $label";return
    }
    Start-Sleep 1
   }
   throw "Could not activate $label"
  }
  Report 'INPUT REOPEN GAME'
  Start-Sleep 6
  $g=WindowTest $paths[1].InnerText 'WPS5' $false
  CheckVisible $g 'GAME AGAIN'
  Report 'INPUT DIRECT WORK'
  $w=WindowTest $paths[0].InnerText 'WacOS' $false
  CheckVisible $w 'WORK DIRECT'
  Start-Sleep 35
  Report 'INPUT DIRECT GAME'
  for($k=0;$k -lt 35;$k++){
   Start-Sleep 2
   if(!(Get-Process WacOSShell -ErrorAction SilentlyContinue)){break}
  }
  if(Get-Process WacOSShell -ErrorAction SilentlyContinue){throw 'Workstation did not exit'}
  $g=WindowTest $paths[1].InnerText 'WPS5' $false
  CheckVisible $g 'GAME DIRECT'
  Report 'INPUT FINAL HOME'
  VerifyHome 'FINAL'
  Report 'RETURN VERIFIED';Start-Sleep 5
  Report 'PSA TEST COMPLETE';return
 }
 Report 'PSA DESKTOP'
 if($VMTest){Set-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl' -Name AutoReboot -Value 0}
 if(!(Test-Path $selector)){throw 'Missing OEM selector'}
 if(!(Test-Path (Join-Path $PSScriptRoot 'PSA.ps1'))){throw 'Missing headless CLI'}
 if((Test-Path $wa) -or (Test-Path $game) -or (Test-Path (Join-Path $env:LOCALAPPDATA 'Programs\SequoiaShell'))){throw 'Existing installation retained. Use a fresh profile.'}
 New-Item -ItemType Directory -Path $work | Out-Null
 New-Item -ItemType Directory -Path $base -Force | Out-Null
 $a=Fetch 'w.zip' 'https://github.com/renzyxreal/WacOS/releases/download/build-69/WacOS-build-69.zip' '48bdadbdc24d1bf25799654bcfaf3e4006227f208fcc23f8fd711179460200a5'
 $b=Fetch 'g.zip' 'https://github.com/angelvc25/WPS5/releases/download/v1.1.7/WPS5.portable.v1.1.7.zip' '33bf7efcb647478eedeae9341cd463b51be24ffc2612ed3a09d41a6a5f25f2d2'
 $c=Fetch 'instalar.ps1' 'https://raw.githubusercontent.com/the-anonymous-vigilante/WacOS_2.0/build-69/instalador/instalar.ps1' '46be95a0c5c752697681a5cc681bbb9e7398b936f397562e23939637e5e3402a'
 Report 'DIGESTS OK'
 ExpandPackage $b $game
 $apps=@(Get-ChildItem $game -Recurse -Filter '*.exe' | Where-Object {$_.Name -match '^(WPS5|FifthStation)([ ._-].*)?\.exe$' -and $_.FullName -notmatch '\\resources\\'})
 if($apps.Count -ne 1){Get-ChildItem $game -Depth 1 -Filter '*.exe' | ForEach-Object {Report $_.Name};throw 'Ambiguous WPS5 package'}
 $wps=$apps[0].FullName
 Report 'WPS5 READY'
 $src=Join-Path $work 'source'
 ExpandPackage $a $src
 if(!(Test-Path "$src\bin\WacOSShell.exe")){throw 'Unexpected WacOS layout'}
 Copy-Item -LiteralPath $c -Destination "$src\instalar.ps1" -Force
 @('1')+@('n')*40 | & powershell.exe -NoProfile -File "$src\instalar.ps1" *> "$work\setup.log"
 if($LASTEXITCODE){throw "WacOS installer exit $LASTEXITCODE"}
 $shell=Join-Path $wa 'bin\WacOSShell.exe'
 if((Get-Content "$wa\modo.txt" -Encoding UTF8 -First 1) -ne 'completo'){throw 'Full mode missing'}
 foreach($n in 'WacOSShell','WacOSFinder','WacOSSettings'){if(!(Test-Path "$wa\bin\$n.exe")){throw "Missing $n"}}
 if($VMTest -or $ExplorerDesktop){
  $prefs=Join-Path $env:APPDATA 'Shell\ajustes.txt'
  $values=@(Get-Content -LiteralPath $prefs -Encoding UTF8 | Where-Object {$_ -notmatch '^\s*explorer\s*='})
  Set-Content -LiteralPath $prefs -Encoding UTF8 -Value (@('explorer=1')+$values)
  Report 'EXPLORER DESKTOP COMPATIBILITY'

 }
 Report 'WACOS FULL'
 $file=Join-Path $base 'settings.xml'
 if(Test-Path $file){[xml]$doc=Get-Content $file -Raw -Encoding UTF8;Copy-Item $file ($file+'.'+[guid]::NewGuid()+'.bak')}
 else{[xml]$doc='<Preferences><Apps><string/><string/></Apps><Art><string/><string/></Art><Verse>true</Verse><Full>true</Full><First>0</First></Preferences>'}
 $nodes=$doc.SelectNodes('/Preferences/Apps/string')
 if($nodes.Count -ne 2){throw 'Unexpected settings format'}
 $nodes[0].InnerText=$shell;$nodes[1].InnerText=$wps;$tmp=$file+'.'+[guid]::NewGuid()+'.tmp'
 $stream=[IO.File]::Open($tmp,'CreateNew','Write','None')
 try{$doc.Save($stream);$stream.Flush($true)}finally{$stream.Dispose()}
 $check=New-Object System.Xml.XmlDocument
 $check.Load($tmp)
 if($check.Preferences.Apps.string[0] -ne $shell -or $check.Preferences.Apps.string[1] -ne $wps){throw 'Shell settings mismatch'}
 if(Test-Path $file){[IO.File]::Replace($tmp,$file,$file+'.previous')}else{[IO.File]::Move($tmp,$file)}
 $check.Load($file)
 Report 'SETTINGS VERIFIED'
 $lnk=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'PSA OS.lnk'))
 $lnk.TargetPath=$selector;$lnk.WorkingDirectory=$PSScriptRoot;$lnk.Save()
 Report 'BOUND BOTH'
 $startup=[Environment]::GetFolderPath('Startup')
 $entry=Join-Path $startup 'PSA OS.lnk'
 if($VMTest -or (Read-Host 'Open PSA OS full screen at Windows sign-in? Type YES') -ceq 'YES'){
  Copy-Item $lnk.FullName $entry -Force
 }
 if($VMTest){
  $one=Join-Path $startup 'PSA lab verification.lnk'
  $test=(New-Object -ComObject WScript.Shell).CreateShortcut($one)
  $test.TargetPath="$PSHOME\powershell.exe"
  $test.Arguments='-NoProfile -ExecutionPolicy RemoteSigned -File "'+$PSCommandPath+'" -VMTest -VerifyRestart'
  $test.WindowStyle=7;$test.Save()
  Start-Sleep 20;Report 'REBOOT REQUESTED';$serial.Close();shutdown.exe /r /t 15
 }
}catch{Report ('PSA FAIL '+$_.Exception.Message+' line '+$_.InvocationInfo.ScriptLineNumber);throw}finally{if($VMTest){$serial.Close()}}