[CmdletBinding()]
param([ValidateSet('Status','Gaming','AI','Restore','Benchmark','Test')][string]$Mode='Status',[ValidateRange(10,600)][int]$Seconds=90,[string]$PresentMon,[string]$Game,[string]$LlamaBench,[string]$Model,[switch]$HighPerformance)
$ErrorActionPreference='Stop'
function Stats([double[]]$times){
 $sorted=@($times | Where-Object {$_ -gt 0} | Sort-Object)
 if($sorted.Count -lt 2){throw 'Insufficient frame samples'}
 $count=[math]::Ceiling($sorted.Count*0.01)
 [ordered]@{Frames=$sorted.Count;AverageFPS=[math]::Round(1000/($sorted|Measure-Object -Average).Average,2);SlowestOnePercentFPS=[math]::Round(1000/($sorted|Select-Object -Last $count|Measure-Object -Average).Average,2);P99ms=$sorted[[math]::Ceiling($sorted.Count*0.99)-1]}
}
if($Mode -eq 'Test'){
 $s=Stats (@(10)*99+@(50));if($s.P99ms -ne 10 -or $s.SlowestOnePercentFPS -ne 20 -or $s.AverageFPS -ne 96.15){throw 'Frame statistics failed'};return $s
}
$dir=Join-Path $env:LOCALAPPDATA 'PSA-OS'
$backup=Join-Path $dir 'power.json'
function Scheme { $result=powercfg.exe /getactivescheme; if($LASTEXITCODE -or $result -notmatch '[a-fA-F0-9-]{36}'){throw 'Cannot read active plan'};return $Matches[0] }
function Activate([guid]$guid){powercfg.exe /setactive $guid;if($LASTEXITCODE){throw 'Cannot select plan'}}
if($Mode -eq 'Restore'){
 if(Test-Path $backup){$saved=Get-Content $backup -Raw|ConvertFrom-Json;if((Scheme) -eq $saved.applied){Activate $saved.previous};Remove-Item -LiteralPath $backup};return
}
$cpu=(Get-CimInstance Win32_Processor|Select-Object -First 1).Name
$ram=[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB,1)
$drivers=Get-CimInstance Win32_VideoController
$summary=[ordered]@{CPU=$cpu;GPU=@($drivers.Name);RAMGiB=$ram;RAMSpeed=@((Get-CimInstance Win32_PhysicalMemory).ConfiguredClockSpeed);PowerPlan=(Scheme);AIResident=[bool](Get-Process llama-server -ErrorAction SilentlyContinue)}
$summary|ConvertTo-Json
if($Mode -eq 'Status'){return}
if($cpu -notmatch 'Ryzen 5 3600( |$)' -or $summary.GPU -notcontains 'NVIDIA GeForce RTX 3060'){throw 'Tuning limited to Ryzen 5 3600 and desktop RTX 3060'}
$smi=(Get-Command nvidia-smi.exe -CommandType Application).Source
function Sample {
 $row=& $smi --query-gpu=name,memory.total,memory.used,utilization.gpu,temperature.gpu,power.draw,clocks.sm --format=csv,noheader,nounits
 if($LASTEXITCODE){throw 'GPU sampling failed'}
 $x=$row|ConvertFrom-Csv -Header GPU,MiB,UsedMiB,Load,TempC,Watts,ClockMHz|Where-Object {$_.GPU.Trim() -eq 'NVIDIA GeForce RTX 3060'}|Select-Object -First 1
 if(!$x -or [int]$x.MiB -lt 11000){throw 'Expected 12 GB model'}
 $x|Add-Member -NotePropertyName Time -NotePropertyValue (Get-Date -Format o) -PassThru
}
$sample=Sample;$sample|Format-List
New-Item -ItemType Directory -Force $dir|Out-Null
if($HighPerformance){
 if(Test-Path $backup){throw 'Restore the last trial first'}
 $high='8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
 if((powercfg.exe /list | Out-String) -notmatch $high){throw 'High Performance plan unavailable'}
 if($summary.PowerPlan -ne $high){@{previous=$summary.PowerPlan;applied=$high}|ConvertTo-Json|Set-Content $backup;Activate $high}
}
try{
 if($Mode -eq 'Gaming' -and $summary.AIResident){
  Write-Warning 'A llama.cpp server is still resident. Confirm all chats and tools are idle before releasing it.'
  if((Read-Host 'Type STOP to use the managed ai stop command, or Enter to leave it running') -ceq 'STOP'){
   $ai=Join-Path $env:USERPROFILE '.local\bin\ai.cmd';if(!(Test-Path $ai)){throw 'Managed AI not found'}
   & $ai stop;Start-Sleep 4;$after=Sample;Write-Host ('VRAM change in MiB: '+([int]$after.UsedMiB-[int]$sample.UsedMiB))
  }
 }
 $log=Join-Path $dir (Get-Date -Format 'yyyyMMdd-HHmmss-fff');New-Item -ItemType Directory $log|Out-Null
 $summary|ConvertTo-Json|Set-Content "$log\system.json";Scheme|Set-Content "$log\trial-plan.txt"
 if($Mode -eq 'AI'){
  if(!(Test-Path -LiteralPath $LlamaBench -PathType Leaf) -or !(Test-Path -LiteralPath $Model -PathType Leaf)){throw 'Supply local llama-bench.exe and the existing GGUF'}
  if($summary.AIResident){throw 'Finish work and unload the managed model before loading another copy'}
  & $LlamaBench -m $Model -ngl 99 -p 512 -n 256 -r 3 -o json | Tee-Object -FilePath "$log\ai.json";if($LASTEXITCODE){throw 'AI benchmark failed'}
 }else{
  $runs=if($PresentMon){3}else{1}
  foreach($n in 1..$runs){
   if($PresentMon){
    if($Game -notmatch '^[a-zA-Z0-9_. -]+\.exe$'){throw 'Set -Game to the game process filename'}
    Read-Host "Run $n. Start the same warmed scene and press Enter"|Out-Null
    $csv="$log\frames-$n.csv"
    $job=Start-Process -FilePath $PresentMon -ArgumentList ('--process_name "'+$Game+'" --timed '+$Seconds+' --terminate_after_timed --output_file "'+$csv+'"') -PassThru
   }
   $timer=[Diagnostics.Stopwatch]::StartNew()
   while($timer.Elapsed.TotalSeconds -lt $Seconds){Sample|Export-Csv "$log\gpu-$n.csv" -Append -NoTypeInformation;Start-Sleep 1}
   if($PresentMon){if(!$job.WaitForExit(20000) -or $job.ExitCode){throw 'Check PresentMon CLI version and capture permissions'}
    $data=Import-Csv $csv|Where-Object {$_.Application -eq $Game}|Group-Object ProcessID,SwapChainAddress|Sort-Object Count -Descending|Select-Object -First 1
    $times=foreach($r in $data.Group){if($r.MsBetweenPresents){[double]$r.MsBetweenPresents}elseif($r.FrameTime){[double]$r.FrameTime}}
    Stats $times|ConvertTo-Json|Tee-Object -FilePath "$log\stats-$n.json"
   }
  }
 }
 Write-Host "Results: $log"
}finally{if($HighPerformance -and (Test-Path $backup)){& $PSCommandPath -Mode Restore}}
