<template>
  <div v-if="loading" class="loading"></div>
  <canvas
    id="canvas"
    ref="xashCanvasElement"
    class="emscripten"
    tabindex="0"
    oncontextmenu="event.preventDefault()"
    @pointerdown="focusCanvas"
  ></canvas>
  <TransitionGroup
    v-if="activeXash"
    name="hud-notification"
    tag="div"
    class="hud-notifications"
    aria-live="polite"
  >
    <article
      v-for="notification in hudNotifications"
      :key="notification.id"
      class="hud-notification"
    >
      <img :src="helpIcon" alt="" aria-hidden="true" />
      <span>{{ notification.text }}</span>
    </article>
  </TransitionGroup>
  <QMenu
    v-if="activeXash && qMenuVisible"
    :stacker-direction="stackerDirection"
    :active-tool-mode="activeToolMode"
    :is-mafia="isMafia"
    @close="closeQMenu"
    @command="executeQMenuCommand"
    @tool-command="executeQMenuToolCommand"
    @stacker-direction-change="changeStackerDirection"
  />
  <button
    v-if="activeXash"
    class="jobs-toggle"
    type="button"
    @click="toggleJobPicker"
  >
    Jobs
  </button>
  <button
    v-if="activeXash"
    class="entities-toggle"
    type="button"
    @click="toggleEntityPicker"
  >
    Entities
  </button>
  <button
    v-if="activeXash"
    class="props-toggle"
    type="button"
    @click="togglePropsPicker"
  >
    Props
  </button>
  <section
    v-if="activeXash && jobPickerVisible"
    class="job-picker"
    role="dialog"
    aria-labelledby="job-picker-title"
  >
    <header class="job-picker-header">
      <h2 id="job-picker-title">Choose your job</h2>
      <button type="button" aria-label="Close job menu" @click="closeJobPicker">
        Close
      </button>
    </header>
    <input
      v-model="jobSearch"
      class="job-search"
      type="search"
      aria-label="Search jobs"
      placeholder="Search jobs"
    />
    <p v-if="jobError" class="job-error" role="alert">{{ jobError }}</p>
    <p v-else-if="jobsLoading" class="job-status" role="status">
      Loading jobs…
    </p>
    <div v-else class="job-grid">
      <button
        v-for="job in filteredJobs"
        :key="job.name"
        class="job-card"
        type="button"
        @click="chooseJob(job)"
      >
        <strong>{{ job.name }}</strong>
        <span>${{ job.salary }}/hour</span>
      </button>
      <p v-if="!filteredJobs.length" class="job-status">
        No matching jobs.
      </p>
    </div>
  </section>
  <section
    v-if="activeXash && entityPickerVisible"
    class="job-picker"
    role="dialog"
    aria-labelledby="entity-picker-title"
  >
    <header class="job-picker-header">
      <h2 id="entity-picker-title">Entities</h2>
      <button type="button" aria-label="Close entities menu" @click="closeEntityPicker">
        Close
      </button>
    </header>
    <div class="job-grid">
    <button class="job-card" type="button" @click="spawnMoneyPrinter">
      <strong>Money Printer</strong>
      <span>$5,000</span>
    </button>
    <button
      v-for="item in bitminerEntities"
      :key="item.key"
      class="job-card"
      type="button"
      @click="spawnBitminerEntity(item.key)"
    >
      <strong>{{ item.name }}</strong>
      <span>${{ item.price }}</span>
    </button>
    <template v-if="isMafia">
      <button
        v-for="item in cokeEntities"
        :key="item.key"
        class="job-card"
        type="button"
        @click="spawnCokeEntity(item.key)"
      >
        <strong>{{ item.name }}</strong>
        <span>${{ item.price }}</span>
      </button>
    </template>
    </div>
  </section>
  <section
    v-if="activeXash && propsPickerVisible"
    class="job-picker"
    role="dialog"
    aria-labelledby="props-picker-title"
  >
    <header class="job-picker-header">
      <h2 id="props-picker-title">Props</h2>
      <button type="button" aria-label="Close props menu" @click="closePropsPicker">
        Close
      </button>
    </header>
    <div class="job-grid">
      <button
        v-for="prop in props"
        :key="prop.id"
        class="job-card"
        type="button"
        @click="spawnProp(prop)"
      >
        <strong>{{ prop.name }}</strong>
      </button>
    </div>
  </section>
</template>

<script setup lang="ts">
  import { storeToRefs } from 'pinia';
  import { useXashStore } from '/@/stores/store.ts';
  import { computed, nextTick, onMounted, onUnmounted, ref } from 'vue';
  import { XashLoader } from '/@/services';
  import QMenu from '/@/components/QMenu.vue';
  import setCanvasLoading from '/@/utils/setCanvasLoading.ts';
  import helpIcon from '/@/assets/help.png';
  import notificationSoundUrl from '../../dmrp/sound/drip1.wav';
  import dmrpLiblist from '../../dmrp/liblist.gam?raw';
  import dmrpGameInfo from '../../dmrp/gameinfo.txt?raw';

  // Dependencies

  const store = useXashStore();
  const { loading, xashCanvas, selectedGame, enableCheats } = storeToRefs(store);
  const { onStartLoading, onEndLoading } = store;

  // The bridge + TS client URL launches the bundled game directly.
  const GAME_ARCHIVES = [
    { gameDirectory: 'valve' as const, fileName: 'valve.pk3' },
    {
      gameDirectory: 'dmrp' as const,
      fileName: 'dmrp.zip',
      cacheKey: 'xash3drp-downtown-assets-v23',
      liblist: dmrpLiblist,
      gameInfo: dmrpGameInfo,
    },
  ];
  const AUTOSTART_GAME = 'dmrp';

  // Data

  const xashCanvasElement = ref<HTMLCanvasElement>();
  const activeXash = ref<{
    Cmd_ExecuteString: (command: string) => void;
  }>();
  const jobPickerVisible = ref(false);
  const entityPickerVisible = ref(false);
  const propsPickerVisible = ref(false);
  const qMenuVisible = ref(false);
  // Toolgun mode reported by the server (e.g. 'freeze', 'stacker').
  const activeToolMode = ref('');
  // Set from the server's "[MAFIAJOB] 1/0" console line (HarbuRP_Cocaine).
  const isMafia = ref(false);
  const hudNotifications = ref<{ id: number; text: string }[]>([]);
  const notificationTimers = new Map<number, number>();
  let nextNotificationId = 0;
  const stackerDirection = ref<'front' | 'back' | 'left' | 'right' | 'up' | 'down'>('front');
  const jobsLoading = ref(false);
  const jobSearch = ref('');
  const jobError = ref('');
  const jobs = ref<JobOption[]>([]);
  const filteredJobs = computed(() => {
    const search = jobSearch.value.trim().toLocaleLowerCase();
    return jobs.value.filter((job) =>
      job.name.toLocaleLowerCase().includes(search),
    );
  });

  interface JobOption {
    id: number;
    name: string;
    salary: number;
  }

  interface PropOption {
    id: string;
    name: string;
  }

  const props: PropOption[] = [
    { id: 'button', name: 'Button' },
    { id: 'gate', name: 'Gate' },
    { id: 'door', name: 'Door' },
    { id: 'doorframe', name: 'Door Frame' },
    { id: 'fence', name: 'Fence' },
  ];

  // Methods

  const toggleConsole = () => {
    activeXash.value?.Cmd_ExecuteString('toggleconsole');
  };

  const loadJobs = async () => {
    jobsLoading.value = true;
    jobError.value = '';

    try {
      const bridge = new URLSearchParams(window.location.search).get('bridge');
      if (!bridge) throw new Error('The game bridge URL is missing.');

      const endpoint = new URL(bridge);
      endpoint.protocol = endpoint.protocol === 'wss:' ? 'https:' : 'http:';
      endpoint.pathname = '/jobs';
      endpoint.search = '';
      endpoint.hash = '';

      const response = await fetch(endpoint, { cache: 'no-store' });
      if (!response.ok) throw new Error(`Job list request failed (${response.status}).`);

      const payload: unknown = await response.json();
      if (
        typeof payload !== 'object' ||
        payload === null ||
        !('jobs' in payload) ||
        !Array.isArray(payload.jobs)
      ) {
        throw new Error('The server returned an invalid job list.');
      }

      jobs.value = payload.jobs.filter(
        (job): job is JobOption =>
          typeof job === 'object' &&
          job !== null &&
          'id' in job &&
          typeof job.id === 'number' &&
          'name' in job &&
          typeof job.name === 'string' &&
          'salary' in job &&
          typeof job.salary === 'number',
      );
      if (!jobs.value.length) throw new Error('No jobs are configured for this map.');
    } catch (error) {
      jobError.value =
        error instanceof Error ? error.message : 'Could not load the job list.';
    } finally {
      jobsLoading.value = false;
    }
  };

  const toggleJobPicker = async () => {
    jobPickerVisible.value = !jobPickerVisible.value;
    if (jobPickerVisible.value) {
      if (document.pointerLockElement) document.exitPointerLock();
      await loadJobs();
    }
  };

  const closeJobPicker = () => {
    jobPickerVisible.value = false;
    focusCanvas();
  };

  const toggleEntityPicker = () => {
    entityPickerVisible.value = !entityPickerVisible.value;
    if (entityPickerVisible.value) {
      propsPickerVisible.value = false;
      // Refresh the Mafia flag (server replies with "[MAFIAJOB] 1/0").
      activeXash.value?.Cmd_ExecuteString('arp_mafiacheck');
    }
    if (entityPickerVisible.value && document.pointerLockElement) {
      document.exitPointerLock();
    }
  };

  const togglePropsPicker = () => {
    propsPickerVisible.value = !propsPickerVisible.value;
    if (propsPickerVisible.value) {
      entityPickerVisible.value = false;
      jobPickerVisible.value = false;
      if (document.pointerLockElement) document.exitPointerLock();
    }
  };

  const closePropsPicker = () => {
    propsPickerVisible.value = false;
    focusCanvas();
  };

  const closeEntityPicker = () => {
    entityPickerVisible.value = false;
    focusCanvas();
  };

  const spawnMoneyPrinter = () => {
    activeXash.value?.Cmd_ExecuteString('arp_spawnprinter');
    closeEntityPicker();
  };

  // Mafia cocaine supplies, listed only while isMafia is true. The server (HarbuRP_Cocaine)
  // still checks the job and charges the wallet on every purchase.
  const cokeEntities = [
    { key: 'plantpot', name: 'Cocaine Plant', price: '1,000' },
    { key: 'stove', name: 'Stove', price: '1,000' },
    { key: 'pan', name: 'Stove Pot', price: '1,000' },
    { key: 'gasoline', name: 'Gasoline', price: '1,000' },
  ];

  // Bitcoin mining pieces, available to every job. HarbuRP_Bitminer re-checks the wallet and
  // charges the price on every purchase (keys match its arp_spawnbm command).
  const bitminerEntities = [
    { key: 'miner1', name: 'Bitminer 1', price: '1,000' },
    { key: 'miner2', name: 'Bitminer 2', price: '1,000' },
    { key: 'miner3', name: 'Bitminer 3', price: '1,000' },
    { key: 'rack', name: 'Bitminer Rack', price: '1,000' },
    { key: 'plug1', name: 'Bitminer Plug 1', price: '1,000' },
    { key: 'plug2', name: 'Bitminer Plug 2', price: '1,000' },
    { key: 'plug3', name: 'Bitminer Plug 3', price: '1,000' },
    { key: 'generator', name: 'Generator', price: '5,000' },
  ];

  const spawnBitminerEntity = (key: string) => {
    activeXash.value?.Cmd_ExecuteString(`arp_spawnbm ${key}`);
    closeEntityPicker();
  };

  const spawnCokeEntity = (key: string) => {
    activeXash.value?.Cmd_ExecuteString(`arp_spawncoke ${key}`);
    closeEntityPicker();
  };

  const spawnProp = (prop: PropOption) => {
    activeXash.value?.Cmd_ExecuteString(`arp_spawnprop ${prop.id}`);
    closePropsPicker();
  };

  const chooseJob = (job: JobOption) => {
    activeXash.value?.Cmd_ExecuteString(`arp_choosejob ${job.id}`);
    closeJobPicker();
  };

  const closeQMenu = () => {
    qMenuVisible.value = false;
    focusCanvas();
  };

  const executeQMenuCommand = (command: string) => {
    activeXash.value?.Cmd_ExecuteString(command);
    closeQMenu();
  };

  const executeQMenuToolCommand = (command: string) => {
    activeXash.value?.Cmd_ExecuteString(command);
  };

  // The server prints "[TOOLMODE] <mode>" to the player's console whenever the
  // toolgun mode changes (right-click, Q menu, or on join).
  const TOOL_MODE_LINE = /\[TOOLMODE\]\s+([a-z0-9_]+)/i;
  const MAFIA_JOB_LINE = /\[MAFIAJOB\]\s+([01])/;
  const HUD_NOTIFICATION_LINE = /^\s*\[RP_NOTIFY:(\d+)\](.*)$/;
  const handleConsoleLine = (line: string) => {
    const notification = HUD_NOTIFICATION_LINE.exec(line);
    if (notification) {
      const durationMs = Math.min(30000, Math.max(1000, Number(notification[1])));
      showHudNotification(notification[2], durationMs);
      return;
    }

    const mafia = MAFIA_JOB_LINE.exec(line);
    if (mafia) {
      isMafia.value = mafia[1] === '1';
      return;
    }

    const match = TOOL_MODE_LINE.exec(line);
    if (match) activeToolMode.value = match[1].toLowerCase();
  };
  let stopConsoleListener: (() => void) | undefined;

  const changeStackerDirection = (direction: typeof stackerDirection.value) => {
    stackerDirection.value = direction;
    executeQMenuToolCommand(`arp_stacker_direction ${direction}`);
  };

  const showHudNotification = (text: string, durationMs: number) => {
    const trimmedText = text.trim();
    if (!trimmedText) return;

    const id = ++nextNotificationId;
    hudNotifications.value.push({ id, text: trimmedText });
    const sound = new Audio(notificationSoundUrl);
    void sound
      .play()
      .catch((error) =>
        console.warn('Could not play the HUD notification sound:', error),
      );
    const timer = window.setTimeout(() => {
      hudNotifications.value = hudNotifications.value.filter(
        (notification) => notification.id !== id,
      );
      notificationTimers.delete(id);
    }, durationMs);
    notificationTimers.set(id, timer);
  };

  const isTextEntryTarget = (target: EventTarget | null) =>
    target instanceof HTMLElement &&
    (target.isContentEditable || Boolean(target.closest('input, textarea, select')));

  const handleUndoShortcut = (event: KeyboardEvent) => {
    const undoPressed = event.code === 'KeyZ' || event.key.toLocaleLowerCase() === 'z';
    if (!activeXash.value || !undoPressed || isTextEntryTarget(event.target)) return;

    event.preventDefault();
    event.stopImmediatePropagation();
    if (!event.repeat) activeXash.value.Cmd_ExecuteString('arp_undo');
  };

  const handleUndoKeyup = (event: KeyboardEvent) => {
    const undoPressed = event.code === 'KeyZ' || event.key.toLocaleLowerCase() === 'z';
    if (!activeXash.value || !undoPressed || isTextEntryTarget(event.target)) return;

    event.preventDefault();
    event.stopImmediatePropagation();
  };

  const handleQMenuShortcut = (event: KeyboardEvent) => {
    if (!activeXash.value) return;

    const qPressed = event.code === 'KeyQ' || event.key.toLocaleLowerCase() === 'q';
    const textEntryFocused = isTextEntryTarget(event.target);

    if (qMenuVisible.value) {
      if (event.key === 'Escape') {
        event.preventDefault();
        event.stopImmediatePropagation();
        closeQMenu();
        return;
      }

      if (qPressed && !textEntryFocused && !event.repeat) {
        event.preventDefault();
        event.stopImmediatePropagation();
        closeQMenu();
        return;
      }

      event.stopImmediatePropagation();
      return;
    }

    if (!qPressed || textEntryFocused) return;

    event.preventDefault();
    event.stopImmediatePropagation();
    if (event.repeat) return;

    jobPickerVisible.value = false;
    entityPickerVisible.value = false;
    propsPickerVisible.value = false;
    if (document.pointerLockElement) document.exitPointerLock();
    qMenuVisible.value = true;
  };

  const handleQMenuKeyup = (event: KeyboardEvent) => {
    if (!activeXash.value) return;

    const qPressed = event.code === 'KeyQ' || event.key.toLocaleLowerCase() === 'q';
    if (!qMenuVisible.value && !qPressed) return;

    event.preventDefault();
    event.stopImmediatePropagation();
  };

  const handleConsoleShortcut = (event: KeyboardEvent) => {
    if (
      !activeXash.value ||
      event.repeat ||
      (event.code !== 'Backquote' && event.key !== '~')
    ) {
      return;
    }

    const target = event.target;
    if (
      target instanceof HTMLElement &&
      (target.isContentEditable || target.closest('input, textarea, select'))
    ) {
      return;
    }

    event.preventDefault();
    event.stopImmediatePropagation();
    toggleConsole();
  };

  const focusCanvas = () => {
    xashCanvasElement.value?.focus({ preventScroll: true });
  };

  const autoStart = async () => {
    const params = new URLSearchParams(window.location.search);
    const autoStartRequested =
      params.has('autostart') ||
      (params.has('bridge') && params.get('tsclient') === '1');
    if (!autoStartRequested) return;

    await nextTick();
    if (!xashCanvas.value || !selectedGame.value) {
      console.error('Autostart: canvas or game not ready');
      return;
    }

    try {
      const xash = await XashLoader.startGameWithArchives(
        GAME_ARCHIVES.map(({ fileName, cacheKey, ...archive }) => ({
          ...archive,
          url: `${import.meta.env.BASE_URL}game/${fileName}${cacheKey ? `?v=${cacheKey}` : ''}`,
        })),
        {
          canvas: xashCanvas.value,
          selectedGame: selectedGame.value,
          launchOptions: `-game ${AUTOSTART_GAME}`,
          enableConsole: true,
          enableCheats: false,
          onStartLoading,
          onEndLoading,
          setCanvasLoading,
        },
      );
      activeXash.value = xash;
      focusCanvas();

      try {
        await XashLoader.onAfterLoad({
          xash,
          selectedGame: selectedGame.value,
          customGameArg: AUTOSTART_GAME,
          enableCheats: enableCheats.value,
        });
      } catch (e) {
        console.warn('Autostart: onAfterLoad failed (continuing)', e);
      }
    } catch (error) {
      console.error('Autostart failed:', error);
      onEndLoading();
    }
  };

  // Hooks

  onMounted(() => {
    xashCanvas.value = xashCanvasElement.value;
    stopConsoleListener = XashLoader.onConsoleLine(handleConsoleLine);
    window.addEventListener('keydown', handleUndoShortcut, true);
    window.addEventListener('keyup', handleUndoKeyup, true);
    window.addEventListener('keydown', handleQMenuShortcut, true);
    window.addEventListener('keyup', handleQMenuKeyup, true);
    window.addEventListener('keydown', handleConsoleShortcut, true);
    autoStart();
  });

  onUnmounted(() => {
    for (const timer of notificationTimers.values()) window.clearTimeout(timer);
    notificationTimers.clear();
    window.removeEventListener('keydown', handleUndoShortcut, true);
    window.removeEventListener('keyup', handleUndoKeyup, true);
    stopConsoleListener?.();
    window.removeEventListener('keydown', handleQMenuShortcut, true);
    window.removeEventListener('keyup', handleQMenuKeyup, true);
    window.removeEventListener('keydown', handleConsoleShortcut, true);
  });
</script>

<style scoped lang="scss">
  .hud-notifications {
    position: fixed;
    right: 20px;
    bottom: 100px;
    z-index: 30;
    display: flex;
    max-width: calc(100vw - 40px);
    flex-direction: column;
    align-items: flex-end;
    gap: 8px;
    pointer-events: none;
  }

  .hud-notification {
    display: flex;
    width: min(420px, calc(100vw - 40px));
    min-height: 44px;
    box-sizing: border-box;
    align-items: center;
    gap: 10px;
    padding: 9px 12px;
    border-radius: 5px;
    background: rgb(0 0 0 / 78.4%);
    color: #fff;
    font-family: "Trebuchet MS", "Verdana", sans-serif;
    font-size: 14px;
    line-height: 1.3;

    img {
      width: 20px;
      height: 20px;
      flex: 0 0 20px;
      object-fit: contain;
    }

    span {
      overflow-wrap: anywhere;
      white-space: pre-line;
    }
  }

  .hud-notification-enter-from,
  .hud-notification-leave-to {
    opacity: 0;
    transform: translateX(calc(100% + 24px));
  }

  .hud-notification-enter-active,
  .hud-notification-leave-active,
  .hud-notification-move {
    transition:
      transform 0.28s ease,
      opacity 0.28s ease;
  }

  @media (prefers-reduced-motion: reduce) {
    .hud-notification-enter-active,
    .hud-notification-leave-active,
    .hud-notification-move {
      transition-duration: 0.01ms;
    }
  }

  .jobs-toggle {
    position: fixed;
    right: 92px;
    bottom: 12px;
    z-index: 20;
  }

  .entities-toggle {
    position: fixed;
    right: 12px;
    bottom: 12px;
    z-index: 20;
  }

  .props-toggle {
    position: fixed;
    right: 172px;
    bottom: 12px;
    z-index: 20;
  }

  .job-picker {
    position: fixed;
    z-index: 22;
    top: 50%;
    left: 50%;
    display: flex;
    flex-direction: column;
    gap: 12px;
    width: min(900px, calc(100vw - 32px));
    max-height: min(80vh, 720px);
    padding: 18px;
    color: #fff;
    background: rgb(12 18 28 / 96%);
    border: 1px solid rgb(255 255 255 / 24%);
    border-radius: 8px;
    box-shadow: 0 16px 48px rgb(0 0 0 / 55%);
    transform: translate(-50%, -50%);
  }

  .job-picker-header {
    display: flex;
    align-items: center;
    justify-content: space-between;

    h2 {
      margin: 0;
    }
  }

  .job-search {
    box-sizing: border-box;
    width: 100%;
    padding: 8px;
  }

  .job-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
    gap: 10px;
    overflow-y: auto;
  }

  .job-card {
    display: flex;
    min-height: 64px;
    flex-direction: column;
    align-items: flex-start;
    justify-content: center;
    gap: 6px;
    padding: 10px;
    color: inherit;
    text-align: left;
    background: rgb(255 255 255 / 8%);
    border: 1px solid rgb(255 255 255 / 18%);
    border-radius: 5px;
    cursor: pointer;

    &:hover,
    &:focus-visible {
      background: rgb(72 126 197 / 45%);
      border-color: #93c5fd;
    }
  }

  .job-card span,
  .job-status {
    color: rgb(255 255 255 / 72%);
  }

  .job-error {
    color: #fca5a5;
  }

  .loading {
    position: absolute;
    height: 100%;
    width: 100%;
    background-repeat: no-repeat;
    background-position: center;
    background-image: url('../assets/hl-spin.svg');
    z-index: 9;
  }
</style>
