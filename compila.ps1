# Compila um .dproj com o que a IDE do Delphi XE7 enxerga, e nada mais:
#   - Library Path da IDE (registro)
#   - blocos do .dproj que a propria IDE mantem (antes de <ProjectExtensions>).
#     PropertyGroup colado depois disso vale para o msbuild, mas a IDE nao usa: e ignorado e avisado.
# Se faltar um caminho na IDE, o erro aparece aqui tambem.
param(
  [string]$Dproj  = "$PSScriptRoot\client\gui\Jedivcs.dproj",
  [string]$Config,
  [string]$Output
)
$ErrorActionPreference = 'Stop'
$bds     = 'C:\Program Files (x86)\Embarcadero\Studio\15.0'
$Dproj   = (Resolve-Path $Dproj).Path
$projDir = Split-Path -Parent $Dproj

$common = [regex]::Match((Get-Content "$bds\bin\rsvars.bat" -Raw), '(?im)^\s*@?SET\s+BDSCOMMONDIR=(.+?)\s*$').Groups[1].Value
if (-not $common) { throw 'BDSCOMMONDIR nao encontrado no rsvars.bat' }
$props = @{ BDS = $bds; BDSLIB = "$bds\lib"; BDSCOMMONDIR = $common; Platform = 'Win32' }
function Expand-Macro([string]$text) {
  [regex]::Replace($text, '\$\((\w+)\)', { param($m) [string]$props[$m.Groups[1].Value] })
}
function Split-List([string]$text) { @($text -split ';' | Where-Object { $_ } | Select-Object -Unique) }

# --- .dproj, so os blocos da IDE
[xml]$xml = Get-Content $Dproj -Raw
$groups = @(); $ignored = @(); $afterExt = $false
foreach ($node in $xml.Project.ChildNodes) {
  if ($node.LocalName -eq 'ProjectExtensions') { $afterExt = $true }
  elseif ($node.LocalName -eq 'PropertyGroup') { if ($afterExt) { $ignored += $node } else { $groups += $node } }
}
if (-not $Config) { $Config = $groups[0].SelectSingleNode("*[local-name()='Config']").InnerText }
$active = @('Base', 'Base_Win32')
foreach ($g in $groups) {
  if ($g.GetAttribute('Condition') -match "'\$\(Config\)'=='$Config' or '\$\((Cfg_\d+)\)'") { $active += $Matches[1] }
}
foreach ($g in $groups) {
  if ($g.GetAttribute('Condition') -match "^'\$\((\w+)\)'!=''$" -and $active -contains $Matches[1]) {
    foreach ($p in $g.ChildNodes) { if ($p.NodeType -eq 'Element') { $props[$p.LocalName] = Expand-Macro $p.InnerText } }
  }
}
$main = $groups[0].SelectSingleNode("*[local-name()='MainSource']").InnerText
$appType = $groups[0].SelectSingleNode("*[local-name()='AppType']").InnerText

# --- saida: -Output, senao a que o .dproj define, como a IDE
if (-not $Output) {
  $Output = if ($props.DCC_ExeOutput) { [IO.Path]::GetFullPath([IO.Path]::Combine($projDir, $props.DCC_ExeOutput)) }
            else { "$PSScriptRoot\compilados" }
}
$dcu = "$Output\dcu\$(Split-Path -Leaf $projDir)"
New-Item -ItemType Directory -Force $dcu | Out-Null
# .dcu antigos sao apagados: com o relogio do disco adiantado o -B deixa de recompila-los
Remove-Item "$dcu\*.dcu" -Force
# pastas que os .cfg dos demais subprojetos esperam encontrar
foreach ($n in 'console', 'server', 'diff', 'dll') { New-Item -ItemType Directory -Force "$PSScriptRoot\compilados\dcu\$n" | Out-Null }

# --- caminhos: pasta do projeto, Search Path do projeto, Library Path da IDE
$library = Expand-Macro (Get-ItemProperty 'HKCU:\Software\Embarcadero\BDS\15.0\Library\Win32').'Search Path'
$units   = Split-List "$projDir;$($props.DCC_UnitSearchPath);$library"
$incs    = Split-List "$projDir;$($props.DCC_IncludePath);$($props.DCC_UnitSearchPath);$library"

$dccArgs = @('-B', '-Q', "-NS$($props.DCC_Namespace)", "-U$($units -join ';')", "-I$($incs -join ';')",
  "-R$($incs -join ';')", "-E$Output", "-NU$dcu",
  '-AGenerics.Collections=System.Generics.Collections;Generics.Defaults=System.Generics.Defaults;WinTypes=Winapi.Windows;WinProcs=Winapi.Windows;DbiTypes=BDE;DbiProcs=BDE;DbiErrs=BDE')
if ($props.DCC_Define) { $dccArgs += "-D$((Split-List $props.DCC_Define) -join ';')" }
if ($props.DCC_Optimize -eq 'false') { $dccArgs += '-$O-' }
if ($props.DCC_GenerateStackFrames -eq 'true') { $dccArgs += '-$W+' }

Write-Host "$main | $Config | Win32 | defines: $($props.DCC_Define)"
Write-Host "Search Path do projeto (visto pela IDE): $(if ($props.DCC_UnitSearchPath) { $props.DCC_UnitSearchPath } else { '(vazio)' })"
if ($ignored) { Write-Host "AVISO: $($ignored.Count) PropertyGroup depois de <ProjectExtensions>, ignorado." -ForegroundColor Yellow }

Push-Location $projDir
try {
  & "$bds\bin\dcc32.exe" @dccArgs $main | Tee-Object -FilePath "$Output\build.log" |
    Where-Object { $_ -match '(Error|Fatal): ' }
  $code = $LASTEXITCODE
} finally { Pop-Location }

if ($code -eq 0) {
  # os clientes precisam da DLL original ao lado do exe; a saida de crypt\ nao pode ser sobrescrita por ela
  if ($projDir -notlike "$PSScriptRoot\crypt\*") { Copy-Item "$PSScriptRoot\crypt\FVCSCrypt.dll" $Output -Force }
  $ext = if ($appType -eq 'Library') { 'dll' } else { 'exe' }
  Write-Host "OK: $Output\$([IO.Path]::ChangeExtension($main, $ext))" -ForegroundColor Green
}
else { Write-Host "FALHOU (exit $code). Log: $Output\build.log" -ForegroundColor Red }
exit $code
