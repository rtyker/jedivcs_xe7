#!/usr/bin/env bash
# start_docker_server.sh - Sobe o Oracle em Docker e o servidor JEDI VCS (JVCSSrv) no Wine.
#
# Resolve os pontos que impediam o servidor de subir:
#   - inicia/aguarda o container Oracle (padrao: oracle_jedi_vcs, porta 1528 -> 1521)
#   - garante um display X (usa o atual ou inicia Xvfb em :99)
#   - cria/atualiza um prefixo Wine GRAVAVEL (o prefixo em /mnt/hdauxiliar/wine_xe7
#     e somente leitura e faz o Instant Client entrar em loop tentando gravar diag/lock)
#   - liga o Instant Client via C:\app\instantclient_12_2
#   - reinicia o JVCSSrv.exe e espera a porta do servidor abrir
#
# Uso: ./start_docker_server.sh [--help]
#
# Variaveis opcionais (com padroes):
#   JVCS_ORACLE_CONTAINER  (oracle_jedi_vcs)
#   JVCS_ORACLE_PORT       (1528)
#   JVCS_WINE_PREFIX       (/tmp/opencode/wine_jvcsrv)
#   JVCS_INSTANTCLIENT_SRC (/mnt/hdauxiliar/wine_xe7/drive_c/app/instantclient_12_2)
#   JVCS_SERVER_PORT       (lido de compilados/JVCSSrv.ini, padrao 2106)
#   JVCS_SERVER_LOG        (/tmp/opencode/jvcsrv_wine.log)

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPILADOS="$PROJECT_ROOT/compilados"
SERVER_EXE="$COMPILADOS/JVCSSrv.exe"
SERVER_INI="$COMPILADOS/JVCSSrv.ini"

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  sed -n '2,24p' "$0"
  exit 0
fi

ORACLE_CONTAINER="${JVCS_ORACLE_CONTAINER:-oracle_jedi_vcs}"
ORACLE_IMAGE="${JVCS_ORACLE_IMAGE:-oracle/database:12.2.0.1-ee}"
ORACLE_PORT="${JVCS_ORACLE_PORT:-1528}"

RUNTIME_DIR="${JVCS_RUNTIME_DIR:-/tmp/opencode}"
WINE_PREFIX="${JVCS_WINE_PREFIX:-$RUNTIME_DIR/wine_jvcsrv}"
INSTANTCLIENT_SRC="${JVCS_INSTANTCLIENT_SRC:-/mnt/hdauxiliar/wine_xe7/drive_c/app/instantclient_12_2}"
SERVER_LOG="${JVCS_SERVER_LOG:-$RUNTIME_DIR/jvcsrv_wine.log}"
XVFB_LOG="${JVCS_XVFB_LOG:-$RUNTIME_DIR/xvfb99.log}"
WINEBOOT_LOG="${JVCS_WINEBOOT_LOG:-$RUNTIME_DIR/wineboot_jvcsrv.log}"

SERVER_PORT="${JVCS_SERVER_PORT:-}"
if [[ -z "$SERVER_PORT" && -f "$SERVER_INI" ]]; then
  SERVER_PORT="$(grep -i '^Oracle8 NativePort=' "$SERVER_INI" | tail -n 1 | cut -d= -f2 | tr -d ' \r\n' || true)"
fi
SERVER_PORT="${SERVER_PORT:-2106}"

mkdir -p "$RUNTIME_DIR"

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERRO: comando '$1' nao encontrado." >&2
    exit 1
  fi
}

ensure_oracle_container() {
  local status health waited
  if ! docker ps -a --format '{{.Names}}' | grep -Fxq "$ORACLE_CONTAINER"; then
    echo "ERRO: container Docker '$ORACLE_CONTAINER' nao existe." >&2
    echo "Crie-o antes com a imagem $ORACLE_IMAGE (mapeando a porta $ORACLE_PORT:1521)." >&2
    exit 1
  fi

  if docker ps --format '{{.Names}}' | grep -Fxq "$ORACLE_CONTAINER"; then
    echo "[1/4] Oracle Docker: $ORACLE_CONTAINER ja em execucao"
  else
    echo "[1/4] Iniciando container Oracle: $ORACLE_CONTAINER..."
    docker start "$ORACLE_CONTAINER" >/dev/null
  fi

  waited=0
  while (( waited < 180 )); do
    status="$(docker inspect -f '{{.State.Status}}' "$ORACLE_CONTAINER" 2>/dev/null || echo missing)"
    health="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$ORACLE_CONTAINER" 2>/dev/null || echo unknown)"
    if [[ "$status" == "running" && ( "$health" == "healthy" || "$health" == "none" ) ]]; then
      echo "      Oracle pronto (status=$status, health=$health)"
      return 0
    fi
    sleep 2
    waited=$((waited + 2))
  done

  echo "ERRO: container '$ORACLE_CONTAINER' nao ficou saudavel em 180s (status=$status, health=$health)." >&2
  docker logs --tail 40 "$ORACLE_CONTAINER" >&2 || true
  exit 1
}

ensure_display() {
  local display="${DISPLAY:-}" i
  if [[ -n "$display" ]] && xdpyinfo -display "$display" >/dev/null 2>&1; then
    export DISPLAY="$display"
    echo "[2/4] Display: $DISPLAY"
    return 0
  fi

  display=":99"
  if xdpyinfo -display "$display" >/dev/null 2>&1; then
    export DISPLAY="$display"
    echo "[2/4] Display: $DISPLAY (Xvfb existente)"
    return 0
  fi

  if ! command -v Xvfb >/dev/null 2>&1; then
    echo "ERRO: sem display X acessivel e 'Xvfb' nao instalado." >&2
    exit 1
  fi

  echo "[2/4] Iniciando Xvfb em $display..."
  setsid nohup Xvfb "$display" -screen 0 1280x1024x24 -nolisten tcp -ac >"$XVFB_LOG" 2>&1 </dev/null &
  disown 2>/dev/null || true

  for i in $(seq 1 50); do
    if xdpyinfo -display "$display" >/dev/null 2>&1; then
      export DISPLAY="$display"
      echo "      Display: $DISPLAY"
      return 0
    fi
    sleep 0.1
  done

  echo "ERRO: nao foi possivel iniciar Xvfb em $display. Log: $XVFB_LOG" >&2
  exit 1
}

ensure_wine_prefix() {
  local user_name
  if [[ ! -f "$INSTANTCLIENT_SRC/oci.dll" ]]; then
    echo "ERRO: Instant Client Oracle nao encontrado em $INSTANTCLIENT_SRC (falta oci.dll)." >&2
    exit 1
  fi

  echo "[3/4] Prefixo Wine gravavel: $WINE_PREFIX"
  mkdir -p "$WINE_PREFIX"

  if [[ ! -f "$WINE_PREFIX/system.reg" || ! -d "$WINE_PREFIX/drive_c/windows" ]]; then
    echo "      Criando prefixo Wine win32..."
    if ! WINEPREFIX="$WINE_PREFIX" WINEARCH=win32 WINEDEBUG=-all \
         WINEDLLOVERRIDES='mscoree,mshtml=' \
         wineboot -i >"$WINEBOOT_LOG" 2>&1; then
      echo "ERRO: falha ao criar o prefixo Wine. Log: $WINEBOOT_LOG" >&2
      tail -n 30 "$WINEBOOT_LOG" >&2 || true
      exit 1
    fi
  fi

  mkdir -p "$WINE_PREFIX/drive_c/app"
  ln -sfn "$INSTANTCLIENT_SRC" "$WINE_PREFIX/drive_c/app/instantclient_12_2"

  user_name="$(id -un)"
  mkdir -p "$WINE_PREFIX/drive_c/users/$user_name/Oracle/oradiag_$user_name"
}

stop_existing_server() {
  local pids i
  pids="$(pgrep -x JVCSSrv.exe 2>/dev/null || true)"
  [[ -z "$pids" ]] && return 0

  echo "      Encerrando JVCSSrv.exe anterior (PID: $pids)..."
  # shellcheck disable=SC2086
  kill $pids 2>/dev/null || true
  for i in $(seq 1 20); do
    pgrep -x JVCSSrv.exe >/dev/null 2>&1 || return 0
    sleep 0.25
  done

  pids="$(pgrep -x JVCSSrv.exe 2>/dev/null || true)"
  if [[ -n "$pids" ]]; then
    # shellcheck disable=SC2086
    kill -9 $pids 2>/dev/null || true
    sleep 0.5
  fi
}

start_server() {
  local waited=0 pid
  echo "[4/4] Iniciando JVCSSrv.exe na porta $SERVER_PORT..."
  stop_existing_server
  mkdir -p "$(dirname "$SERVER_LOG")"

  (
    cd "$COMPILADOS"
    export DISPLAY
    export WINEPREFIX="$WINE_PREFIX"
    export WINEARCH=win32
    export WINEDEBUG="${JVCS_WINEDEBUG:--all}"
    export WINEPATH='C:\app\instantclient_12_2'
    setsid nohup wine JVCSSrv.exe >"$SERVER_LOG" 2>&1 </dev/null &
    disown 2>/dev/null || true
  )

  while (( waited < 45 )); do
    if timeout 1 bash -c "echo > /dev/tcp/127.0.0.1/$SERVER_PORT" 2>/dev/null; then
      pid="$(pgrep -x JVCSSrv.exe | head -n 1 || true)"
      echo "      Servidor ouvindo em 127.0.0.1:$SERVER_PORT (PID: ${pid:-?})"
      echo "      Log: $SERVER_LOG"
      return 0
    fi

    if ! pgrep -x JVCSSrv.exe >/dev/null 2>&1; then
      echo "ERRO: JVCSSrv.exe terminou antes de abrir a porta $SERVER_PORT." >&2
      tail -n 40 "$SERVER_LOG" >&2 || true
      return 1
    fi
    sleep 1
    waited=$((waited + 1))
  done

  echo "ERRO: porta $SERVER_PORT nao abriu em 45s." >&2
  tail -n 40 "$SERVER_LOG" >&2 || true
  return 1
}

main() {
  require_cmd docker
  require_cmd wine
  require_cmd xdpyinfo
  require_cmd pgrep

  if [[ ! -x "$SERVER_EXE" ]]; then
    echo "ERRO: $SERVER_EXE nao encontrado. Compile antes: ./compile.sh Debug" >&2
    exit 1
  fi
  if [[ ! -f "$SERVER_INI" ]]; then
    echo "ERRO: $SERVER_INI nao encontrado." >&2
    exit 1
  fi

  echo "=== start_docker_server.sh: Oracle Docker + JVCSSrv (Wine) ==="
  ensure_oracle_container
  ensure_display
  ensure_wine_prefix
  start_server

  echo
  echo "Servidor JVCS pronto. Exemplo de teste com o console:"
  echo "  cd \"$COMPILADOS\" && DISPLAY=\"$DISPLAY\" WINEPREFIX=\"$WINE_PREFIX\" WINEDEBUG=-all wine jvcs.exe -listprojects"
}

main "$@"
