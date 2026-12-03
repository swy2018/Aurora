param([Parameter(Mandatory)][string]$Installer,[Parameter(Mandatory)][string]$Version)
# Deliberately limited to a disposable hosted runner: never downgrade a user's installation.
if($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or $env:RUNNER_OS -ne 'Windows'){throw 'Disposable hosted Windows runner required'}
$candidate=(Resolve-Path -LiteralPath $Installer -ErrorAction Stop).Path
$ErrorActionPreference = 'Stop'
$testRoot = Join-Path $env:RUNNER_TEMP 'AuroraUpgradeQA'
if (Test-Path $testRoot) { throw 'Fresh evidence directory required' }
$install = Join-Path $testRoot 'Installed'
$state = Join-Path $testRoot 'State'
$models = Join-Path $state 'Models'
$outputs = Join-Path $state 'Output'
$projects = Join-Path $state 'Projects'
$null = New-Item -Type Directory -Path $models,$outputs,$projects -Force
$vk='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{B8D7DD9A-AFCB-4E3B-96EA-95F67743578A}_is1'
if ((Test-Path $vk) -or (Get-Process -Name 'Aurora Audio Studio' -ErrorAction SilentlyContinue)) { throw 'Unexpected existing Aurora' }
$exe = Join-Path $install 'Aurora Audio Studio.exe'
$env:AURORA_DATA_ROOT=$state
function Setup([string]$ver,[string]$hash,[bool]$first) {
    if($first){
        $name="Aurora-Audio-Studio-$ver-Setup-x64.exe"
        $package=Join-Path $testRoot $name
        curl.exe --fail --location --silent --show-error --noproxy '*' --max-time 300 --output $package "https://github.com/swy2018/Aurora-Audio-Studio/releases/download/v$ver/$name"
        if($LASTEXITCODE -or (Get-FileHash $package).Hash -ne $hash){throw "Published baseline hash mismatch: $ver"}
    } else { $package=$candidate }
    $flags=@('/VERYSILENT','/SP-','/SUPPRESSMSGBOXES','/NORESTART',"/LOG=`"$testRoot/$ver.log`"")
    if($first){$flags+="/DIR=`"$install`""} else {$flags+='/KEEPUSERDATA'}
    $p=Start-Process -FilePath $package -ArgumentList $flags -Wait -PassThru -WindowStyle Hidden
    if($p.ExitCode -ne 0 -or !(Test-Path $exe)){throw "Installer $ver exit $($p.ExitCode) or wrong destination"}
    $pe=(Get-Item $exe).VersionInfo.ProductVersion.Trim().Split('+')[0]
    $reg=Get-ItemProperty -LiteralPath $vk
    if($pe -ne $ver -or $reg.DisplayVersion -ne $ver -or $reg.InstallLocation.TrimEnd('\') -ne $install){throw "Installed identity mismatch: $pe / $($reg.DisplayVersion) / $($reg.InstallLocation)"}
    "PASS installed $pe; registry version $($reg.DisplayVersion); same install location = $install"
}
function WindowCheck([string]$ver){
    $pi=[Diagnostics.ProcessStartInfo]::new($exe); $pi.UseShellExecute=$false
    $p=[Diagnostics.Process]::Start($pi)
    $limit=[datetime]::UtcNow.AddSeconds(50)
    do{Start-Sleep -Milliseconds 250; $p.Refresh(); if($p.HasExited){throw "$ver exited before showing its window: $($p.ExitCode)"}}until(($p.MainWindowHandle -ne 0 -and $p.MainWindowTitle -match 'Aurora' -and $p.Responding) -or [datetime]::UtcNow -gt $limit)
    if($p.MainWindowHandle -eq 0 -or !$p.Responding -or $p.MainWindowTitle -notmatch 'Aurora'){throw "No responsive Aurora $ver window"}
    "PASS responsive $ver; PID $($p.Id); window $($p.MainWindowTitle)"
    if(!$p.CloseMainWindow() -or !$p.WaitForExit(20000)){throw "$ver did not close normally"}
}
function Digest([string]$p) { (Get-FileHash -LiteralPath $p).Hash }
@{Language='en-US';AutoCheckAppUpdates=$false;AutoCheckModelUpdates=$false;LocalAiRoot=$models;OutputRoot=$outputs;ProjectsRoot=$projects;AppUpdateChannel='beta'} | ConvertTo-Json | Set-Content "$state/settings.json"
Setup '2.0.1' 'e9066c7626ad9cdebdbd6ab6cbb3e0acb14dab8657b2782d075af01b3397d058' $true
WindowCheck '2.0.1'
$markers=@("$models/model.marker","$outputs/output.marker","$projects/project.marker")
foreach($file in $markers){[IO.File]::WriteAllText($file,[guid]::NewGuid().ToString())}
$prior=@{}; foreach($file in $markers+@("$state/settings.json")){$prior[$file]=Digest $file}
Setup $Version '' $false
foreach($file in $prior.Keys){if((Digest $file) -ne $prior[$file]){throw "Upgrade changed $file"}}
WindowCheck $Version
foreach($file in $markers){if((Digest $file) -ne $prior[$file]){throw "Relaunch changed $file"}}
$read=Get-Content "$state/settings.json" -Raw|ConvertFrom-Json
if($read.LocalAiRoot -ne $models -or $read.OutputRoot -ne $outputs -or $read.ProjectsRoot -ne $projects -or $read.AppUpdateChannel -ne 'beta'){throw 'Settings lost after relaunch'}
"PASS hosted Windows: 2.0.1 -> $Version in-place, both windows responsive, settings and three markers preserved. Not an in-app update, UAC or dependency-free first install."
