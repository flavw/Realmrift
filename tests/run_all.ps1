# Executa todos os testes tests/test_*.gd em modo headless.
# Uso: powershell -File tests\run_all.ps1 [-Godot caminho\godot_console.exe] [-Filter padrao] [-TimeoutSec 180]
param(
  [string]$Godot = $(if ($env:GODOT) { $env:GODOT } else { "godot" }),
  [string]$Filter = "test_*.gd",
  [int]$TimeoutSec = 45
)
$project = Split-Path $PSScriptRoot -Parent
$tests = Get-ChildItem $PSScriptRoot -Recurse -File -Filter $Filter | Where-Object Name -like "test_*.gd" | Sort-Object FullName
$failed = @(); $i = 0
foreach ($t in $tests) {
  $i++
  $rel = $t.FullName.Substring($PSScriptRoot.Length + 1).Replace('\', '/')
  $out = [IO.Path]::GetTempFileName()
  $p = Start-Process -FilePath $Godot -ArgumentList @("--headless","--path","`"$project`"","--script","res://tests/$rel") `
        -RedirectStandardOutput $out -RedirectStandardError "$out.err" -NoNewWindow -PassThru
  if (-not $p.WaitForExit($TimeoutSec * 1000)) { $p.Kill(); $status = "TIMEOUT" }
  else {
    $text = (Get-Content $out -Raw -ErrorAction SilentlyContinue) + (Get-Content "$out.err" -Raw -ErrorAction SilentlyContinue)
    $bad = $p.ExitCode -ne 0 -or $text -match 'SCRIPT ERROR|Assertion failed|Parse Error|^ERROR:'
    $status = if ($bad) { "FALHOU" } else { "ok" }
  }
  Remove-Item $out, "$out.err" -ErrorAction SilentlyContinue
  Write-Host ("[{0}/{1}] {2,-8} {3}" -f $i, $tests.Count, $status, $t.Name)
  if ($status -ne "ok") { $failed += $t.Name }
}
Write-Host ""
if ($failed.Count) { Write-Host "Falhas ($($failed.Count)): $($failed -join ', ')"; exit 1 }
Write-Host "Todos os $($tests.Count) testes passaram."

