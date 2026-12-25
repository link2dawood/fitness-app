param(
    [Parameter(Mandatory)][string]$Serial,
    [Parameter(Mandatory)][ValidateSet('cold','training','workout','return')][string]$Stage,
    [string]$Adb = 'adb',
    [ValidateRange(1,20)][int]$Runs = 5
)

$ErrorActionPreference = 'Stop'
$package = 'com.forge.fitness'
function Invoke-FitnessDevice {
    $result = & $Adb -s $Serial shell @args
    if ($LASTEXITCODE -ne 0) { throw "ADB failed during $Stage" }
    return $result
}
$model = Invoke-FitnessDevice getprop ro.product.model
$version = Invoke-FitnessDevice dumpsys package $package |
    Select-String 'versionName=|versionCode='
if (!$version) { throw 'Install the intended release on this test device first.' }
$folder = Join-Path $PSScriptRoot '../build/performance'
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$prefix = Join-Path $folder ("{0}-{1}-{2}" -f ($Serial -replace '\W','_'),$Stage,(Get-Date -Format yyyyMMdd-HHmmss))
@($model, $version, (Invoke-FitnessDevice getprop ro.build.version.sdk),
    (Invoke-FitnessDevice getprop ro.product.cpu.abi),
    (Invoke-FitnessDevice cat /proc/meminfo | Select-String '^MemTotal')) |
    Out-File "$prefix-device.txt"
if ($Stage -eq 'cold') {
    # -S stops this app before each launch. No app data is cleared.
    $times = foreach ($run in 1..$Runs) {
        $launch = Invoke-FitnessDevice am start -S -W -n "$package/.MainActivity"
        $launch | Out-File "$prefix-start-$run.txt"
        $time = $launch | Select-String '^TotalTime:\s*(\d+)'
        if (!$time -or !($launch -match '^Status: ok') -or
            ($launch -match '^LaunchState: (HOT|WARM)')) { throw 'Check launch logs.' }
        [int]$time.Matches[0].Groups[1].Value
        Start-Sleep -Seconds 5
    }
    Write-Output "Activity launch times (ms): $($times -join ', ')"
} elseif (!(Invoke-FitnessDevice pidof $package)) {
    throw 'Open the requested app screen first.'
}
Invoke-FitnessDevice dumpsys meminfo $package | Tee-Object -FilePath "$prefix-memory.txt" |
    Select-String 'TOTAL PSS|^\s*TOTAL\s|Graphics:|Native Heap:'
if ($Stage -eq 'workout') {
    # Capture a system trace while the tester interacts with the workout.
    $remote = "/data/misc/perfetto-traces/fitness-$(Get-Date -Format yyyyMMddHHmmss).perfetto-trace"
    Write-Output 'Exercise the workout UI for 15 seconds now.'
    Invoke-FitnessDevice perfetto -o $remote -t 15s sched freq gfx view wm am
    & $Adb -s $Serial pull $remote "$prefix.perfetto-trace"
    if ($LASTEXITCODE -ne 0) { throw 'Could not retrieve trace.' }
}
Write-Output "Saved measurements under $prefix"
