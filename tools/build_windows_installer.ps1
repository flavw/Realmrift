param(
  [string]$ReleaseDirectory = (Join-Path $PSScriptRoot '../builds/itch')
)
$ErrorActionPreference = 'Stop'
$release = (Resolve-Path $ReleaseDirectory).Path
$compiler = Join-Path $env:SystemRoot 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
$source = Join-Path $PSScriptRoot 'RealmriftInstaller.cs'
$work = Join-Path $release '..\installer-work'
New-Item -ItemType Directory -Path $work -Force | Out-Null
$work = (Resolve-Path $work).Path
$uninstall = Join-Path $work 'Uninstall-Realmrift.exe'
$argsCommon = @('/nologo','/target:winexe','/platform:x64','/optimize+','/reference:System.Windows.Forms.dll')
& $compiler @argsCommon /define:REALMRIFT_UNINSTALLER "/out:$uninstall" $source
if ($LASTEXITCODE -ne 0) { throw 'Could not compile the uninstaller.' }
$files = @((Join-Path $release 'Realmrift.exe'),(Join-Path $release 'Third-Party-Notices.txt'),$uninstall)
$zip = Join-Path $work 'payload.zip'
Compress-Archive -LiteralPath $files -DestinationPath $zip -CompressionLevel Optimal -Force
$installer = Join-Path $release 'Realmrift-Setup.exe'
& $compiler @argsCommon /reference:Microsoft.CSharp.dll /reference:System.IO.Compression.dll "/resource:$zip,Realmrift.Payload" "/out:$installer" $source
if ($LASTEXITCODE -ne 0) { throw 'Could not compile Realmrift Setup.' }
Get-Item -LiteralPath $installer
