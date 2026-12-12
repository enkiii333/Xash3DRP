#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HLDS_DIR="$SERVER_DIR/hlds"
TS_DIR="$HLDS_DIR/ts"
DARKRP_DIR="$(cd -- "$SERVER_DIR/../DarkRP" && pwd)"
MAP="${MAP:-rp_downtown_v4c_v2_goldsrc}"
FAILED=0

check_file() {
  if [[ -f "$1" ]]; then
    printf 'OK      %s\n' "$1"
  else
    printf 'MISSING %s\n' "$1"
    FAILED=1
  fi
}

check_file "$HLDS_DIR/hlds_run"
check_file "$HLDS_DIR/hlds_linux"
check_file "$HLDS_DIR/valve/gfx.wad"
check_file "$TS_DIR/liblist.gam"
check_file "$TS_DIR/maps/$MAP.bsp"

for asset in \
  models/hwrp/w_backpack.mdl \
  models/hwrp/money.mdl \
  models/player/Kilo/Kilo.mdl \
  models/player/Ray-Nohelm/Ray-Nohelm.mdl \
  models/player/NikolaiV/NikolaiV.mdl \
  models/player/ChineseWorker/ChineseWorker.mdl \
  models/player/RepuTenguR/RepuTenguR.mdl \
  models/v_gold.mdl \
  models/p_gold.mdl \
  models/w_gold.mdl \
  models/w_toolgun.mdl \
  models/darkrp_props/bitminer_1.mdl \
  models/darkrp_props/bitminer_2.mdl \
  models/darkrp_props/bitminer_3.mdl \
  models/darkrp_props/bitminer_rack.mdl \
  models/darkrp_props/generator.mdl \
  models/darkrp_props/bitminer_plug_1.mdl \
  models/darkrp_props/bitminer_plug_2.mdl \
  models/darkrp_props/bitminer_plug_3.mdl \
  models/darkrp_props/plant_pot.mdl \
  models/darkrp_props/stove_1.mdl \
  models/darkrp_props/mex_pan.mdl \
  models/darkrp_props/w_gascan.mdl \
  models/darkrp_props/coke_bag.mdl \
  models/darkrp_props/coke_box.mdl \
  models/darkrp_props/coke_stack.mdl \
  sprites/ts_textscreen.spr \
  sprites/blueflare1.spr \
  sprites/laserbeam.spr \
  sprites/flame.spr; do
  check_file "$TS_DIR/$asset"
  check_file "$DARKRP_DIR/dmrp/$asset"
done

if [[ -d "$TS_DIR/dlls" ]] && find "$TS_DIR/dlls" -maxdepth 1 -type f -name '*.so' -print -quit | grep -q .; then
  printf 'OK      Linux game DLL in %s/dlls\n' "$TS_DIR"
else
  printf 'MISSING Linux game DLL in %s/dlls\n' "$TS_DIR"
  FAILED=1
fi

check_file "$TS_DIR/addons/metamod/dlls/metamod.so"
check_file "$TS_DIR/addons/amxmodx/scripting/amxxpc"

if curl -fsS --max-time 2 http://127.0.0.1:27017/health >/dev/null; then
  printf 'OK      WebSocket bridge at 127.0.0.1:27017\n'
else
  printf 'NOT RUN WebSocket bridge at 127.0.0.1:27017\n'
  FAILED=1
fi

if [[ "$FAILED" -ne 0 ]]; then
  printf '\nServer prerequisites are incomplete or services are not running.\n' >&2
  exit 1
fi

printf '\nServer files and bridge are ready.\n'
