#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HLDS_DIR="$SERVER_DIR/hlds"
TS_DIR="$HLDS_DIR/ts"
MAP="${MAP:-rp_downtown_v4c_v2_goldsrc}"
PORT="${PORT:-27015}"
MAXPLAYERS="${MAXPLAYERS:-16}"
LOG_FILE="$SERVER_DIR/server.log"

exec > >(tee -a "$LOG_FILE") 2>&1
printf '[%s] Starting HLDS: game=ts map=%s port=%s maxplayers=%s\n' \
  "$(date '+%Y-%m-%dT%H:%M:%S%z')" "$MAP" "$PORT" "$MAXPLAYERS"

if [[ ! -x "$HLDS_DIR/hlds_run" ]]; then
  printf 'HLDS launcher is missing or not executable: %s\n' "$HLDS_DIR/hlds_run" >&2
  exit 1
fi

if [[ ! -f "$TS_DIR/liblist.gam" ]]; then
  printf 'The Specialists game files are not installed in %s\n' "$TS_DIR" >&2
  exit 1
fi

if [[ ! -f "$TS_DIR/maps/$MAP.bsp" ]]; then
  printf 'Map not found: %s/maps/%s.bsp\n' "$TS_DIR" "$MAP" >&2
  exit 1
fi

if [[ ! -d "$TS_DIR/dlls" ]] || ! find "$TS_DIR/dlls" -maxdepth 1 -type f -name '*.so' -print -quit | grep -q .; then
  printf 'No Linux game DLL found in %s/dlls\n' "$TS_DIR" >&2
  exit 1
fi

if [[ -f "$TS_DIR/dlls/ts.so" ]]; then
  if [[ -e "$TS_DIR/dlls/ts_i386.so" ]] \
    && ! cmp -s "$TS_DIR/dlls/ts.so" "$TS_DIR/dlls/ts_i386.so"; then
    printf 'TS Linux DLL aliases differ; refusing to replace %s\n' "$TS_DIR/dlls/ts_i386.so" >&2
    exit 1
  fi
  # Older stock HLDS loads ts.so while Metamod reports ts_i386.so to AMXX modules.
  ln -sfn ts.so "$TS_DIR/dlls/ts_i386.so"
fi

if ! mysqladmin --connect-timeout=2 --protocol=tcp -h 127.0.0.1 -u root ping --silent >/dev/null 2>&1; then
  printf 'MariaDB is not ready; attempting to start it before HLDS.\n'
  if [[ "$EUID" -eq 0 ]]; then
    if ! service mariadb start; then
      printf 'Could not start MariaDB. Start it manually, then rerun this script.\n' >&2
      exit 1
    fi
  elif command -v sudo >/dev/null 2>&1 && sudo -n true >/dev/null 2>&1; then
    if ! sudo -n service mariadb start; then
      printf 'Could not start MariaDB. Start it manually, then rerun this script.\n' >&2
      exit 1
    fi
  else
    printf 'MariaDB is unavailable and this user cannot start it; run with root or configure passwordless sudo.\n' >&2
    exit 1
  fi
fi

for attempt in {1..30}; do
  if mysqladmin --connect-timeout=2 --protocol=tcp -h 127.0.0.1 -u root ping --silent >/dev/null 2>&1; then
    printf 'MariaDB is ready for HarbuRP.\n'
    break
  fi
  if [[ "$attempt" -eq 30 ]]; then
    printf 'MariaDB did not become ready within 30 seconds; refusing to start HLDS.\n' >&2
    exit 1
  fi
  sleep 1
done

cd "$HLDS_DIR"
exec ./hlds_run \
  -game ts -nomaster +sv_lan 1 \
  +port "$PORT" +maxplayers "$MAXPLAYERS" \
  +map "$MAP"
