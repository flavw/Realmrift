param(
  [string]$Godot = (Join-Path $PSScriptRoot '../../Godot_v4.7.2-stable_win64_console.exe'),
  [string]$OutputDirectory = (Join-Path $PSScriptRoot '../builds/itch-v0.1.1')
)

$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$engine = (Resolve-Path $Godot).Path
$stagingRoot = Join-Path $project '.local/release-tools'
$stage = Join-Path $stagingRoot ('project-'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage,$OutputDirectory -Force | Out-Null
$output = (Resolve-Path $OutputDirectory).Path
$web = Join-Path $output 'web'
New-Item -ItemType Directory -Path $web -Force | Out-Null

foreach ($name in @('assets','cards','localization','scripts')) {
  Copy-Item -LiteralPath (Join-Path $project $name) -Destination $stage -Recurse
}
Get-ChildItem -LiteralPath $project -File | Where-Object {
  $_.Extension -eq '.tscn' -or $_.Name -in @('project.godot','export_presets.cfg','MANUAL.txt','CREDITS.md')
} | Copy-Item -Destination $stage
# Web distribution uses compressed textures, leaving the project originals alone.
Get-ChildItem -LiteralPath (Join-Path $stage 'assets') -Recurse -File | Where-Object {
  $_.Name -match '\.(webp|png|jpe?g)\.import$'
} | ForEach-Object {
  $settings = [IO.File]::ReadAllText($_.FullName)
  $settings = $settings -replace '(?m)^compress/mode=0\r?$','compress/mode=1'
  $settings = $settings -replace '(?m)^compress/lossy_quality=0.7\r?$','compress/lossy_quality=0.86'
  [IO.File]::WriteAllText($_.FullName,$settings,[Text.UTF8Encoding]::new($false))
}

function Invoke-Godot([string]$LogName,[string[]]$Options) {
  $log = Join-Path $stagingRoot $LogName
  & $engine --headless --path $stage @Options *> $log
  if ($LASTEXITCODE -ne 0) {
    Get-Content -LiteralPath $log -Tail 30
    throw "Godot failed: $LogName"
  }
}
Invoke-Godot 'import-current.log' @('--editor','--import')
$executable = Join-Path $output 'Realmrift.exe'
Invoke-Godot 'export-current-windows.log' @('--export-release','Windows Desktop',$executable)
Invoke-Godot 'export-current-web.log' @('--export-release','Web',(Join-Path $web 'index.html'))
if ((Get-Item -LiteralPath (Join-Path $web 'index.pck')).Length -ge 200000000) {
  throw 'The web data file is over the itch.io per-file limit.'
}
$notices = Join-Path $output 'Third-Party-Notices.txt'
$noticeTask = Join-Path $PSScriptRoot 'write_release_notices.gd'
Invoke-Godot 'notices-current.log' @('--script',$noticeTask,'--',$notices)
Copy-Item -LiteralPath $notices -Destination $web -Force
Compress-Archive -Path (Join-Path $web '*') -DestinationPath (Join-Path $output 'Realmrift-Web-0.1.1.zip') -CompressionLevel Optimal -Force
Compress-Archive -LiteralPath @($executable,$notices) -DestinationPath (Join-Path $output 'Realmrift-Portable-Windows-0.1.1.zip') -CompressionLevel Optimal -Force
& (Join-Path $PSScriptRoot 'build_windows_installer.ps1') -ReleaseDirectory $output
Get-ChildItem -LiteralPath $output -File | Select-Object Name,Length
