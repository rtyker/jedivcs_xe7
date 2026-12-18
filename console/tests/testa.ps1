# Compila e roda os testes do console que nao precisam de servidor.
# Mesmos caminhos que o compila.ps1 usa para o console (Library Path da IDE + pastas do projeto).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$bds  = 'C:\Program Files (x86)\Embarcadero\Studio\15.0'
$out  = "$root\compilados\tests"
New-Item -ItemType Directory -Force "$out\dcu" | Out-Null
Remove-Item "$out\dcu\*.dcu" -Force -ErrorAction SilentlyContinue
$common = [regex]::Match((Get-Content "$bds\bin\rsvars.bat" -Raw), '(?im)^\s*@?SET\s+BDSCOMMONDIR=(.+?)\s*$').Groups[1].Value
$lib = (Get-ItemProperty 'HKCU:\Software\Embarcadero\BDS\15.0\Library\Win32').'Search Path'
$lib = [regex]::Replace($lib, '\$\((\w+)\)', { param($m) @{ BDS = $bds; BDSLIB = "$bds\lib"; BDSCOMMONDIR = $common; Platform = 'Win32' }[$m.Groups[1].Value] })
$paths = "$root\console;$root\components;$root\common;$root\crypt;$lib"
& "$bds\bin\dcc32.exe" -B -Q '-NSVcl;System;System.Win;Xml;Data;Datasnap;Web;Soap;Winapi' "-U$paths" "-I$paths" "-R$paths" "-E$out" "-NU$out\dcu" -DWINDOWS "$PSScriptRoot\ConsoleTests.dpr" 2>&1 |
  Where-Object { $_ -match '(Error|Fatal)' } | ForEach-Object { Write-Host $_ }
if ($LASTEXITCODE -ne 0) { throw 'Compilacao dos testes falhou.' }
Copy-Item "$root\crypt\FVCSCrypt.dll" $out -Force
& "$out\ConsoleTests.exe"
exit $LASTEXITCODE