![alt text](images.jpg)

# Beginner's guide to managing this game

This project runs **The Specialists (`ts`)** on
**`rp_downtown_v4c_v2_goldsrc`**. This page
has lots of detail, so start with the guides below and follow the steps in
order. Paths are case-sensitive: type folder and file names exactly as shown.

### Find a tutorial

- [Starting the Server](#tutorial-starting-the-server)
- [Rebuild the browser files](#quick-guide-rebuild-after-a-change)
- [Add a sound](#tutorial-add-a-sound)
- [Add a prop to the Q menu](#tutorial-add-a-prop-to-the-q-menu)
- [Compile a server plugin](#tutorial-compile-and-load-a-server-plugin)
- [Customize a job's spawn loadout](#tutorial-customize-a-jobs-spawn-loadout)
- [Add a toolgun mode and show it in the Q menu](#tutorial-add-a-toolgun-mode)
- [Stack props with Stacker](#tutorial-stack-props-with-stacker)
- [Set up Buttons and Fading Doors](#tutorial-set-up-buttons-and-fading-doors)
- [Change a job's player model](#tutorial-give-a-job-a-different-player-model)
- [Add a car model](#tutorial-add-a-car-model)
- [Update map files](#tutorial-update-map-files)
- [Troubleshoot a change](#quick-troubleshooting)

## The simple rule: copy assets to the right two places

The server and the browser use separate game folders:

- **Server copy:** `server/hlds/ts/`
- **Browser copy:** `DarkRP/dmrp/`

For example, a sound called `doorbell.wav` goes in
`server/hlds/ts/sound/custom/doorbell.wav` **and**
`DarkRP/dmrp/sound/custom/doorbell.wav`. The browser's copy is packed into
`public/game/dmrp.zip`; the server's copy is used by the running game server.

## Quick guide: rebuild after a change

After adding or replacing browser game files (models, sounds, map files,
sprites, or HUD graphics), run:

```bash
cd /workspaces/Xash3DRP/DarkRP
./rebuild-zip.sh
npm run build
```

After `rebuild-zip.sh`, the updated game files are in
`public/game/dmrp.zip`. The ZIP-format archive is mounted by Xash3D as
`/rodir/ts/dmrp.pk3`. After `npm run build`, the website is in `dist/`.
These commands build files on this computer; they do not publish them online.

Each time `dmrp.zip` changes, open `src/services/xash-loader.ts` and update the
version in `DMRP_ARCHIVE_URL` before running `npm run build`. This makes
browsers fetch the new package instead of reusing an old cached one.

## Tutorial: Starting the Server

The Linux server uses the TS 3.0 content with the Linux-compatible TS server
port and its matching AMX Mod X TS modules. The original TS 3.0 game DLLs are
Windows-only. Server startup output is appended to `server/server.log` and
remains visible in the terminal. The server runs in LAN mode without Steam
master-server registration; the browser reaches it through the local WebSocket
bridge.

After stopping the server and bridge, keep these processes open in separate
terminals. Start the game server first:

```bash
cd /workspaces/Xash3DRP/server
./start.sh
```

To follow the log from another terminal, run
`tail -f /workspaces/Xash3DRP/server/server.log`.

In another terminal, start the WebSocket bridge:

```bash
cd /workspaces/Xash3DRP/server
./start-bridge.sh
```

In a third terminal, check readiness:

```bash
cd /workspaces/Xash3DRP/server
./check.sh
```

Then open a second terminal and start the browser front end:

```bash
cd /workspaces/Xash3DRP/DarkRP
npm run dev -- --host 0.0.0.0 --port 5173 --strictPort
```

Keep the second terminal open while using the local website. These are the
three ports:

- **27015/UDP** — The Specialists game server. The bridge connects to it locally.
- **27017/TCP** — WebSocket bridge used by the browser game.
- **5173/TCP** — Local browser front end.

In Codespaces, make ports **27017** and **5173** available in the Ports tab.
Port 27015 is the server's internal UDP target; the browser reaches the game
through the bridge. If you only closed a forwarded port, the process may still
be running, so reopen that port instead of starting a duplicate server.

```bash
https://stunning-memory-r7x44rpp969whv56-5173.app.github.dev/?bridge=wss://stunning-memory-r7x44rpp969whv56-27017.app.github.dev/ws&tsclient=1
```

## Tutorial: add a sound

1. Copy your WAV file into both folders, keeping the same subfolder and name.
   Example:

   ```text
   server/hlds/ts/sound/custom/doorbell.wav
   DarkRP/dmrp/sound/custom/doorbell.wav
   ```

2. In the Pawn plugin that plays it, put this inside `plugin_precache()`:

   ```pawn
   precache_sound("custom/doorbell.wav")
   ```

   The path starts inside `sound/`, so don't write `sound/` at the beginning.
3. Where the sound should play, use the same path:

   ```pawn
   emit_sound(id, CHAN_ITEM, "custom/doorbell.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
   ```

4. Compile the plugin using the
   [plugin guide](#tutorial-compile-and-load-a-server-plugin). Restart the
   server so it precaches the new sound. Rebuild the browser files using the
   quick guide.

Use mono, 16-bit PCM WAV at 22,050 Hz for best GoldSrc compatibility. If you
want a sound to play when someone walks near a location, code must also play
the sound from that location; copying a WAV by itself does not make it an
ambient sound.

## Tutorial: add a prop to the Q menu

Adding a prop takes three edits: **copy its model**, **teach the server to
spawn it**, and **add a button in the menu**. Example model: `chair.mdl`.

1. Copy the file from `server/hlds/ts/models/player/DarkRP Props/chair.mdl`
   to `server/hlds/ts/models/darkrp_props/chair.mdl` and
   `DarkRP/dmrp/models/darkrp_props/chair.mdl`.
2. Open `server/hlds/ts/addons/amxmodx/scripting/HarbuRP_DarkRP.sma`.
   Add `"chair"` to `g_propKeys` and
   `"models/darkrp_props/chair.mdl"` at the matching position in `g_propModels`.
   These two lists must stay in the same order. Also add suitable collision
   dimensions for this prop in `get_prop_bounds()`. The toolgun expands thin
   prop collision bounds to at least 32 units thick and adjusts wall bounds
   when you rotate them.
3. Open `DarkRP/src/components/QMenu.vue`. Add this object inside the `items`
   list:

   ```ts
   {
     modelPath: 'models/darkrp_props/chair.mdl',
     category: 'Construction Props',
     icon: 'C',
     description: 'Spawn a chair.',
     command: 'arp_spawnprop chair',
   },
   ```

4. The last word in the command (`chair`) must match the key in `g_propKeys`.
   Compile the plugin, restart the server, update the browser package, bump
   its cache key, and build the website.

The menu's visible name comes from the model filename (here it displays
`chair`). The current limits are 8 props per player and 48 props total on the
map.

## Tutorial: compile and load a server plugin

The `.sma` file is the code you edit. The server runs the compiled `.amxx`
file. For example, after editing the prop/printer plugin:

```bash
cd /workspaces/Xash3DRP/server/hlds/ts/addons/amxmodx/scripting
./amxxpc HarbuRP_DarkRP.sma -iinclude -o../plugins/HarbuRP_DarkRP.amxx
```

For toolgun code, compile `TS_ToolWeapons.sma` instead:

```bash
./amxxpc TS_ToolWeapons.sma -iinclude -o../plugins/TS_ToolWeapons.amxx
```

Look for `Done.` and make sure there are no compiler errors. Restart the server
to load the new plugin. If a plugin is brand new, add its `.amxx` filename to
`server/hlds/ts/addons/amxmodx/configs/plugins.ini`; don't add a second copy
of a plugin that's already listed.

To restart:

```bash
cd /workspaces/Xash3DRP/server
./stop.sh
./start.sh
./check.sh
```

The server should report `rp_downtown_v4c_v2_goldsrc`.

## Tutorial: customize a job's spawn loadout

The current spawn policy is shared by all jobs: saved weapons are stripped,
then every player gets the physics gun, keys, and toolgun. Hacker (JobID 271)
also gets the keypad cracker. The config file
`server/hlds/ts/addons/amxmodx/configs/harbu_rp_config.cfg` controls the global
policy and the keys, cracker, and Hacker job IDs; it does not define arbitrary
per-job loadouts.

The tool weapon IDs are physics gun = Seal Knife (35), keys = Ruger-MK1 (28),
and toolgun = Golden Colts (21). The toolgun uses `models/v_gold.mdl` and
`models/p_gold.mdl` while held; TS supplies `models/w_gold.mdl` as its world
model. `models/w_toolgun.mdl` is still used for text-screen anchors, not the
toolgun weapon.

To add job-specific spawn items, edit
`server/hlds/ts/addons/amxmodx/scripting/TS_ToolWeapons.sma`. The spawn handler
is `enforce_rp_spawn_loadout()`. Keep the shared grants and add any job-specific
grants after `strip_user_weapons()` and the common tool grants. Use
`HarbuRP_GetJobID(id)` and the numeric `JobID` from your jobs database, not the
display name.

For example, add this call after the existing Hacker check in
`enforce_rp_spawn_loadout()`:

```pawn
give_job_spawn_extras(id)
```

Then add this helper to the plugin and replace the example IDs with the jobs
you want to customize:

```pawn
stock give_job_spawn_extras(id)
{
	switch (HarbuRP_GetJobID(id))
	{
		case 4: // MCPD Officer
		{
			// Add this job's spawn grants here.
			// For a weapon, the TS API is:
			// ts_giveweapon(id, WEAPON_ID, CLIPS, 0)
		}
		case 271: // Hacker
		{
			// The existing Hacker rule already grants the keypad cracker.
		}
	}
}
```

The weapon example is commented out intentionally: uncommenting a weapon grant
means that job spawns with a gun, changing the current dealer-only weapon rule.
Use valid TS weapon IDs and keep the grants after the strip call, or they will
be removed. The existing Hacker cracker check also handles job changes while
alive, but the example helper runs only on spawn.

Compile and load the edited plugin using the
[server plugin guide](#tutorial-compile-and-load-a-server-plugin). A server
reload or restart is required for the new loadout code to take effect.

## Tutorial: add a toolgun mode

The actual toolgun actions live in
`server/hlds/ts/addons/amxmodx/scripting/TS_ToolWeapons.sma`. A new row in the
Q menu does not create a working tool.

To add a real mode, a developer must add its mode number before
`ToolMode_Count`, its display name in `tool_mode_name()`, and its behavior in
`apply_tool_mode()`. If it needs new models or sprites, those must also be
pre-cached and copied to the server and browser folders. Then compile
`TS_ToolWeapons.sma` and restart the server. Right-click cycles through modes;
the order is the order of the mode definitions in that source file.

Most entries in the Q menu's Tools list are **reference entries**: clicking
one only shows its description. Stacker is connected to the game; selecting it
sets the toolgun mode and shows its direction control. To add a reference
entry, add a `{ name, description }` item to `toolItems.Tools` in `QMenu.vue`.

The existing modes include Freeze, Mass, Thruster, Color, 3D2D Textscreens,
Material, Remover, No Collide, Button, Fading Door, and Stacker.

## Tutorial: stack props with Stacker

1. Open the Q menu and select **Tools > Construction > Stacker**. Stacker is
   listed just below Construction in the tool list.
2. In the settings panel on the right, choose **Front, Back, Left, Right, Up,
   or Down** under **Stack Direction**. The directions follow the selected
   prop's orientation.
3. Equip the toolgun, aim at one of your spawned props, and left-click. The
   copy is placed so its collision bounds touch the selected side of the
   original. You can aim at the new copy and click again to continue the row.
4. Press **Z** to undo the most recently spawned or stacked prop.

Stacker copies only props you spawned, keeps their model, size, rotation,
appearance, collision, and owner, and follows the normal limits of 8 props per
player and 48 props on the map. If the limit is reached, remove props before
stacking more.

## Tutorial: set up Buttons and Fading Doors

Buttons and Fading Doors use a **server-side virtual numpad channel**. The
channel belongs to the player who owns the entities; another player can press
that owner's Button, but their own numpad channels are not affected. This does
not synthesize a real keyboard press.

1. Spawn a Button from **Q menu > Spawnlists > Your Spawnlists > Construction
   Props > Button**. It starts as **Numpad 5, Hold**. You can also spawn a
   different key/mode from the game console:

   ```text
   arp_spawnprop button 5 toggle
   ```

   The key can be `0` through `9`; the mode is `hold` or `toggle`.
2. To configure an existing Button, first choose its key and mode in the game
   console:

   ```text
   arp_numpad 5 hold
   ```

   Then cycle the toolgun with right-click until it says **Button**, and
   left-click your Button. Press **Reload** while in Button mode to switch
   between Hold and Toggle before clicking.
3. Cycle the toolgun to **Fading Door** and left-click your own prop. It will
   link to your currently selected numpad key. Use the same key as the Button.
   Left-click that prop again with the same key selected to unlink it.
4. In Hold mode, pressing **E** on the Button activates the owner's channel;
   releasing E, looking away, or moving more than 128 units away deactivates it.
   In Toggle mode, each press flips the channel on/off. A Fading Door linked to
   that owner and key is hidden while the channel is active and visible again
   when it deactivates.

The Button and Fading Door must have the same owner and key. Other players may
use the Button, but only its owner can configure either entity. This
implementation currently responds to Button use; pressing a physical numpad
key on the keyboard does not send a channel event by itself.

## Tutorial: give a job a different player model

The Hacker and Weapons Dealer jobs currently use the Kilo model. The Gun Dealer
job has no custom model mapping. To change another job:

1. Copy your model to
   `server/hlds/ts/models/player/<name>/<name>.mdl` and
   `DarkRP/dmrp/models/player/<name>/<name>.mdl`. The folder and file names
   must match.
2. Open `server/hlds/ts/addons/amxmodx/scripting/HarbuRPAlpha.sma`.
3. Add a `precache_model()` line inside `plugin_precache()`.
4. Add the job's database title and the model folder name to
   `get_harbu_job_model()`.
5. Compile `HarbuRPAlpha.sma`, restart the server, rebuild the browser package,
   increase its cache key, and build the website.

The job title is the `JobName` in the Harbu jobs database. See the more
detailed job-model notes below for a code example. Each new player model uses
a server model-precache slot.

## Tutorial: add a car model

1. Copy the model to
   `server/hlds/ts/models/player/<name>/<name>.mdl` and the same relative path
   under `DarkRP/dmrp/`.
2. Add the folder name (not the `.mdl` extension) on its own line in
   `server/hlds/ts/addons/amxmodx/configs/carmodels.ini`.
3. Rebuild the browser package, increase the cache key, and build the website.
4. Restart the server. Create a saved car with
   `amx_createcar <name> 1`.

The model folder and model filename must match exactly. Keep any required
companion model files beside the `.mdl` in both game folders.

## Tutorial: update map files

This project uses `rp_downtown_v4c_v2_goldsrc`. Keep the map file at
`server/hlds/ts/maps/rp_downtown_v4c_v2_goldsrc.bsp` and copy it to
`DarkRP/dmrp/maps/rp_downtown_v4c_v2_goldsrc.bsp` for browser players. If the
map uses WAD texture files, copy those to the same relative paths in both game
folders. Keep every filename and folder name exactly the same.

After changing the browser copies, rebuild the browser files and increase the
cache key. The server already starts `rp_downtown_v4c_v2_goldsrc`; do not
change the map name in `server/start.sh` unless you intend to run a different
map.

## Tutorial: update a browser-only menu

Menu code is in `DarkRP/src/components/`. For example, the Q menu's spawn
items are in `src/components/QMenu.vue`. Update the item and its command
there. A menu-only change does not need a server plugin compile or a game
package rebuild; run:

```bash
cd /workspaces/Xash3DRP/DarkRP
npm run build
```

If the button should run a server action, make sure that action is already
registered by a server plugin. Changing the button text alone does not add
server functionality.

## Tutorial: add a HUD icon

The running game is `ts`, not `cstrike`. Put a VGUI icon in both of these
locations:

```text
server/hlds/ts/gfx/vgui/<icon-name>.tga
DarkRP/dmrp/gfx/vgui/<icon-name>.tga
```

Then rebuild the browser files and increase the cache key as described above.
If the icon is already under `server/hlds/cstrike/gfx/vgui/`, copy it to the
two `ts`/`dmrp` paths as well.

## Quick troubleshooting

- **Pink and black map:** a map texture WAD may be missing. Check the map and
  copy its referenced WAD files into both the server `ts/` folder and
  `DarkRP/dmrp/`, keeping their relative paths.
- **A prop doesn't appear:** check the model exists in both places, the server
  plugin has the exact model path, and the menu command's key matches
  `g_propKeys`.
- **A sound is silent:** check the WAV path in both folders and the
  `precache_sound()` call. The precache path does not start with `sound/`.
- **The browser still shows the old file:** rebuild the package, increase the
  cache key, run the web build, and hard-refresh after publishing the site.
- **Server code didn't change:** compile the correct `.sma` to the matching
  `.amxx`, then restart the server.
- **Server won't start after adding a model:** check `server/server.log` for
  missing models or a full model-precache table.
- **Server exits during HarbuRPAlpha precache:** restore its custom models in
  both `server/hlds/ts/` and `DarkRP/dmrp/`. The recovered source references
  `models/hwrp/w_backpack.mdl`, `models/hwrp/money.mdl`, and the custom player
  models under `models/player/`. `TS_ToolWeapons` also requires
  `models/w_toolgun.mdl`; the Bitminer and Cocaine plugins require their props
  under `models/darkrp_props/`. Tool weapons need
  `sprites/ts_textscreen.spr`, `sprites/blueflare1.spr`, and
  `sprites/laserbeam.spr`. Cocaine requires `sprites/flame.spr` and disables
  itself if it is missing. `server/check.sh` checks these assets in both trees.

## Extra asset notes

The browser loads `public/game/dmrp.zip` and mounts it as a PK3 archive in the
Xash3D virtual filesystem. Rebuild it after adding or changing files in
`dmrp/`. The current server map is
`rp_downtown_v4c_v2_goldsrc`. Keep its BSP and
referenced files in both `dmrp/` and `server/hlds/ts/`, preserving exact paths
and capitalization (Linux paths are case-sensitive). HarbuRPAlpha reads its
database and gameplay settings from
`server/hlds/ts/addons/amxmodx/configs/harbu_rp_config.cfg` and expects the
local `harbu` database to contain the Harbu tables and data. The
`mecklenburgv5_a5.sql` dump is not currently in this workspace. ApolloRP and
Harbu Talkarea are disabled in `plugins.ini`; the Mecklenburg phone models are
only needed if Talkarea is restored.

The server car mod uses two vehicle models. Keep both in the server tree and
the browser assets using these exact, case-sensitive paths:

```text
server/hlds/ts/models/player/car_astra/car_astra.mdl
server/hlds/ts/models/player/car_corolla/car_corolla.mdl
dmrp/models/player/car_astra/car_astra.mdl
dmrp/models/player/car_corolla/car_corolla.mdl
```

After adding or replacing either model, rebuild the client packages with
`./rebuild-zip.sh`. This avoids the server startup error
`Mod_NumForName: models/player/car_astra/car_astra.mdl not found` and makes
the models available to browser clients.

## Job-specific player models

The Harbu job titles **Hacker** and **Weapons Dealer** use the `Kilo` player
model. The mapping is case-insensitive, and leaving either job restores the
player's model from before the override. The model is installed at
`server/hlds/ts/models/player/Kilo/Kilo.mdl` and
`dmrp/models/player/Kilo/Kilo.mdl`. The plugin also precaches `Ray-Nohelm`,
`NikolaiV`, `ChineseWorker`, and `RepuTenguR`; those models are not currently
assigned to a job by `get_harbu_job_model()`.

To assign a model to another job:

1. Put the model at `server/hlds/ts/models/player/<model>/<model>.mdl` and
   copy the same file to `dmrp/models/player/<model>/<model>.mdl`. The folder
   and model filename must match, including capitalization.
2. In `HarbuRPAlpha.sma`, add one `precache_model` call for the model inside
   `plugin_precache()`, for example:

   ```pawn
   precache_model("models/player/<model>/<model>.mdl")
   ```

3. Add a mapping to `get_harbu_job_model()` for the exact title used in the
   database's `jobs.JobName` field. Add one condition for each job title you
   want to change; use the model folder name as the returned model name:

   ```pawn
   else if(equali(jobName,"Medic"))
   {
       copy(modelName,modelNameLen,"<model>")
       return 1
   }
   ```

   `equali` ignores title capitalization. The model is applied when a job is
   loaded at login or changed through job selection, an employment offer, or
   an admin job command. Unmapped jobs keep their normal model.
4. Compile `HarbuRPAlpha.sma` to
   `server/hlds/ts/addons/amxmodx/plugins/HarbuRPAlpha.amxx` and restart the
   server. Rebuild the browser package with `./rebuild-zip.sh` and bump the
   `dmrp` archive version in `DarkRP/src/services/xash-loader.ts` so
   browser clients download the updated model.

Each unique player model uses one of the server's 512 precache-model slots.
If the server is already at that limit, free an unused model slot before
adding another model.

HarbuRP's `/help` chat command lists its commands, and `amx_joblist` lists jobs.
The browser's **Jobs** button is still wired to ApolloRP's `arp_choosejob`
command and is not compatible with HarbuRP.

## Command reference

This covers player-facing commands in the active HarbuRP and AMX Mod X plugins. It does not attempt to list every built-in GoldSrc/The Specialists engine command. Type chat commands after pressing **Y** (or team chat where noted); type console commands after opening the in-game console with **~**. An AMXX admin account is separate from a HarbuRP registered account.

1. Spawn the Weapons Dealer
1. Join your server.
2. Stand where you want the NPC to be.
3. Face the direction you want the NPC to face.
4. Open the developer console.
5. Enter:
amx_dealer_place weapons


The NPC will spawn 72 units in front of you.
2. Spawn the Banker
Stand where you want your banker and enter:
amx_dealer_place banker


This also prints an SQL command in your server console that you need to execute against your harbu database to connect the banker to HarbuRPAlpha.
3. Important plugin configuration
Make sure HarbuRP_Dealers.amxx is loaded before HarbuRPAlpha.amxx in plugins.ini:
HarbuRP_Dealers.amxx
HarbuRPAlpha.amxx


The plugin also requires:
- AMX Mod X.
- Engine and Fakemeta modules.
- TSX and TSXAddon includes/modules.
- At least one available player model from its model candidate list.
4. NPC positions are saved
Once placed, their positions are saved automatically in:
addons/amxmodx/configs/HarbuRP/dealers_<mapname>.ini



### Chat commands

| Type in chat | What it does / requirements |
|---|---|
| `/help` | Shows the Harbu help index. |
| `/commands`, `/rules`, `/laws`, `/motd` | Opens the matching server information page. |
| `/buy` | Use while facing an eligible shop, ATM, property, or other buy point. |
| `/items`, `/inventory` | Opens your inventory menu. |
| `/deal` | Opens the nearby contraband dealer menu. Mafia jobs only (IDs 30–37); must be near a dealer. |
| `/givemoney <amount>` or `givemoney <amount>` | Give wallet cash to the player you are aiming at; requires enough wallet cash and room in their wallet. |
| `/deposit <amount>` / `/withdraw <amount>` | Deposit to or withdraw from your bank balance while near a bank teller. |
| `/transfer <player> <amount>` or `transfer <player> <amount>` | Transfer bank balance to another player while near a bank teller. |
| `/usedoor` or `/trigger` | Try to use the door you are looking at; requires the appropriate access/key. |
| `/cuff` or `/uncuff` | Cuff/uncuff the player you are aiming at. MCPD job only; target and cuff-state rules apply. |
| `/unemployme` | Quit your current job. |
| `/fine <amount>` | MCPD only: issue a fine to the player you are aiming at (very close range); they receive an accept/decline menu unless forced fines are enabled. |
| `/hud` | Toggle the Harbu economy HUD. |
| `/tazer` | Use your tazer on a player in range; requires the tazer item. |
| `ooc <message>` | Out-of-character message visible server-wide. |
| `/me <action>` | Nearby roleplay action. |
| `quiet <message>` | Quiet/whisper message to nearby players. |
| `shout <message>` | Shout over a wider local range. |
| `cnn <message>` | Server news flash; subject to the news cooldown and server setting. |
| `advert <message>` | Server-wide advert, if your adverts are enabled and cooldown allows it. |
| `/adson` / `/adsoff` | Enable or disable your own adverts. |
| `sms <player> <message>` | Send a text message; requires a cellphone. |
| `/phone`, `phone`, `/call`, `/answer`, `/hangup` | Open/use the phone menu; requires a cellphone or nearby public phone. |
| `/com <message>` | MCPD/MCMD intercom radio; job restrictions apply. |
| `steamid` | Displays your Steam/Xash auth ID in local chat. |
| `say_team @<message>` | Sends a message to admins (and yourself); no admin flag required. |

Most commands are not admin-only, but still enforce job, item, range, wallet, or property-owner requirements. If an unknown slash command appears as normal chat, check spelling and use the exact form above.

### In-game console commands

| Command | Admin? | Notes |
|---|---|---|
| `amx_regname <registername> <password>` | No | Register your HarbuRP account. This is not AMXX admin registration. |
| `amx_joblist` | No | Lists jobs and their IDs in the console. |
| `amx_itemlist` | No | Lists item IDs and names in the console. |
| `arp_choosejob <jobid>` | No | Select a job by ID from `amx_joblist`; a registered account is required. |
| `amx_employ <player> <jobid>` | No AMXX flag; Harbu JobRight required | Offer an eligible job. Your job permissions must allow that job; the target accepts the offer in the menu. |
| `amx_setjob <player> <jobid>` | No AMXX flag; Harbu JobRight required | Directly set a job only when your Harbu JobRight permits it. |
| `amx_addaccess <player/auth/name> <door>` / `amx_removeaccess <player/auth/name> <door>` | No AMXX flag; property/access checks apply | Manage access to a door you are authorized to manage. |
| `amx_ownername <text>` | No AMXX flag; property-owner checks apply | Change the owner text on the property door you are aiming at. |
| `amx_sell <price>` / `amx_cancel` | No AMXX flag; property-owner checks apply | List your aimed-at property for sale or cancel its sale. |
| `amx_profit` | No AMXX flag; property-owner checks apply | Collect commercial property profits. |
| `amx_lock` | No AMXX flag; door/access checks apply | Toggle a door lock where you have permission. |
| `arp_spawnprinter` | No | Buy and spawn a printer if alive, under your limit, and you can afford it. Printers have 250 HP and can be destroyed with weapons; destroying one does not refund its cost. |
| `arp_undo` | No | Remove the last prop or printer you spawned; removing a printer does not refund its cost. |
| `drop` (default **T** key) | No | Aim at your printer to pick it up; press again to place it. Otherwise performs the normal drop action. |
| `amx_plugins` / `amx_modules` | AMXX admin flag `y` | Show loaded plugins/modules in the in-game console. |
| `amx_who` | AMXX admin flag `y` | Show connected players and admin status. |
| `amx_help [search]` / `amx_searchcmd <text>` | No | AMXX command help and search. |
| `amx_menu` | No | Show menus available to your account. |
| `amx_langmenu` | No | Choose your AMXX language. |
| `amxmodmenu` | AMXX admin flag `u` | Open the AMXX admin menu. |
| `amx_contra_place supplier` / `amx_contra_place buyer` | AMXX flag `d` (ban access) | While alive, place the selected dealer 72 units in front of you and save its position. |
| `amx_npcwaypoint` | AMXX flag `m` (custom level A) | Open the civilian waypoint editor. |

`/origin` and `/ent` are diagnostic/debug chat commands; they are not needed for normal play.


1. Install and start MariaDB
```bash
sudo apt-get update && sudo apt-get install -y mariadb-server
sudo service mariadb start
sudo mysql -e "SELECT VERSION();"
```

/workspaces/Xash3DRP/DarkRP/database/jobs_config.json

run this ⭣ ez

```bash
python3 /workspaces/Xash3DRP/DarkRP/database/sync_jobs.py
```

model job database file ez gg hax /workspaces/Xash3DRP/DarkRP/database

### AMXX admin commands

These are entered in the in-game console by an AMXX admin with the listed access flag. The server console can also execute AMXX commands. Your server's `cmdaccess.ini` may override defaults.

| Command(s) | Required AMXX flag |
|---|---|
| `amx_kick`, `amx_kickmenu` | `c` |
| `amx_ban`, `amx_banip`, `amx_unban`, `amx_banmenu` | `d` and `v` |
| `amx_addban`, `amx_last` | `d` |
| `amx_slay`, `amx_slap`, `amx_nick`, `amx_slapmenu` | `e` |
| `amx_leave` | `c` |
| `amx_map`, `amx_extendmap`, `amx_mapmenu` | `f` |
| `amx_votemapmenu` | `j` |
| `amx_cvar`, `amx_xvar_float`, `amx_xvar_int`, `amx_cvarmenu`, `amx_pause` | `g` |
| `amx_cfg`, `amx_reloadadmins`, `amx_pausecfg`, `amx_pausecfgmenu`, `amx_off`, `amx_on`, `amx_statscfg`, `amx_statscfgmenu` | `h` |
| `amx_say`, `amx_chat`, `amx_psay`, `amx_tsay`, `amx_csay`, in-game chat `@<message>` through `@@@<message>` | `i` |
| `amx_vote`, `amx_votemap`, `amx_votekick`, `amx_voteban`, `amx_cancelvote` | `j` |
| `amx_rcon`, `amx_showrcon`, `amx_addadmin` | `l` |
| `amx_teammenu`, `amx_clcmdmenu`, `amx_npcwaypoint` | `m` |
| `amx_plugins`, `amx_modules`, `amx_who` | `y` |
| `amx_cmdmenu`, `amx_cfgmenu`, `amx_speechmenu`, `amxmodmenu` | `u` |
| `amx_addjob <id> <title> <salary> <JobRight>`, `amx_removejob <id>` | `d` |
| `amx_createmoney <player> <amount>`, `amx_setmoney <player> <amount>`, `amx_destroymoney <player> <amount>` | `a` |
| `amx_additems <player> <itemid> <amount>`, `amx_delitems <player> <itemid> <amount>`, `amx_setright <player> <JobRight>` | `a` |
| `amx_weaponspawn <weaponid> <clips> <flags> <save 0/1>`, `amx_removespawn` | `a` |
| `amx_setcash711 <amount>`, `amx_setcashdiner <amount>` | `a` and custom-level `m` |
| `amx_addadmin <player/auth> <flags> ...` | `l` |

`npc_chattoggle 0|1` and `npc_godmode 0|1` are **server-console commands**, not in-game player-console commands; use the server terminal or authenticated RCON. To check plugin status in the server terminal, run `amxx plugins`; in-game, use `amx_plugins` if you have flag `y`. HarbuRP registration does not grant AMXX admin access.

The `item_*` commands registered by HarbuRP Items are internal server handlers called by item actions; players should use `/items` and its menu instead of typing those handlers manually.
~~~ --- ~~~ CAR MOD ~~~ --- ~~~
This one gives you a car you can drive around, and honk. You can modify this for other games.
Client commands are:
say /getout
say /honk
say /lock

Admin commands are:
amx_createcar <mode> <save 1/0> (the only model is pietrekcar, if you want to add more you have to edit the code. I'm too lazy to code differently. Simply make the <model> "pietrekcar" without quotes. No directory or file ext. needed)

amx_createcar pietrekcar 1

Cvars:
rp_carsfile "carsfile.ini"

+-------+---------------------+--------+
| JobID | JobName             | Salary |
+-------+---------------------+--------+
|     0 | Unemployed          |      5 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|     1 | Admin               |     45 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Repuguardv2/Repuguardv2.mdl
|     2 | MCPD Jail Guard     |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_blackofficer/ESRP_blackofficer.mdl
|     3 | MCPD Explorer       |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_blackofficer/ESRP_blackofficer.mdl
|     4 | MCPD Officer        |     30 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_blackofficer/ESRP_blackofficer.mdl
|     5 | MCPD Senior Officer |     35 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_blackofficer/ESRP_blackofficer.mdl
|     6 | MCPD Trainer        |     35 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_blackofficer/ESRP_blackofficer.mdl
|     7 | MCPD Sergeant       |     35 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_battlefuhrer/ESRP_battlefuhrer.mdl
|     8 | MCPD Lieutenant     |     40 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_battlefuhrer/ESRP_battlefuhrer.mdl
|     9 | MCPD Captain        |     45 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_battlefuhrer/ESRP_battlefuhrer.mdl
|    10 | MCPD Deputy Chief   |     45 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_battlefuhrer/ESRP_battlefuhrer.mdl
|    11 | MCPD Chief          |     50 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ESRP_battlefuhrer/ESRP_battlefuhrer.mdl
|    30 | Mafia Don           |     50 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|    31 | Mafia Consigliere   |     40 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/iGod_combat/iGod_combat.mdl
|    32 | Mafia Hitman        |     30 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|    33 | Mafia Caporegime    |     35 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/iGod_Blackops/iGod_blackops.mdl
|    34 | Mafia Thug          |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|    35 | Mafia Gunman        |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|    36 | Mafia Drug Dealer   |     30 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/monkey/monkey.mdl
|    37 | Mafia Bodyguard     |     30 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/lady/lady.mdl
|    41 | MCMD Trainee        |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    42 | MCMD Doctor         |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    43 | MCMD Surgeon        |     25 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    44 | MCMD Lead Doctor    |     30 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    71 | 7/11 Employee       |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    72 | 7/11 Clerk          |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    73 | 7/11 Guard          |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    80 | Bank Guard          |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    81 | Bank Clerk          |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    82 | Bank Manager        |     25 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    85 | Diner Waiter        |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    86 | Diner Clerk         |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    87 | Diner Chef          |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    90 | Hotel Servant       |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    91 | Hotel Employee      |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|    92 | Hotel Manager       |     25 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/ichigo/ichigo.mdl
|   101 | Lawyer              |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   102 | Jury                |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   103 | Judge               |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   104 | Priest              |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   105 | Hitman              |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   106 | Cleaner             |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   107 | Phone Seller        |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   108 | Janitor             |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   261 | Guard               |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   262 | Cable Guy           |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   263 | Advertiser          |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   264 | Teacher             |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   265 | Postman             |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   266 | Plumber             |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   267 | Photographer        |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   268 | Pizzaboy            |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   269 | Journalist          |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   270 | Taxi Driver         |     10 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   271 | Hacker              |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/iGod_Blackops/iGod_blackops.mdl
|   272 | Hobo                |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   273 | Weapons Dealer      |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/exnavyseal/exnavyseal.mdl
|   274 | Economist           |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   275 | Student             |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   276 | Professor           |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   277 | IT-Specialist       |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   278 | IT-Engineer         |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   279 | Reporter            |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   280 | Personal Assistant  |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   281 | Air Force           |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   282 | Porn Star           |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   283 | n00b                |      1 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   284 | Hippie              |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   285 | Carpenter           |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   286 | Blacksmith          |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   287 | Wannabe Gangster    |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   288 | Violinist           |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   289 | Sailor              |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   290 | Electrician         |     15 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   291 | Builder             |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   292 | Salesman            |     20 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
|   293 | Bodyguard           |     30 | /workspaces/Xash3DRP/DarkRP/dmrp/models/player/Phoenix3/Phoenix3.mdl
+-------+---------------------+--------+                      All files are also copied to server/hlds/ts/models/player/<name>/<name>.mdl

tail -n 35 /workspaces/Xash3DRP/server/server.log /workspaces/Xash3DRP/server/hlds/ts/addons/amxmodx/logs/L20261210.log 2>/dev/null


amx_regname YourUsername ChooseAPassword

$ mysql -h 127.0.0.1 -u root harbu -e "SELECT JobID, JobName, Salary FROM jobs ORDER BY JobID;"
+-------+---------------------+--------+
| JobID | JobName             | Salary |
+-------+---------------------+--------+
|     0 | Unemployed          |      5 |
|     1 | Admin               |     45 |
|     2 | MCPD Jail Guard     |     15 |
|     3 | MCPD Explorer       |     20 |
|     4 | MCPD Officer        |     30 |
|     5 | MCPD Senior Officer |     35 |
|     6 | MCPD Trainer        |     35 |
|     7 | MCPD Sergeant       |     35 |
|     8 | MCPD Lieutenant     |     40 |
|     9 | MCPD Captain        |     45 |
|    10 | MCPD Deputy Chief   |     45 |
|    11 | MCPD Chief          |     50 |
|    30 | Mafia Don           |     50 |
|    31 | Mafia Consigliere   |     40 |
|    32 | Mafia Hitman        |     30 |
|    33 | Mafia Caporegime    |     35 |
|    34 | Mafia Thug          |     15 |
|    35 | Mafia Gunman        |     20 |
|    36 | Mafia Drug Dealer   |     30 |
|    37 | Mafia Bodyguard     |     30 |
|    41 | MCMD Trainee        |     15 |
|    42 | MCMD Doctor         |     20 |
|    43 | MCMD Surgeon        |     25 |
|    44 | MCMD Lead Doctor    |     30 |
|    71 | 7/11 Employee       |     20 |
|    72 | 7/11 Clerk          |     20 |
|    73 | 7/11 Guard          |     20 |
|    80 | Bank Guard          |     20 |
|    81 | Bank Clerk          |     20 |
|    82 | Bank Manager        |     25 |
|    85 | Diner Waiter        |     20 |
|    86 | Diner Clerk         |     20 |
|    87 | Diner Chef          |     20 |
|    90 | Hotel Servant       |     20 |
|    91 | Hotel Employee      |     20 |
|    92 | Hotel Manager       |     25 |
|   101 | Lawyer              |     20 |
|   102 | Jury                |     20 |
|   103 | Judge               |     20 |
|   104 | Priest              |     20 |
|   105 | Hitman              |     15 |
|   106 | Cleaner             |     20 |
|   107 | Phone Seller        |     20 |
|   108 | Janitor             |     20 |
|   261 | Guard               |     15 |
|   262 | Cable Guy           |     15 |
|   263 | Advertiser          |     15 |
|   264 | Teacher             |     15 |
|   265 | Postman             |     15 |
|   266 | Plumber             |     15 |
|   267 | Photographer        |     15 |
|   268 | Pizzaboy            |     15 |
|   269 | Journalist          |     15 |
|   270 | Taxi Driver         |     10 |
|   271 | Hacker              |     15 |
|   272 | Hobo                |     15 |
|   273 | Weapons Dealer      |     15 |
|   274 | Economist           |     15 |
|   275 | Student             |     15 |
|   276 | Professor           |     15 |
|   277 | IT-Specialist       |     15 |
|   278 | IT-Engineer         |     15 |
|   279 | Reporter            |     15 |
|   280 | Personal Assistant  |     15 |
|   281 | Air Force           |     15 |
|   282 | Porn Star           |     20 |
|   283 | n00b                |      1 |
|   284 | Hippie              |     15 |
|   285 | Carpenter           |     15 |
|   286 | Blacksmith          |     15 |
|   287 | Wannabe Gangster    |     15 |
|   288 | Violinist           |     15 |
|   289 | Sailor              |     15 |
|   290 | Electrician         |     15 |
|   291 | Builder             |     20 |
|   292 | Salesman            |     20 |
|   293 | Bodyguard           |     30 |
+-------+---------------------+--------+
