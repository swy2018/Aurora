# Opt-in installed/development Windows UI regression; no model installation.
param([Parameter(Mandatory)][string]$Evidence,
      [Parameter(Mandatory)][string]$SourceAudio,
      [Parameter(Mandatory)][string]$ModelRoot,
      [string]$Executable = 'C:\Program Files\Aurora Audio Studio\Aurora Audio Studio.exe',
      [switch]$RetryBeforeClose)
$ErrorActionPreference='Stop'
$base=[IO.Path]::GetFullPath($Evidence)
$exe=(Resolve-Path -LiteralPath $Executable).Path
$modelDir=(Resolve-Path -LiteralPath $ModelRoot).Path
$fixture=(Resolve-Path -LiteralPath $SourceAudio).Path
$version=(Get-Item $exe).VersionInfo.ProductVersion.Trim()
if(Get-Process -Name 'Aurora Audio Studio' -ErrorAction SilentlyContinue){throw 'An independent Aurora instance is active'}
if(Test-Path $base){throw 'Use a fresh evidence directory'}
$state=Join-Path $base 'state'; $null=New-Item -ItemType Directory $state -Force
$inputAudio=Join-Path $base 'QA-long-piano.wav'
$ffmpeg=Join-Path (Split-Path $exe) 'Runtime/bin/ffmpeg/bin/ffmpeg.exe'
& $ffmpeg -nostdin -hide_banner -loglevel error -n -stream_loop -1 -i $fixture -t 90 -ar 44100 -ac 2 $inputAudio
if($LASTEXITCODE){throw 'Cannot generate cancellation fixture'}
$settings=@{Language='en-US';Theme='light';AutoCheckAppUpdates=$false;AutoCheckModelUpdates=$false;LocalAiRoot=$modelDir;OutputRoot=(Join-Path $state 'Output');ProjectsRoot=(Join-Path $state 'Projects');SafeMode=$false}
$settings|ConvertTo-Json|Set-Content "$state/settings.json"
@{separation=@{Sources=@($inputAudio);SelectedPath=$inputAudio;ModelId='roformer';Preset='custom';TrackMode='multi-stem';SourceLanguage='auto'}}|ConvertTo-Json -Depth 5|Set-Content "$state/utility-drafts.json"
$previousWorkflowId=$env:WINAPP_UI_WORKFLOW_ID
$env:WINAPP_UI_WORKFLOW_ID='Aurora-b3-qa-'+[guid]::NewGuid().ToString('N')
$app=$null; $evidenceData=[ordered]@{version=$version;binary=$exe;assemblySha256=(Get-FileHash -LiteralPath (Join-Path (Split-Path $exe) 'Aurora Audio Studio.dll')).Hash;started=(Get-Date -Format o);passed=$false;state=$state}
function LaunchQA {
    if(Get-Process -Name 'Aurora Audio Studio' -ErrorAction SilentlyContinue){throw 'App instance already running; refusing to reuse'}
    $pi=[Diagnostics.ProcessStartInfo]::new($exe); $pi.UseShellExecute=$false; $pi.WindowStyle='Hidden'
    $pi.Environment['AURORA_DATA_ROOT']=$state; $pi.Environment['HF_HUB_OFFLINE']='1'; $pi.Environment['GRADIO_ANALYTICS_ENABLED']='False'; $pi.Environment['TRANSFORMERS_OFFLINE']='1'; $pi.Environment['WEBVIEW2_USER_DATA_FOLDER']=(Join-Path $base 'webview')
    $a=[Diagnostics.Process]::Start($pi); return $a
}
function UI([string[]]$argsList){$raw=@(& winapp ui @argsList -a $app.Id --json); if($LASTEXITCODE){throw ("UI "+($argsList -join ' ')+": "+($raw -join ' '))}; $raw -join "`n"}
function Tasks{if(Test-Path "$state/tasks.json"){return Get-Content "$state/tasks.json" -Raw|ConvertFrom-Json}}
try{
    $app=LaunchQA; $evidenceData.appPid=$app.Id
    $null=UI @('wait-for','HomeItem','-t','45000')
    $null=UI @('invoke','SeparationItem'); $null=UI @('wait-for','StickyRunButton','-p','IsEnabled','--value','True','-t','12000')
    $null=UI @('screenshot','-o',(Join-Path $base 'separation.png'))
    $null=UI @('invoke','StickyRunButton')
    $deadline=[datetime]::UtcNow.AddSeconds(120); $engine=$null; $job=$null
    do{
        $job=@(Tasks|Where-Object Feature -eq 'separation')|Select-Object -First 1
        if($job.Status -in @('failed','completed','interrupted','canceled')){throw "Task already terminal: $($job.Status): $($job.Message)"}
        $engine=Get-CimInstance Win32_Process -Filter "ParentProcessId=$($app.Id)"|Where-Object {$_.Name -eq 'bs-roformer-infer.exe'}|Select-Object -First 1
        if(!$engine -or $job.Status -ne 'running'){Start-Sleep -Milliseconds 180}
    }until(($engine -and $job.Status -eq 'running') -or [datetime]::UtcNow -gt $deadline)
    if(!$job -or $job.Status -ne 'running' -or !$engine){throw 'No running task with a matching real child engine'}
    if($RetryBeforeClose){
        $originalId=$job.Id; $firstEngineId=$engine.ProcessId
        $null=UI @('invoke','CancelBatchButton')
        $deadline=[datetime]::UtcNow.AddSeconds(30)
        do{Start-Sleep -Milliseconds 150; $job=Tasks|Where-Object Id -eq $originalId}until($job.Status -eq 'canceled' -or [datetime]::UtcNow -gt $deadline)
        if($job.Status -ne 'canceled'){throw 'First attempt did not reach canceled'}
        $null=UI @('invoke','TasksItem'); $null=UI @('wait-for','Retry','-p','IsEnabled','--value','True','-t','10000'); $null=UI @('invoke','Retry','--type','Button')
        $deadline=[datetime]::UtcNow.AddSeconds(90)
        do{
            $job=Tasks|Where-Object Id -eq $originalId
            $engine=Get-CimInstance Win32_Process -Filter "ParentProcessId=$($app.Id)"|Where-Object {$_.Name -eq 'bs-roformer-infer.exe' -and $_.ProcessId -ne $firstEngineId}|Select-Object -First 1
            if(!$engine -or $job.Status -ne 'running'){Start-Sleep -Milliseconds 200}
        }until(($job.Status -eq 'running' -and $engine) -or [datetime]::UtcNow -gt $deadline)
        if(!$engine -or $job.Status -ne 'running'){throw 'Retry did not start a new engine for the same task'}
        $evidenceData.retried=$true
    }
    $evidenceData.taskId=$job.Id; $evidenceData.beforeCancel=$job.Status
    $children=@($engine)+@(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($engine.ProcessId)")
    $evidenceData.childrenBefore=@($children|Select-Object Name,ProcessId,CreationDate)
    $timer=[Diagnostics.Stopwatch]::StartNew()
    if($RetryBeforeClose){$null=UI @('invoke','Cancel','--type','Button')}else{$null=UI @('invoke','CancelBatchButton')}
    $evidenceData.cancelInvocationMs=$timer.ElapsedMilliseconds
    if(!$app.CloseMainWindow()){throw 'Normal close request not accepted'}
    if(!$app.WaitForExit(20000)){throw 'Cancel then close timed out'}
    $evidenceData.closeTotalMs=$timer.ElapsedMilliseconds; $evidenceData.exitCode=$app.ExitCode
    if($app.ExitCode){throw "Application exit code $($app.ExitCode)"}
    $left=@(foreach($child in $children){Get-CimInstance Win32_Process -Filter "ProcessId=$($child.ProcessId)"|Where-Object CreationDate -eq $child.CreationDate})
    if($left.Count){throw 'Observed engine descendants still running after exit'}
    $after=Tasks|Where-Object Id -eq $job.Id; $evidenceData.beforeReopen=$after.Status
    $app=LaunchQA; $null=UI @('wait-for','HomeItem','-t','45000'); $null=UI @('invoke','TasksItem')
    $null=UI @('screenshot','-o',(Join-Path $base 'reopened.png'))
    $read=Tasks|Where-Object Id -eq $job.Id; $evidenceData.afterReopen=$read.Status
    if($after.Status -ne 'canceled' -or $read.Status -ne 'canceled' -or @($read.OutputFiles|Where-Object {$_}).Count){throw 'Canceled task not durable or misreported output'}
    if(Test-Path "$state/Logs/crash.log"){throw 'Crash log found in fresh state'}
    $evidenceData.passed=$true
}catch{$evidenceData.error=$_.Exception.Message}
finally{
    if($app -and !$app.HasExited){if(!$app.CloseMainWindow() -or !$app.WaitForExit(20000)){$evidenceData.passed=$false; $evidenceData.cleanup='owned instance did not close normally'}}
    try { & winapp ui yield | Out-Null } finally { $env:WINAPP_UI_WORKFLOW_ID=$previousWorkflowId }
    $evidenceData|ConvertTo-Json -Depth 6|Set-Content "$base/result.json"
}
$evidenceData|ConvertTo-Json -Depth 6
if(!$evidenceData.passed){exit 1}
