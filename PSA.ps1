param([ValidateSet('status','workstation','gaming','headless')][string]$Mode='status',[switch]$Simulate,[switch]$Busy)
$ErrorActionPreference='Stop'
try {
  if($Simulate){$cpu='Ryzen 5 3600'; $gpu='NVIDIA GeForce RTX 3060'} else {
    $cpu=(Get-CimInstance Win32_Processor | Select-Object -First 1).Name
    $gpu=@((Get-CimInstance Win32_VideoController).Name)
  }
  $target=($cpu -match 'Ryzen 5 3600( |$)' -and $gpu -contains 'NVIDIA GeForce RTX 3060')
  $code=0
  if(!$target -and $Mode -ne 'status'){$code=2}
  elseif($Busy -and $Mode -eq 'gaming'){$code=3}
  $steps=switch($Mode){
    'gaming' {'Check unsaved work';'Release idle AI';'Verify desktop recovery';'Start WPS5'}
    'workstation' {'Check active games';'Start WacOS'}
    'headless' {'Report hardware without starting a shell'}
    'status' {'Inventory only'}
  }
  if($code){$steps=@()}
  [ordered]@{mode=$Mode;simulated=[bool]$Simulate;dryRun=$true;cpu=$cpu;gpu=$gpu;target=$target;plan=@($steps);exitCode=$code}|ConvertTo-Json -Compress
  exit $code
} catch {
  @{error=$_.Exception.Message;exitCode=1}|ConvertTo-Json -Compress
  exit 1
}
