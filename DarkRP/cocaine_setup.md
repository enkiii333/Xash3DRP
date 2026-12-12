# Cocaine production setup (fictional, game-only)

## Files
- `HarbuRP_Cocaine.sma` (new)
- `HarbuRP_Contraband.sma` (updated: `/sell`, cocaine buyer menu)
- `TS_ToolWeapons.sma` (updated: physgun/remover support for `hrp_coke_*`, new native `HarbuRP_ForgetObject`)
- `cocaine_items.sql` (items 902/903/904, see the note inside)

## Install
1. Copy the 7 models (plant_pot, stove_1, mex_pan, w_gascan, coke_bag, coke_box, coke_stack .mdl) from
   `models/player/DarkRP Props/` to `models/darkrp_props/` in both
   `server/hlds/ts/` and `DarkRP/dmrp/`. Keep `sprites/flame.spr` and
   `sound/physcannon_drop.wav` in `DarkRP/dmrp/` as well.
2. Run `./rebuild-zip.sh`, bump the archive version in
   `src/services/xash-loader.ts` (`DMRP_ARCHIVE_URL`), then run `npm run build`.
3. Compile (from the scripting folder):
   `./amxxpc HarbuRP_Cocaine.sma -iinclude -o../plugins/HarbuRP_Cocaine.amxx` (same for HarbuRP_Contraband and TS_ToolWeapons).
4. `plugins.ini`: load `TS_ToolWeapons.amxx` BEFORE `HarbuRP_Cocaine.amxx` (it provides a native), then `HarbuRP_Cocaine.amxx`.
5. Apply the item rows (`cocaine_items.sql`).
6. Raise `rp_walletlimit` (default 5000): a box pays $20,000 and a stack $60,000. The buyer refuses the sale if the wallet can't take the full payment.

## Q menu "Entities" button (QMenu.vue was not provided)
The plugin prints `[MAFIAJOB] 1` (or `0`) to the player's console. Show these extra entries only when it's 1; each button runs a console command:

| Label | Command |
|---|---|
| Cocaine Plant ($1000) | `arp_spawncoke plantpot` |
| Stove ($1000) | `arp_spawncoke stove` |
| Stove Pot ($1000) | `arp_spawncoke pan` |
| Gasoline ($1000) | `arp_spawncoke gasoline` |

Parse it the same way you parse `[TOOLMODE]`. Even without the front-end gate, the server only lets Mafia buy.

## How it plays
Plant -> into pot (pot glows green). Gas can -> into stove (up to 3). Full pot on fuelled stove -> cooks 30 s (up to 3 pots, 1 gas each), HUD countdown. Pot returns empty; 1-3 bags / 1 box / 1 stack drops beside the stove. E or physgun to take; `/sell` at the Shady Buyer.

## Cvars
`drp_coke_cooktime 30`, `drp_coke_chance_bag/box/stack 70/25/5` (weights), `drp_coke_price_plant/stove/pan/gas 1000`,
`drp_coke_limit_*` (per-player spawn caps), `drp_coke_sell_bag/box/stack 4000/20000/60000`, `drp_coke_item_bag/box/stack 902/903/904`,
`drp_coke_margin 8` (how close counts as "in/on"), `drp_coke_spawn_dist 58`, `drp_coke_zoffset 0`, `drp_coke_flame_z 34`, `drp_coke_pickup_mafia 0`.

## Caveats
- Not compiled (no compiler here). Check the compile output first.
- The HUD timer uses channel 4, which is what the keypad cracker's code actually uses (not 3).
- Collision box sizes (`BOUNDS` table) and flame height are guesses; tune them if models sink, float or the flame is misplaced.
- Lifting a cooking pot off the stove cancels the cook and the gas is lost.
- Drop odds (70/25/5) are my choice; change the weights as you like.
