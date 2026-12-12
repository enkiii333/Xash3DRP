<template>
  <div v-if="showConnecting" class="connecting">
    <div class="connecting__mark" aria-hidden="true" />
    <p class="connecting__label">{{ connectingLabel }}</p>
  </div>
  <canvas
    ref="xashCanvasElement"
    id="canvas"
    class="emscripten"
    tabindex="0"
    @pointerdown="engageInput"
    oncontextmenu="event.preventDefault()"
  ></canvas>
  <QMenu
    v-if="qMenuOpen && !connectionLost"
    :stacker-direction="stackerDirection"
    :initial-tab="qMenuInitialTab"
    :active-tool-mode="activeToolMode"
    :is-mafia="isMafia"
    @close="closeQMenu"
    @command="executeQMenuCommand"
    @tool-command="executeQMenuToolCommand"
    @stacker-direction-change="changeStackerDirection"
  />
  <nav v-if="engineReady && !connectionLost" class="rp-menu-buttons" aria-label="Roleplay menus">
    <button type="button" @click="toggleEntityPicker">Entities</button>
    <button type="button" @click="toggleJobPicker">Jobs</button>
  </nav>
  <section
    v-if="jobPickerOpen && !connectionLost"
    class="job-picker"
    role="dialog"
    aria-labelledby="job-picker-title"
  >
    <header class="job-picker__header">
      <h2 id="job-picker-title">Choose your job</h2>
      <button
        class="job-picker__close"
        type="button"
        aria-label="Close job menu"
        @click="closeJobPicker"
      >
        ×
      </button>
    </header>
    <p v-if="jobsLoading" role="status">Loading jobs…</p>
    <p v-else-if="jobError" class="job-picker__error" role="alert">{{ jobError }}</p>
    <div v-else class="job-picker__list">
      <button
        v-for="job in jobs"
        :key="job.id"
        class="job-picker__job"
        type="button"
        @click="chooseJob(job)"
      >
        <div style="display: flex; justify-content: space-between; width: 100%; align-items: center;">
          <strong>{{ job.name || `Job ${job.id}` }}</strong>
          <span class="job-picker__salary">${{ job.salary }}/hour</span>
        </div>
        <p v-if="job.description" style="margin: 4px 0 0; font-size: 0.85em; opacity: 0.85; text-align: left;">
          {{ job.description }}
        </p>
        <small v-if="job.weapons && job.weapons.length" style="display: block; margin-top: 4px; opacity: 0.75; text-align: left;">
          Loadout: {{ job.weapons.join(', ') }}
        </small>
      </button>

    </div>
  </section>
  <section
    v-if="entityPickerOpen && !connectionLost"
    class="job-picker"
    role="dialog"
    aria-labelledby="entity-picker-title"
  >
    <header class="job-picker__header">
      <h2 id="entity-picker-title">Buy entities</h2>
      <button
        class="job-picker__close"
        type="button"
        aria-label="Close entities menu"
        @click="closeEntityPicker"
      >
        ×
      </button>
    </header>
    <p v-if="entitiesLoading" role="status">Loading entities…</p>
    <p v-else-if="entityError" class="job-picker__error" role="alert">{{ entityError }}</p>
    <div v-else class="job-picker__list">
      <button
        v-for="entity in entities"
        :key="entity.command"
        class="job-picker__job"
        type="button"
        @click="chooseEntity(entity)"
      >
        <strong>{{ entity.name }}</strong>
        <span class="job-picker__salary">${{ entity.price }}</span>
      </button>
    </div>
  </section>
  <!--
    The Vue HUD is hidden for now (D.7.37): its cash, timer and team pills
    are JS-simulated, so it shows values that do not match the live game
    state and it sits on top of the engine's own (correct) HUD. Toggle it
    back with ?hud=vue to A/B, or ?hud=engine to force it off.
  -->
  <TSHud v-if="showVueHud && !directTsClient" />
  <!--
    The modern buy menu, when the player asked for it.

    It is its own mount because the HUD above is off by default: the
    panel is a MENU (it reads the game's own state and sends the
    game's own keys), not one of the HUD's simulated readouts, so it
    does not go dark with them.
  -->
  <TSHud v-else-if="showModernBuyPanel && !directTsClient" buy-panel-only />
  <!--
    The options overlay: Escape #2 opens it. It is DOM, so the keyboard
    inside it is real DOM keyboard — a text field here types, it does not
    fire a game hotkey.
  -->
  <XashOptionsOverlay v-if="!directTsClient" />
  <!--
    The escape hint. The mouse was let go (Escape #1), and the player is
    told so, because with the pointer released the engine's own cursor is
    gone and there is no other sign that the game is waiting for them.
  -->
  <div v-if="escapeHint && !directTsClient" class="escape-hint" data-escape-hint role="status">
    {{ escapeHint }}
  </div>
  <!--
    Shown when the transport to the game server goes away.

    The engine does not notice this on its own: a closed WebSocket just
    stops delivering packets, so the last frame stays on the canvas
    forever. A player left alone with that has no idea whether the game
    hung, their connection dropped, or they are supposed to wait. Saying
    so — and offering the one action that can actually help — is the
    difference between a bug and a message.
  -->
  <div v-if="connectionLost && !directTsClient" class="lost">
    <div class="lost__panel">
      <p class="lost__title">CONNECTION LOST</p>
      <p class="lost__body">{{ connectionLostReason }}</p>
      <p class="lost__countdown">{{ countdownLabel }}</p>
      <button class="lost__btn" @click="reconnect">Reconnect now</button>
    </div>
  </div>
</template>

<script setup lang="ts">
  import { storeToRefs } from 'pinia';
  import { hint as escapeHint } from '/@/services/escape-gate.ts';
  import { useXashStore } from '/@/stores/store.ts';
  import jobsMetadata from '../data/jobs_metadata.json';

  const TS_WEAPON_NAMES: Record<number, string> = {
    1: 'Glock 18', 3: 'Mini-Uzi', 4: 'Benelli M3', 5: 'M4A1', 6: 'MP5SD',
    7: 'MP5K', 9: 'SOCOM Mk23', 11: 'USAS-12', 12: 'Desert Eagle', 13: 'AK-47',
    14: 'Five-seveN', 15: 'Steyr AUG', 17: 'Skorpion', 18: 'Barrett M82A1',
    20: 'SPAS-12', 22: 'Glock 20C', 23: 'UMP45', 24: 'M61 Grenade',
    25: 'Combat Knife', 26: 'Mossberg 500', 27: 'M16A4', 28: 'Ruger Mk1',
    31: 'Raging Bull', 32: 'M60E3', 33: 'Sawed-off', 34: 'Katana', 35: 'Seal Knife'
  };

  const jobMetaById = new Map(
    jobsMetadata.map((entry: any) => [
      Number(entry.id),
      {
        description: String(entry.description || ''),
        weapons: Array.isArray(entry.loadout)
          ? entry.loadout.map((w: any) => TS_WEAPON_NAMES[Number(w.weapon_id)] || `Weapon #${w.weapon_id}`)
          : [],
      },
    ])
  );

  import {
    defineAsyncComponent,
    onMounted,
    onBeforeUnmount,
    nextTick,
    ref,
    computed,
    watch,
  } from 'vue';
  import { notePointerLocked } from '/@/services/escape-gate';
  import { isDomMenuOnScreen, installPointerOwnership } from '/@/services/pointer-ownership.ts';
  import {
    startKeyboardBridge,
    tryAttachMouseBridge,
  } from '/@/services/keyboard-bridge.ts';
  import { logDebug } from '/@/services/debug-log.ts';
  import { waitForServerBanner } from '/@/services/server-banner.ts';
  import XashLoader from '/@/services/xash-loader.ts';

  const TSHud = defineAsyncComponent(() => import('/@/components/TSHud.vue'));
  const XashOptionsOverlay = defineAsyncComponent(
    () => import('/@/components/XashOptionsOverlay.vue'),
  );
  const QMenu = defineAsyncComponent(() => import('/@/components/QMenu.vue'));

  // Dependencies

  const store = useXashStore();
  const { loading, xashCanvas, launching, connectionLost, connectionLostReason, tsConfig, selectedGame } =
    storeToRefs(store);
  const params = new URLSearchParams(window.location.search);
  const directTsClient = params.has('bridge') && params.get('tsclient') === '1';

  /**
   * Reconnect: the fast path first, the reload as the fallback.
   *
   * WHY
   * ---
   * The fast path puts the transport back and tells the engine to
   * `retry` the connection it already knows. That is seconds, against
   * a minute for a reload — and the reload is exactly what made the
   * reconnect long enough for the server's connect timeout to fire:
   * a browser reconnect re-unpacks the 517 MB archive and re-boots the
   * engine, which is far slower than any normal client, and the
   * engine's `sv_connect_timeout_ban` was punishing the whole fleet
   * for it (every browser player reaches the server as one address).
   *
   * The reload is still here, for the two cases the fast path cannot
   * cover: the engine is gone (a WASM abort), or the fast path did not
   * get the player back inside its window.
   */
  async function reconnect() {
    if (reconnecting.value) return;
    reconnecting.value = true;
    // The countdown must not fire a second attempt underneath this one.
    if (countdownTimer) {
      clearInterval(countdownTimer);
      countdownTimer = null;
    }
    let recovered = false;
    try {
      // THE LISTENER GOES UP FIRST — BEFORE THE RECONNECT IS TRIGGERED.
      //
      // The engine's `retry` fires the handshake immediately
      // (`cls.connect_time = MAX_HEARTBEAT`, "CL_CheckForResend() will
      // fire immediately"), so the banner can come back inside the
      // same tick. A listener attached after the trigger would miss it,
      // and a missed banner means the panel stays over a live world
      // and the fallback fires a reload that was not needed.
      const banner = waitForServerBanner(BANNER_TIMEOUT_MS, {
        // THE FAST PATH NEEDS A LIVE TRANSPORT. The engine's handshake
        // runs over the WebSocket, so if the socket dies again while we
        // wait, no banner can arrive — the fallback (a reload, which
        // brings a fresh transport) has to take over at once instead of
        // after the whole window.
        stillPossible: () => XashLoader.isTransportOpen(),
      });
      const started = await XashLoader.reconnectToServer();
      if (started) {
        // The engine prints the server's banner the moment the
        // handshake completes — that is the engine's own proof that the
        // player is back in a game, and nothing weaker will do.
        recovered = await banner;
        if (!recovered) {
          logDebug('[reconnect] the fast path did not get the player back');
        }
      }
    } catch (e) {
      console.warn('[reconnect] the fast path failed:', e);
    }
    if (recovered) {
      reconnecting.value = false;
      store.clearConnectionLost();
      return;
    }
    // The fallback: reload the page. `autoplay=1` puts the player
    // straight back into a game on reload. A plain reload drops them
    // on the landing page, which read literally is not a reconnect —
    // it is "click Play again", and if the thing that broke was the
    // connect address, clicking Play again would break it again.
    //
    // The app's "are you sure you want to leave?" guard has to come
    // off first: it fires on this navigation too, and the browser's
    // confirmation dialog would stand between the player and the
    // recovery (and in some browsers it silently cancels the
    // navigation, leaving them on the frozen screen).
    XashLoader.allowUnload();
    const url = new URL(window.location.href);
    url.searchParams.set('autoplay', '1');
    window.location.href = url.toString();
  }

  /**
   * How long to wait for the engine's banner before giving up on the
   * fast path.
   *
   * THE ENGINE'S OWN BUDGET IS THE CEILING HERE, and it is smaller than
   * it looks. `CL_CheckForResend` gives the connect attempt
   * `CL_CONNECTION_RETRIES` (5) tries, one every `cl_resend` (6.0 s by
   * default), and then calls `CL_Disconnect()` — the engine gives up
   * after about 30 seconds and goes idle. No banner can arrive after
   * that, because there is no longer a handshake in flight.
   *
   * So waiting longer cannot buy a banner; it can only delay the
   * fallback. Forty seconds covers the engine's whole budget (its last
   * attempt is around the 24-second mark, with the answer a moment
   * later) and leaves a margin for a slow answer.
   *
   * The bridge's "will be back in about a minute" is about the SERVER
   * coming back, not about the client's patience — and by the time the
   * client counts down and tries, the server has been back for a good
   * while already: the bridge only learns the server is gone after
   * three A2S polls miss it, which is a detection lag, not a restart.
   */
  const BANNER_TIMEOUT_MS = 40_000;

  /** True while a reconnect attempt is in flight. */
  const reconnecting = ref(false);

  /**
   * Count down and reconnect on our own.
   *
   * A player staring at a frozen screen needs to click something to be
   * told what to do, and most will not. The server is coming back in
   * about a minute, so the useful thing to do is wait it out and put
   * them straight back in.
   */
  const RECONNECT_SECONDS = 12;
  const countdown = ref(RECONNECT_SECONDS);
  let countdownTimer: ReturnType<typeof setInterval> | null = null;

  const countdownLabel = computed(() =>
    reconnecting.value ? 'Reconnecting…' : `Reconnecting in ${countdown.value}s`
  );

  watch(connectionLost, (lost) => {
    if (countdownTimer) {
      clearInterval(countdownTimer);
      countdownTimer = null;
    }
    if (!lost) return;
    countdown.value = RECONNECT_SECONDS;
    countdownTimer = setInterval(() => {
      countdown.value -= 1;
      if (countdown.value <= 0) {
        if (countdownTimer) clearInterval(countdownTimer);
        countdownTimer = null;
        reconnect();
      }
    }, 1000);
  });

  onBeforeUnmount(() => {
    if (countdownTimer) clearInterval(countdownTimer);
  });

// The connecting splash shows only after the themed boot screen has
// handed off, i.e. while the engine paints its first frames.
//
// It used to be Valve's spinning Half-Life lambda. That was our own
// frontend asset behind the WASM canvas, not the engine's — but it was
// still Valve's logo in our product, and a fan project shipping the
// publisher's mark is a licence-posture problem as well as a brand one.
// It is the Xash3DRP mark now.
const showConnecting = computed(
  () => !directTsClient && !loading.value && launching.value,
);
const connectingLabel = computed(() => 'Connecting to server');

  // Data

  const xashCanvasElement = ref<HTMLCanvasElement>();
  const engineReady = ref(XashLoader.isEngineUp());
  const qMenuOpen = ref(false);
  const qMenuInitialTab = ref<'Spawnlists' | 'Entities'>('Spawnlists');
  const stackerDirection = ref<'front' | 'back' | 'left' | 'right' | 'up' | 'down'>('front');
  const activeToolMode = ref('');
  const isMafia = ref(false);
  const jobPickerOpen = ref(false);
  const jobsLoading = ref(false);
  const jobError = ref('');
  const jobs = ref<JobOption[]>([]);
  let jobLoadTimer: number | undefined;

  interface JobOption {
    id: number;
    name: string;
    salary: number;
    description?: string;
    weapons?: string[];
  }

  function toggleQMenu() {
    if (qMenuOpen.value) {
      closeQMenu();
    } else {
      void openQMenu('Spawnlists');
    }
  }

  async function openQMenu(tab: 'Spawnlists' | 'Entities') {
    jobPickerOpen.value = false;
    entityPickerOpen.value = false;
    if (document.pointerLockElement) document.exitPointerLock();
    qMenuInitialTab.value = tab;
    qMenuOpen.value = false;
    await nextTick();
    qMenuOpen.value = true;
  }

  function closeQMenu() {
    qMenuOpen.value = false;
    xashCanvasElement.value?.focus();
  }

  function executeQMenuCommand(command: string) {
    XashLoader.exec(command);
    closeQMenu();
  }

  function executeQMenuToolCommand(command: string) {
    XashLoader.exec(command);
  }

  function changeStackerDirection(direction: typeof stackerDirection.value) {
    stackerDirection.value = direction;
    XashLoader.exec(`arp_stacker_direction ${direction}`);
  }
const entityPickerOpen = ref(false);
const entitiesLoading = ref(false);
const entityError = ref('');
const entities = ref<EntityOption[]>([]);
let entityLoadTimer: number | undefined;

interface EntityOption {
  name: string;
  price: number;
  command: string;
}

function loadEntities() {
  entitiesLoading.value = true;
  entityError.value = '';
  entities.value = [];
  if (entityLoadTimer !== undefined) window.clearTimeout(entityLoadTimer);
  XashLoader.exec('arp_listentities');
  entityLoadTimer = window.setTimeout(() => {
    entitiesLoading.value = false;
    entityError.value = 'The server did not return an entity list.';
    entityLoadTimer = undefined;
  }, 5000);
}

function toggleEntityPicker() {
  if (entityPickerOpen.value) {
    closeEntityPicker();
    return;
  }
  qMenuOpen.value = false;
  jobPickerOpen.value = false;
  if (document.pointerLockElement) document.exitPointerLock();
  entityPickerOpen.value = true;
  loadEntities();
}

function closeEntityPicker() {
  entityPickerOpen.value = false;
  xashCanvasElement.value?.focus();
}

function chooseEntity(entity: EntityOption) {
  XashLoader.exec(entity.command);
  closeEntityPicker();
}

  function loadJobs() {
    jobsLoading.value = true;
    jobError.value = '';
    jobs.value = [];
    if (jobLoadTimer !== undefined) window.clearTimeout(jobLoadTimer);
    XashLoader.exec('arp_listjobs');
    jobLoadTimer = window.setTimeout(() => {
      jobsLoading.value = false;
      jobError.value = 'The server did not return a job list.';
      jobLoadTimer = undefined;
    }, 5000);
  }

  function toggleJobPicker() {
    if (jobPickerOpen.value) {
      closeJobPicker();
      return;
    }
    qMenuOpen.value = false;
    entityPickerOpen.value = false;
    if (document.pointerLockElement) document.exitPointerLock();
    jobPickerOpen.value = true;
    loadJobs();
  }

  function closeJobPicker() {
    jobPickerOpen.value = false;
    xashCanvasElement.value?.focus();
  }

  function chooseJob(job: JobOption) {
    XashLoader.exec(`arp_choosejob ${job.id}`);
    closeJobPicker();
  }

  function handleQMenuShortcut(event: KeyboardEvent) {
    if (event.key.toLowerCase() !== 'q' || event.repeat || event.altKey || event.ctrlKey || event.metaKey) {
      return;
    }
    const target = event.target;
    if (target instanceof HTMLElement &&
      (target.isContentEditable || target.closest('input, textarea, select, [contenteditable="true"]'))) {
      return;
    }
    if (!engineReady.value || connectionLost.value) return;
    event.preventDefault();
    toggleQMenu();
  }

  function handleServerConsoleLine(event: Event) {
    const line = (event as CustomEvent<{ line?: string }>).detail?.line;
    if (typeof line !== 'string') return;
    const toolMode = /\[TOOLMODE\]\s+([a-z0-9_]+)/i.exec(line);
    if (toolMode) activeToolMode.value = toolMode[1].toLowerCase();
    const mafiaJob = /\[MAFIAJOB\]\s+([01])/.exec(line);
    if (mafiaJob) isMafia.value = mafiaJob[1] === '1';
    const job = /\[RP_JOB\]\s+(\d+)\|([^|]*)\|(\d+)/.exec(line);
    if (job) {
      const id = Number(job[1]);
      const meta = jobMetaById.get(id);
      jobs.value.push({
        id,
        name: job[2],
        salary: Number(job[3]),
        description: meta?.description || '',
        weapons: meta?.weapons || [],
      });
    }

    const jobErrorMatch = /\[RP_JOB_ERROR\]\s*(.*)/.exec(line);
    if (jobErrorMatch) {
      if (jobLoadTimer !== undefined) window.clearTimeout(jobLoadTimer);
      jobLoadTimer = undefined;
      jobsLoading.value = false;
      jobError.value = jobErrorMatch[1] || 'Could not load jobs.';
    }
    if (/\[RP_JOB_END\]\s+\d+/.test(line)) {
      if (jobLoadTimer !== undefined) window.clearTimeout(jobLoadTimer);
      jobLoadTimer = undefined;
      jobsLoading.value = false;
      if (!jobs.value.length) jobError.value = 'No jobs are configured for this map.';
    }
    const ent = /\[RP_ENT\]\s+([^|]*)\|(\d+)\|(.+)/.exec(line);
    if (ent) {
      entities.value.push({ name: ent[1], price: Number(ent[2]), command: ent[3].trim() });
    }
    if (/\[RP_ENT_END\]\s+\d+/.test(line)) {
      if (entityLoadTimer !== undefined) window.clearTimeout(entityLoadTimer);
      entityLoadTimer = undefined;
      entitiesLoading.value = false;
      if (!entities.value.length) entityError.value = 'No entities are available.';
    }
  }

  /**
   * The Vue HUD is off unless explicitly asked for. Its values are
   * JS-simulated (see TSHud.vue), so while the real client is live it
   * contradicts the engine's own HUD. `?hud=vue` brings it back for an
   * A/B; anything else hides it.
   */
  const showVueHud =
    new URLSearchParams(window.location.search).get('hud') === 'vue';

  /**
   * The modern buy menu's own mount.
   *
   * The player chooses the menu in the ESC options overlay, and the
   * choice is persisted, so this is read from the store rather than
   * from the URL. `?nohud=1` is the isolation switch for the
   * keyboard: the panel takes keys from the game, so it stays out of
   * that test too.
   */
  const modernBuyMenu = computed(() => tsConfig.value?.buyMenu === 'modern');
  const hudIsolation =
    new URLSearchParams(window.location.search).get('nohud') === '1';
  const showModernBuyPanel = computed(
    () => modernBuyMenu.value && !hudIsolation,
  );

  /**
   * Focus the canvas and grab pointer lock on first press.
   *
   * Both are required for engine input and neither happens on their own:
   *
   *  - Without `tabindex` the canvas is not focusable, so
   *    `document.activeElement` stays `<body>` and keyboard events never
   *    reach the WASM module. The player can't press W/A/S/D.
   *
   *  - Pointer lock has to be requested from inside a user gesture.
   *    Browsers reject it from a timer or a promise chain, and xash's
   *    engine calls `emscripten_request_pointerlock` from C, which is
   *    never a gesture context. Doing it here — on the DOM pointerdown
   *    — is the only place it reliably succeeds. Without lock the
   *    engine gets absolute mouse coordinates instead of relative
   *    deltas, so look-aim is unusable.
   *
   * Buy-menu open/close still re-balances lock in TSHud's
   * `syncPointerLock()`; this just establishes the baseline.
   */
  function engageInput() {
    const canvas = xashCanvasElement.value
    if (!canvas) return
    canvas.focus()
    // Re-engaging the game restarts the Escape sequence: the next Escape
    // releases the mouse again rather than opening the overlay.
    notePointerLocked()
    // A DOM MENU OWNS THE POINTER WHILE IT IS ON SCREEN.
    //
    // Under the pointer lock the browser delivers every mouse event to the
    // lock target - the canvas - no matter what is painted over it. So a
    // lock taken back while the buy panel is open makes the panel's
    // buttons DEAD: they look enabled, and clicking them does nothing.
    // That was issue #118.
    //
    // `syncPointerLock()` in `TSHud.vue` normally keeps the lock out while
    // the panel is up, but this handler is a SECOND way in: it is bound to
    // the canvas's `@pointerdown`, so one click on the game view used to
    // take the lock back and break the panel.
    //
    // The focus and the Escape-sequence reset above still happen - the
    // player did press something, and the game should know. Only the LOCK
    // is withheld, because the lock is what steals the panel's clicks.
    const menuOwnsPointer = isDomMenuOnScreen()
    if (!menuOwnsPointer && document.pointerLockElement !== canvas) {
      canvas.requestPointerLock?.().catch(() => {
        // Rejection just means the next click will do it.
      })
    }
    // Single line on every canvas pointer-down. Distinguishes
    // "click never reached the canvas DOM" from "click reached the
    // canvas but the engine dropped it" in one round. Cheap enough
    // to keep on permanently — keeps the console legible because it
    // only fires on a real press.
    console.log(
      '[bridge-input] canvas pointerdown activeEl=',
      document.activeElement?.id ?? document.activeElement?.tagName ?? null,
      'lock=',
      document.pointerLockElement?.id ?? 'free'
    )
  }

  // Hooks

  /**
   * Input bridge installation.
   *
   * D.7.37: this used to live in TSHud.vue's onMounted, which meant
   * hiding the Vue HUD (`?hud=engine`, the default now) silently
   * disabled ALL keyboard and mouse-button input. Input is not the HUD's
   * job, so it is installed here instead — the component that owns the
   * canvas.
   *
   * `?nohud=1` still skips it, for the isolation test that tells us
   * whether the HUD is implicated in any remaining input problem.
   */
  let stopKeyboardBridge: (() => void) | null = null;

  /** Uninstalls the pointer-ownership rules (see `pointer-ownership.ts`). */
  let stopCanvasMouseGuard: (() => void) | null = null;

  onMounted(() => {
    window.addEventListener('keydown', handleQMenuShortcut, true);
    window.addEventListener('xash:stdout', handleServerConsoleLine);
    window.addEventListener('xash:stderr', handleServerConsoleLine);
    XashLoader.onEngineUp(() => {
      engineReady.value = true;
    });
    if (
      selectedGame.value.name === 'The Specialists' &&
      new URLSearchParams(window.location.search).get('nohud') !== '1'
    ) {
      // `give` and friends are gated behind sv_cheats; TS's own rules
      // enable it anyway (TSGameRules.enabledCheats).
      XashLoader.exec('sv_cheats 1');
      stopKeyboardBridge = startKeyboardBridge();
      tryAttachMouseBridge();
      logDebug('[input] keyboard + mouse bridges installed');
    } else {
      logDebug('[input] TS-only keyboard/mouse bridges NOT installed');
    }
  });

  onBeforeUnmount(() => {
    if (jobLoadTimer !== undefined) window.clearTimeout(jobLoadTimer);
    jobLoadTimer = undefined;
    if (entityLoadTimer !== undefined) window.clearTimeout(entityLoadTimer);
    entityLoadTimer = undefined;
    window.removeEventListener('keydown', handleQMenuShortcut, true);
    window.removeEventListener('xash:stdout', handleServerConsoleLine);
    window.removeEventListener('xash:stderr', handleServerConsoleLine);
    stopKeyboardBridge?.();
    stopKeyboardBridge = null;
  });

  onMounted(() => {
    xashCanvas.value = xashCanvasElement.value;
    // A DOM menu owns the pointer while it is on screen: the canvas must
    // not take the mouse, or the menu's buttons go dead under the pointer
    // lock. Installed here, on the component that owns the canvas.
    if (xashCanvasElement.value) {
      stopCanvasMouseGuard = installPointerOwnership(xashCanvasElement.value);
    }
  });

  onBeforeUnmount(() => {
    stopCanvasMouseGuard?.();
    stopCanvasMouseGuard = null;
  });
</script>

<style scoped lang="scss">
  /* The escape hint: a quiet toast at the top of the canvas. */
  .escape-hint {
    position: absolute;
    top: 1.25rem;
    left: 50%;
    transform: translateX(-50%);
    padding: 0.5rem 1rem;
    border: 1px solid rgba(120, 220, 150, 0.55);
    border-radius: 0.35rem;
    background: rgba(2, 14, 7, 0.86);
    color: #b9e9c9;
    font-family: var(--xash-font-mono, monospace);
    font-size: 0.85rem;
    letter-spacing: 0.04em;
    white-space: nowrap;
    pointer-events: none;
    z-index: 18;
  }

  .lost {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    background: rgba(1, 10, 4, 0.94);
    z-index: 20;

    &__panel {
      text-align: center;
      padding: 2rem 2.5rem;
      border: 1px solid rgba(255, 92, 92, 0.4);
      background: rgba(1, 10, 4, 0.88);
      max-width: 30rem;
    }

    &__title {
      margin: 0 0 0.75rem;
      font-family: var(--ts-font-mono, monospace);
      font-size: 1.05rem;
      letter-spacing: 0.22em;
      text-transform: uppercase;
      color: var(--ts-error, #ff5c5c);
    }

    &__body {
      margin: 0 0 1.5rem;
      font-family: var(--ts-font-mono, monospace);
      font-size: 0.8rem;
      line-height: 1.5;
      letter-spacing: 0.04em;
      color: rgba(216, 255, 226, 0.78);
    }

    &__countdown {
      margin: 0 0 1.25rem;
      font-family: var(--ts-font-mono, monospace);
      font-size: 0.72rem;
      letter-spacing: 0.12em;
      text-transform: uppercase;
      color: rgba(216, 255, 226, 0.5);
    }

    &__btn {
      font-family: var(--ts-font-mono, monospace);
      font-size: 0.78rem;
      letter-spacing: 0.18em;
      text-transform: uppercase;
      color: var(--ts-error, #ff5c5c);
      background: transparent;
      border: 1px solid var(--ts-error, #ff5c5c);
      padding: 0.6rem 1.6rem;
      cursor: pointer;

      &:hover {
        background: rgba(255, 92, 92, 0.14);
      }
    }
  }

  .connecting {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 2.2rem;
    background: var(--ts-void, #010a04);
    z-index: 9;

    /* The mark is masked so it takes the accent colour. */
    &__mark {
      height: clamp(96px, 18vh, 168px);
      aspect-ratio: 1;
      background-color: var(--ts-signal);
      -webkit-mask: url('../assets/brand/xashdrp-mark.svg') no-repeat center / contain;
      mask: url('../assets/brand/xashdrp-mark.svg') no-repeat center / contain;
      animation: xash-breathe 2.8s var(--ts-ease) infinite;
    }

    &__label {
      margin: 0;
      font-family: var(--ts-font-mono, monospace);
      font-size: 0.78rem;
      letter-spacing: 0.22em;
      text-transform: uppercase;
      color: var(--ts-warn, #ffc44d);
    }
  }

  .qmenu-toggle {
    position: fixed;
    top: 1rem;
    right: 1rem;
    z-index: 19;
    padding: 0.45rem 0.8rem;
    border: 1px solid #353535;
    background: #777;
    color: #f0f0f0;
    font: 12px Arial, Helvetica, sans-serif;
    box-shadow: inset 1px 1px #aaa, inset -1px -1px #555;
    cursor: pointer;

    &:hover {
      background: #898989;
    }

    &:active {
      background: #666;
      box-shadow: inset 1px 1px #444, inset -1px -1px #999;
    }
  }

  .rp-menu-buttons {
    position: fixed;
    right: 1rem;
    bottom: 1rem;
    z-index: 19;
    display: flex;
    gap: 0.25rem;

    button {
      padding: 0.45rem 0.7rem;
      border: 1px solid #353535;
      background: #777;
      color: #f0f0f0;
      font: 12px Arial, Helvetica, sans-serif;
      box-shadow: inset 1px 1px #aaa, inset -1px -1px #555;
      cursor: pointer;

      &:hover {
        background: #898989;
      }

      &:active {
        background: #666;
        box-shadow: inset 1px 1px #444, inset -1px -1px #999;
      }
    }
  }

  .job-picker {
    position: fixed;
    top: 50%;
    left: 50%;
    transform: translate(-50%, -50%);
    z-index: 21;
    box-sizing: border-box;
    display: flex;
    flex-direction: column;
    width: min(24rem, calc(100vw - 2rem));
    max-height: min(70vh, 34rem);
    overflow: hidden;
    border: 1px solid #292929;
    background: #666;
    color: #f1f1f1;
    font: 12px Arial, Helvetica, sans-serif;
    box-shadow: 1px 1px 3px #111;

    &__header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      flex: 0 0 28px;
      gap: 0.5rem;
      padding: 3px 4px 3px 8px;
      border-bottom: 1px solid #454545;
      background: #777;

      h2 {
        margin: 0;
        color: #f3f3f3;
        font-size: 12px;
        font-weight: normal;
      }

      .job-picker__close {
        display: grid;
        width: 20px;
        height: 20px;
        place-items: center;
        border: 1px solid #393939;
        background: #888;
        color: #fff;
        font: 14px Arial, Helvetica, sans-serif;
        cursor: pointer;
        box-shadow: inset 1px 1px #aaa, inset -1px -1px #555;

        &:hover {
          background: #999;
        }
      }
    }

    > p {
      padding: 12px;
    }

    &__list {
      display: grid;
      gap: 5px;
      overflow-y: auto;
      padding: 8px;

      .job-picker__job {
        display: flex;
        flex-direction: column;
        align-items: stretch;
        justify-content: space-between;
        gap: 4px;
        height: auto;
        overflow: visible;
        min-height: 34px;
        padding: 6px 9px;
        border: 1px solid #383838;
        background: #929292;
        color: #f4f4f4;
        font: inherit;
        text-align: left;
        cursor: pointer;
        box-shadow: inset 1px 1px #c0c0c0, inset -1px -1px #5a5a5a;

        &--row {
          flex-direction: row;
          align-items: center;
          justify-content: space-between;
          gap: 12px;
          padding: 6px 9px;
        }

        strong {
          font-weight: normal;
        }

        &:hover {
          background: #a0a0a0;
        }

        &:active {
          background: #818181;
          box-shadow: inset 1px 1px #555, inset -1px -1px #bbb;
        }
      }

      .job-picker__salary {
        flex: 0 0 auto;
        color: #f4f4f4;
      }
    }

    &__error {
      color: #ffe0e0;
    }
  }
@keyframes xash-breathe {
  0%,
  100% {
    opacity: 1;
    filter: drop-shadow(0 0 18px rgba(0, 255, 65, 0.55));
  }
  50% {
    opacity: 0.55;
    filter: drop-shadow(0 0 34px rgba(0, 255, 65, 0.25));
  }
}
</style>
