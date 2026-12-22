#!/usr/bin/env bash
# compile.sh - Builda o servidor JVCS (JVCSSrv) no Delphi XE7 via Wine.
# Uso: ./compile.sh [Debug|Release]
#
# Requisitos:
#   - Wine com Delphi XE7 instalado em /mnt/hdauxiliar/wine_xe7
#   - Componentes JVCL/JCL/SynEdit em C:\componentes\xe7 (dentro do wine_xe7)
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${1:-Debug}"
WINE_PREFIX="/mnt/hdauxiliar/wine_xe7"
BDS_ROOT="C:\Program Files\Embarcadero\Studio\15.0"
DCC32="$BDS_ROOT\bin\DCC32.EXE"

# Diretorio de saida (espelha o compila.ps1: compilados/)
OUTPUT_DIR="$PROJECT_ROOT/compilados"
DCU_DIR="$OUTPUT_DIR/dcu/server"

# Componentes XE7 (mesmo do compila.ps1 / JVCSSrv.dproj)
COMP_XE7="C:\componentes\xe7"

if [[ ! -f "$WINE_PREFIX/drive_c/Program Files/Embarcadero/Studio/15.0/bin/DCC32.EXE" ]]; then
    echo "ERRO: Delphi XE7 nao encontrado em $WINE_PREFIX"
    exit 1
fi

export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win32
export WINEDEBUG=-all

echo "=== compile.sh: JVCSSrv (Delphi XE7 via Wine) ==="
echo "Projeto:  server/JVCSSrv.dproj"
echo "Config:   $CONFIG"
echo "WINEPREFIX: $WINE_PREFIX"
echo "Saida:    $OUTPUT_DIR"
echo ""

# Cria diretorios de saida
mkdir -p "$OUTPUT_DIR" "$DCU_DIR"

# Limpa DCUs antigos (relogio do drive T: adiantado pode impedir recompilação)
rm -f "$DCU_DIR"/*.dcu 2>/dev/null || true

# Converte caminhos Unix -> Windows via winepath
OUTPUT_DIR_WIN=$(winepath -w "$OUTPUT_DIR" 2>/dev/null || echo "Z:${OUTPUT_DIR//\//\\}")
DCU_DIR_WIN=$(winepath -w "$DCU_DIR" 2>/dev/null || echo "Z:${DCU_DIR//\//\\}")
PROJECT_DIR_WIN=$(winepath -w "$PROJECT_ROOT/server" 2>/dev/null || echo "Z:${PROJECT_ROOT//\//\\}/server")
COMMON_DIR_WIN=$(winepath -w "$PROJECT_ROOT/common" 2>/dev/null || echo "Z:${PROJECT_ROOT//\//\\}/common")
CRYPT_DIR_WIN=$(winepath -w "$PROJECT_ROOT/crypt" 2>/dev/null || echo "Z:${PROJECT_ROOT//\//\\}/crypt")
CRYPT_DLL_DIR_WIN=$(winepath -w "$PROJECT_ROOT/crypt/dll" 2>/dev/null || echo "Z:${PROJECT_ROOT//\//\\}/crypt/dll")
COMPONENTS_DIR_WIN=$(winepath -w "$PROJECT_ROOT/components" 2>/dev/null || echo "Z:${PROJECT_ROOT//\//\\}/components")

# Search Path do projeto (mesmo do JVCSSrv.dproj)
UNIT_SEARCH_PATH="$PROJECT_DIR_WIN;$COMMON_DIR_WIN;$CRYPT_DIR_WIN;$CRYPT_DLL_DIR_WIN;$COMPONENTS_DIR_WIN;$COMP_XE7\JVCL349CompleteJCL27-Build5676\dcu;$COMP_XE7\JVCL349CompleteJCL27-Build5676\jcl\source\common;$COMP_XE7\JVCL349CompleteJCL27-Build5676\jcl\source\windows;$COMP_XE7\JVCL349CompleteJCL27-Build5676\jcl\source\include;$COMP_XE7\JVCL349CompleteJCL27-Build5676\jcl\source\include\jedi"

# Include Path
INCLUDE_PATH="$PROJECT_DIR_WIN;$COMP_XE7\JVCL349CompleteJCL27-Build5676\jcl\source\include;$COMP_XE7\JVCL349CompleteJCL27-Build5676\jcl\source\include\jedi;.;"

# Define por projeto (mesmo do JVCSSrv.dproj)
DEFINES="WINDOWS;ORACLESRV;SRVCRYPTINTERNAL"
if [[ "$CONFIG" == "Release" ]]; then
    DEFINES="$DEFINES;RELEASE"
else
    DEFINES="$DEFINES;DEBUG"
fi

# Monta arquivo .cfg temporario para o DCC32
CFG_FILE="/tmp/jvcssrv_$$.cfg"
cat > "$CFG_FILE" <<CFGEOF
-B
-Q
-NS"Vcl;System;System.Win;Xml;Data;Datasnap;Web;Soap;Winapi;"
-U"$UNIT_SEARCH_PATH"
-I"$INCLUDE_PATH"
-R"$INCLUDE_PATH"
-E"$OUTPUT_DIR_WIN"
-NU"$DCU_DIR_WIN"
-A"Generics.Collections=System.Generics.Collections;Generics.Defaults=System.Generics.Defaults;WinTypes=Winapi.Windows;WinProcs=Winapi.Windows;DbiTypes=BDE;DbiProcs=BDE;DbiErrs=BDE"
-D"$DEFINES"
CFGEOF

echo "=== Config DCC32 ==="
cat "$CFG_FILE"
echo ""

# Executa a compilacao
cd "$PROJECT_ROOT/server"
set +e
wine "$DCC32" @"$CFG_FILE" JVCSSrv.dpr 2>&1 | tee "$OUTPUT_DIR/build.log"
DCC32_EXIT=${PIPESTATUS[0]}
set -e

rm -f "$CFG_FILE"

echo ""
if [[ $DCC32_EXIT -eq 0 ]]; then
    echo "=== BUILD SUCCESS (DCC32 XE7) ==="
    ls -la "$OUTPUT_DIR/JVCSSrv.exe" 2>/dev/null || true
    exit 0
else
    echo "=== BUILD FAILED (exit $DCC32_EXIT) ==="
    echo "Log: $OUTPUT_DIR/build.log"
    exit $DCC32_EXIT
fi
