# Compila a DLL nova e o comparador e roda lotes contra a DLL original.
# Um processo por lote: a original derruba o processo apos muitas chamadas (docs\pendencias.md).
param([int]$Lotes = 60, [int]$Casos = 50, [switch]$Cerquilha)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$saida = "$raiz\compilados\crypt"
foreach ($proj in 'dll\FVCSCrypt.dproj', 'teste\CryptTest.dproj') {
  & "$raiz\compila.ps1" -Dproj "$PSScriptRoot\$proj"
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
$total = 0; $dif = 0; $quedas = 0
$log = "$saida\comparacao.log"
Remove-Item $log -Force -ErrorAction SilentlyContinue
foreach ($semente in 1..$Lotes) {
  $linhas = & "$saida\CryptTest.exe" "$PSScriptRoot\FVCSCrypt.dll" "$saida\FVCSCrypt.dll" $semente $Casos $(if ($Cerquilha) { 'cerquilha' }) 2>&1
  "== semente $semente", $linhas | Add-Content $log
  $fim = $linhas | Where-Object { "$_" -match '^TOTAL (\d+) (\d+)' } | Select-Object -Last 1
  if ("$fim" -match '^TOTAL (\d+) (\d+)') { $total += [int]$Matches[1]; $dif += [int]$Matches[2] }
  else { $quedas++ }
}
"casos: $total | divergencias: $dif | lotes que cairam: $quedas de $Lotes"
"detalhes: $log"
exit 0
