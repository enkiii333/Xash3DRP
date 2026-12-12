import { type Xash3D } from 'xash3d-fwgs';
import { type Xash3DWebRTC } from '/@/services/xash-webrtc.ts';
import { type Xash3DWebSocket } from '/@/services/xash-websocket.ts';
import type { FilesWithPath } from '/@/utils/directory-open.ts';
import type { ConsoleCallback, Enumify } from '/@/types.ts';
import { unzipSync } from 'fflate';
import { getZip } from '/@/utils/zip-helpers';
import SaveManager from '/@/services/save-manager.ts';
import { useXashStore } from '/@/stores/store.ts';
import { delay } from '/@/utils/helpers.ts';
import { DEFAULT_GAME_DIR } from '/@/services/save-manager.ts';

// reTS (Specialists) WASM libraries, built from /workspaces/Xash3DRP/reTS.
// Only used when the URL has ?tsserver=1 and/or ?tsclient=1.
// @ts-ignore -- vite url imports
import TSServerURL from '../../vendor/reTS/hl_emscripten_wasm32.wasm?url';
// @ts-ignore -- vite url imports
import TSClientURL from '../../vendor/reTS/client_emscripten_wasm32.wasm?url';

// Xash WASM Imports
// @ts-ignore -- vite url imports
import filesystemURL from 'xash3d-fwgs/filesystem_stdio.wasm?url';
// @ts-ignore -- vite url imports
import xashURL from 'xash3d-fwgs/xash.wasm?url';
// @ts-ignore -- vite url imports
import menuURL from 'xash3d-fwgs/libmenu.wasm?url';
// @ts-ignore -- vite url imports
import webgl2URL from 'xash3d-fwgs/libref_webgl2.wasm?url';
// @ts-ignore -- vite url imports
import extrasURL from 'xash3d-fwgs/extras.pk3?url';
// @ts-ignore -- vite url imports
import HLClientURL from 'hlsdk-portable/cl_dlls/client_emscripten_wasm32.wasm?url';
// @ts-ignore -- vite url imports
import HLServerURL from 'hlsdk-portable/dlls/hl_emscripten_wasm32.wasm?url';
// @ts-ignore -- vite url imports
import CSMenuURL from 'cs16-client/cl_dll/menu_emscripten_wasm32.wasm?url';
// @ts-ignore -- vite url imports
import CSClientURL from 'cs16-client/cl_dll/client_emscripten_wasm32.wasm?url';
// @ts-ignore -- vite url imports
import CSServerURL from 'cs16-client/dlls/cs_emscripten_wasm32.wasm?url';

const XASH_BASE_DIR = '/rodir/';

const DYNAMIC_LIBRARIES = [
  '/filesystem_stdio.wasm',
  'libref_webgl2.wasm',
  'cl_dlls/client_emscripten_wasm32.wasm',
  // hl
  'cl_dlls/menu_emscripten_wasm32.wasm',
  'dlls/hl_emscripten_wasm32.wasm',
  // bshift
  'dlls/bshift_emscripten_wasm32.wasm',
  // opfor
  'dlls/opfor_emscripten_wasm32.wasm',
  // cs
  'dlls/cs_emscripten_wasm32.wasm',
  'dlls/mp_emscripten_wasm32.wasm',
];

export interface GameLoaderOptions {
  canvas: HTMLCanvasElement;
  selectedGame: Enumify<typeof GAME_SETTINGS>;
  launchArgs: string[];
}

export interface LoadProgress {
  current: number;
  total: number;
}

export interface StartGameOptions extends GameLoaderOptions {
  onStartLoading?: () => void;
  onEndLoading?: () => void;
  onProgress?: (progress: LoadProgress) => void;
  setCanvasLoading?: () => void;
}

export interface GameArchive {
  gameDirectory: 'valve' | 'dmrp';
  url: string;
  liblist?: string;
  gameInfo?: string;
}

export interface PostLoadOptions {
  xash: Xash3D;
  selectedGame: Enumify<typeof GAME_SETTINGS>;
  customGameArg: string;
  enableCheats?: boolean;
}

export interface FullStartOptions {
  canvas: HTMLCanvasElement;
  selectedGame: Enumify<typeof GAME_SETTINGS>;
  selectedZip?: string;
  selectedLocalFolder?: string;
  launchOptions?: string;
  fullScreen?: boolean;
  enableConsole?: boolean;
  enableCheats?: boolean;
  onStartLoading?: () => void;
  onEndLoading?: () => void;
  onProgress?: (progress: LoadProgress) => void;
  setCanvasLoading?: () => void;
  setMaxLoadingAmount?: (amount: number) => void;
}

// Constants

const XASH_LIBS = {
  filesystem: filesystemURL,
  xash: xashURL,
  menu: menuURL,
};

// Perform these callbacks when the matching command is emitted from the xash console
export const BASE_GAME_SETTINGS = {
  consoleCallbacks: [
    {
      id: 'onExit',
      match: 'exit',
      callback: () => XashLoader.onExit(),
    },
    {
      id: 'onQuit',
      match: 'quit',
      callback: () => XashLoader.onExit(),
    },
    {
      id: 'onShutdown',
      match: 'CL_Shutdown()',
      callback: () => XashLoader.onExit(),
    },
    {
      id: 'onTest',
      match: 'test',
      callback: () => console.log('test'),
    },
    {
      id: 'onSave',
      match: 'save',
      callback: () => SaveManager.onSave(), // We set what this does after xash launches.
    },
  ] as ConsoleCallback[],
};

export const GAME_SETTINGS = {
  HL: {
    name: 'Half-Life',
    launchArgs: [],
    publicDir: 'hl/',
    libraries: {
      ...XASH_LIBS,
      client: HLClientURL,
      server: HLServerURL,
    },
    ...BASE_GAME_SETTINGS,
  },
  CS: {
    name: 'Counter-Strike',
    launchArgs: ['-game', 'cstrike', '+_vgui_menus', '0'],
    publicDir: 'cs/',
    libraries: {
      ...XASH_LIBS,
      menu: CSMenuURL,
      client: CSClientURL,
      server: CSServerURL,
    },
    ...BASE_GAME_SETTINGS,
  },
} as const;

export const DEFAULT_GAME = 'valve';
const DEFAULT_ARGS = ['+hud_scale', '2.5', '+volume', '0.05', '-ref', 'webgl2'];
const WINDOW_ARGS = ['-windowed', ...DEFAULT_ARGS];
const FULLSCREEN_ARGS = ['-fullscreen', ...DEFAULT_ARGS];
const CONSOLE_ARG = '-console';

const onBeforeUnload = (event: Event) => {
  event.preventDefault();
  event.returnValue = false;
};

class XashLoader {
  private consoleLineListeners = new Set<(line: string) => void>();

  // Subscribe to every line the game prints to its console. Returns a function
  // that removes the listener. Used by the Q menu to follow server messages.
  public onConsoleLine(listener: (line: string) => void): () => void {
    this.consoleLineListeners.add(listener);
    return () => this.consoleLineListeners.delete(listener);
  }

  private emitConsoleLine(text: string): void {
    if (this.consoleLineListeners.size === 0) return;
    for (const line of String(text).split('\n')) {
      for (const listener of this.consoleLineListeners) {
        try {
          listener(line);
        } catch (error) {
          console.error('Console line listener failed:', error);
        }
      }
    }
  }

  private async _getXashInstance(): Promise<
    typeof Xash3D | typeof Xash3DWebRTC | typeof Xash3DWebSocket
  > {
    const store = useXashStore();

    // ?bridge=wss://<codespace>-27017.app.github.dev/ws  -> talk to the dedicated
    // server through the WebSocket<->UDP bridge.
    if (new URLSearchParams(window.location.search).get('bridge')) {
      const { Xash3DWebSocket } = await import('../services/xash-websocket.ts');
      return Xash3DWebSocket;
    }

    if (store.multiplayerIP && /\d/.test(store.multiplayerIP)) {
      const { Xash3DWebRTC } = await import('../services/xash-webrtc.ts');
      return Xash3DWebRTC;
    } else {
      const { Xash3D } = await import('xash3d-fwgs');
      return Xash3D;
    }
  }

  public async initXash(options: GameLoaderOptions): Promise<Xash3D> {
    const Xash3D = await this._getXashInstance();

    if (!Xash3D) {
      throw new Error('No Xash found.');
    }

    const store = useXashStore();
    const params = new URLSearchParams(window.location.search);

    // Stock Half-Life libraries are the default. The reTS (Specialists) libraries
    // are opt-in: add ?tsserver=1 and/or ?tsclient=1 to the URL.
    const isTS = options.launchArgs.includes('dmrp');
    const useTSServer = isTS && params.get('tsserver') === '1';
    const useTSClient = isTS && params.get('tsclient') === '1';

    // Automatically connect browser clients to the ApolloRP server through
    // the WebSocket-to-UDP bridge.
    const engineArgs = [...options.launchArgs];
    if (params.has('bridge') && !engineArgs.includes('+connect')) {
      engineArgs.push('+connect', params.get('connect') || '127.0.0.1:27015');
    }

    console.log(
      'launchArgs',
      options.launchArgs,
      'isTS',
      isTS,
      'server',
      useTSServer,
      'client',
      useTSClient,
    );

    const xash = new Xash3D({
      // With ?bridge=... this is the bridge URL; otherwise the normal WebRTC address.
      multiplayerIP: params.get('bridge') ?? store.multiplayerIP,
      onError: XashLoader.removeReloadListener,
      module: {
        arguments: engineArgs,
        elementPointerLock: true,
        // Engine log in the browser console. If exit/quit/save console callbacks
        // stop working, remove these two lines.
        print: (t: string) => {
          console.log('[xash]', t);
          this.emitConsoleLine(t);
        },
        printErr: (t: string) => {
          console.warn('[xash]', t);
          this.emitConsoleLine(t);
        },
        locateFile: (path: string) => {
          console.log(path);
          switch (path) {
            case 'xash.wasm':
              return xashURL;
            case 'filesystem_stdio.wasm':
            case '/filesystem_stdio.wasm':
              return filesystemURL;
            case 'cl_dlls/menu_emscripten_wasm32.wasm':
              return menuURL;
            case 'dlls/hl_emscripten_wasm32.wasm':
              return useTSServer ? TSServerURL : HLServerURL;
            // bshift fix
            case 'dlls/bshift_emscripten_wasm32.wasm':
              return HLServerURL;
            //opfor fix
            case 'dlls/opfor_emscripten_wasm32.wasm':
              return HLServerURL;
            case 'cl_dlls/client_emscripten_wasm32.wasm':
              return useTSClient ? TSClientURL : HLClientURL;
            // cs
            case 'dlls/cs_emscripten_wasm32.wasm':
              return CSServerURL;
            case 'dlls/mp_emscripten_wasm32.wasm':
              return useTSServer ? TSServerURL : CSServerURL;
            case 'libref_webgl2.wasm':
              return webgl2URL;
          }
          return path;
        },
      },
      canvas: options.canvas,
      libraries: options.selectedGame.libraries,
      dynamicLibraries: DYNAMIC_LIBRARIES,
    });

    await xash.init();
    // Handy for typing commands in the DevTools console:
    //   xash.Cmd_ExecuteString('connect 127.0.0.1:27015')
    (window as any).xash = xash;
    return xash;
  }

  public async processFiles(
    filesArray: FilesWithPath[],
    xash: Xash3D,
    onProgress?: (progress: LoadProgress) => void,
  ): Promise<void> {
    if (!filesArray?.length) {
      console.warn('No files selected to start Xash.');
      return;
    }

    xash.em.FS.mkdirTree(XASH_BASE_DIR);

    // Determine the root directory from the selected files so we can strip it from all paths.
    // This ensures the contents of the selected folder are placed directly in XASH_BASE_DIR.
    // e.g., if a file path is "Half-Life/valve/config.cfg", we want to remove "Half-Life/".
    const firstPath = filesArray[0].path;
    const rootDirEndIndex = firstPath.indexOf('/');
    const pathPrefixToRemove =
      rootDirEndIndex !== -1 ? firstPath.substring(0, rootDirEndIndex + 1) : '';

    const allDirs = new Set<string>();

    // Collect directories first
    for (const entry of filesArray) {
      const relativePath = entry.path.substring(pathPrefixToRemove.length);
      if (!relativePath) continue;

      const path = XASH_BASE_DIR + relativePath;
      const dir = path.substring(0, path.lastIndexOf('/'));
      if (dir) {
        allDirs.add(dir);
      }
    }

    // Create directories
    for (const dir of allDirs) {
      xash.em.FS.mkdirTree(dir);
    }

    // Write files
    let current = 0;
    for (const entry of filesArray) {
      const relativePath = entry.path.substring(pathPrefixToRemove.length);
      if (!relativePath) {
        current++;
        onProgress?.({ current, total: filesArray.length });
        continue;
      }

      const path = XASH_BASE_DIR + relativePath;
      const data = await entry.file.arrayBuffer();
      xash.em.FS.writeFile(path, new Uint8Array(data));

      current++;
      onProgress?.({ current, total: filesArray.length });
    }

    xash.em.FS.chdir(XASH_BASE_DIR);
  }

  public async processZip(zipBuffer: ArrayBuffer, xash: Xash3D): Promise<void> {
    const zipData = new Uint8Array(zipBuffer);
    const files = unzipSync(zipData);

    xash.em.FS.mkdirTree(XASH_BASE_DIR);

    for (const [filename, content] of Object.entries(files)) {
      const path = XASH_BASE_DIR + filename;
      if (filename.endsWith('/')) {
        xash.em.FS.mkdirTree(path);
      } else {
        const dir = path.substring(0, path.lastIndexOf('/'));
        if (dir) {
          xash.em.FS.mkdirTree(dir);
        }
        xash.em.FS.writeFile(path, content);
      }
    }

    xash.em.FS.chdir(XASH_BASE_DIR);
  }

  public async startWithFiles(
    options: GameLoaderOptions,
    filesArray: FilesWithPath[],
    onProgress?: (progress: LoadProgress) => void,
  ): Promise<Xash3D> {
    const xash = await this.initXash(options);

    // Load files and extras in parallel
    const [, extrasBuffer] = await Promise.all([
      this.processFiles(filesArray, xash, onProgress),
      this.fetchExtras(),
    ]);

    await this.writeExtras(xash, extrasBuffer);
    xash.main();
    return xash;
  }

  public async startWithZip(
    options: GameLoaderOptions,
    zipBuffer: ArrayBuffer,
  ): Promise<Xash3D> {
    const xash = await this.initXash(options);

    // Load zip and extras in parallel
    const [, extrasBuffer] = await Promise.all([
      this.processZip(zipBuffer, xash),
      this.fetchExtras(),
    ]);

    await this.writeExtras(xash, extrasBuffer);
    xash.main();
    return xash;
  }

  public async downloadZip(
    selectedZip: string,
    publicDir: string,
    onProgress?: (progress: number) => void,
  ): Promise<ArrayBuffer | undefined> {
    if (!selectedZip) return;
    return await getZip(selectedZip, publicDir, onProgress!);
  }

  public async fetchExtras(): Promise<ArrayBuffer> {
    const response = await fetch(extrasURL);
    if (!response.ok) {
      throw new Error(`Failed to fetch extras.pk3: ${response.statusText}`);
    }
    return await response.arrayBuffer();
  }

  public async writeExtras(
    xash: Xash3D,
    extrasBuffer: ArrayBuffer,
  ): Promise<void> {
    const extrasPath = XASH_BASE_DIR + 'extras.pk3';
    xash.em.FS.writeFile(extrasPath, new Uint8Array(extrasBuffer));
  }

  public async startGameWithFiles(
    options: StartGameOptions,
    filesArray: FilesWithPath[],
  ): Promise<Xash3D> {
    if (!options.canvas) {
      throw new Error('Canvas is not available');
    }

    options.setCanvasLoading?.();
    options.onStartLoading?.();

    const xash = await this.startWithFiles(
      {
        canvas: options.canvas,
        selectedGame: options.selectedGame,
        launchArgs: options.launchArgs,
      },
      filesArray,
      options.onProgress,
    );

    options.onEndLoading?.();
    return xash;
  }

  public async startGameWithZip(
    options: StartGameOptions,
    zip?: ArrayBuffer,
    selectedZip?: string,
    publicDir?: string,
    onDownloadProgress?: (progress: number) => void,
  ): Promise<Xash3D> {
    if (!options.canvas) {
      throw new Error('Canvas is not available');
    }

    options.onStartLoading?.();

    let zipBuffer = zip;

    // Download zip and fetch extras in parallel if needed
    if (!zipBuffer && selectedZip && publicDir) {
      const [downloadedZip, extrasBuffer] = await Promise.all([
        this.downloadZip(selectedZip, publicDir, onDownloadProgress),
        this.fetchExtras(),
      ]);
      zipBuffer = downloadedZip;

      if (!zipBuffer) {
        throw new Error('Failed to download or provide zip file');
      }

      // Init xash and process zip, then write extras
      const xash = await this.initXash({
        canvas: options.canvas,
        selectedGame: options.selectedGame,
        launchArgs: options.launchArgs,
      });

      await this.processZip(zipBuffer, xash);
      await this.writeExtras(xash, extrasBuffer);
      xash.main();

      options.onEndLoading?.();
      return xash;
    }

    if (!zipBuffer) {
      throw new Error('Failed to download or provide zip file');
    }

    const xash = await this.startWithZip(
      {
        canvas: options.canvas,
        selectedGame: options.selectedGame,
        launchArgs: options.launchArgs,
      },
      zipBuffer,
    );

    options.onEndLoading?.();
    return xash;
  }

  public async initConsoleCallbacks(
    xash: Xash3D,
    callbacks: Array<{ match: string; callback: () => void }>,
  ): Promise<void> {
    await Promise.all(
      callbacks.map(async (callback) => {
        const run = true;
        while (run) {
          try {
            await xash.waitLog(callback.match, undefined, 1000);
            callback.callback();
          } catch (_error) {
            // noop
          }
          await new Promise((resolve) => setTimeout(resolve, 500));
        }
      }),
    );
  }

  private _buildLaunchArgs(options: FullStartOptions): string[] {
    const baseArgs = options.fullScreen ? FULLSCREEN_ARGS : WINDOW_ARGS;
    const args = [
      ...options.selectedGame.launchArgs,
      ...baseArgs,
      ...(options.launchOptions?.split(' ').filter(Boolean) || []),
    ];

    if (options.enableConsole) {
      args.push(CONSOLE_ARG);
    }

    if (options.selectedLocalFolder) {
      args.push('-game');
      args.push(options.selectedLocalFolder);
    }

    return args;
  }

  public async startGameFiles(
    filesArray: FilesWithPath[],
    options: FullStartOptions,
  ): Promise<Xash3D> {
    if (!options.canvas) {
      throw new Error('Canvas is not available');
    }

    try {
      const launchArgs = this._buildLaunchArgs(options);

      const xash = await this.startGameWithFiles(
        {
          canvas: options.canvas,
          selectedGame: options.selectedGame,
          launchArgs,
          setCanvasLoading: options.setCanvasLoading,
          onStartLoading: () => {
            options.onStartLoading?.();
            options.setMaxLoadingAmount?.(filesArray.length);
          },
          onEndLoading: options.onEndLoading,
          onProgress: options.onProgress,
        },
        filesArray,
      );

      return xash;
    } catch (error) {
      console.error('Failed to start Xash with files:', error);
      options.onEndLoading?.();
      throw error;
    }
  }

  public async startGameZip(
    zip: ArrayBuffer | undefined,
    options: FullStartOptions,
  ): Promise<Xash3D> {
    if (!options.canvas) {
      throw new Error('Canvas is not available');
    }

    try {
      const launchArgs = this._buildLaunchArgs(options);

      const xash = await this.startGameWithZip(
        {
          canvas: options.canvas,
          selectedGame: options.selectedGame,
          launchArgs,
          onStartLoading: options.onStartLoading,
          onEndLoading: options.onEndLoading,
        },
        zip,
        options.selectedZip,
        options.selectedGame.publicDir,
        // @ts-ignore -- ignore type in this case.
        options.onProgress!,
      );

      return xash;
    } catch (error) {
      console.error('Failed to start Xash with zip:', error);
      options.onEndLoading?.();
      throw error;
    }
  }

  public async startGameWithArchives(
    archives: GameArchive[],
    options: FullStartOptions,
  ): Promise<Xash3D> {
    if (!options.canvas) {
      throw new Error('Canvas is not available');
    }

    options.setCanvasLoading?.();
    options.onStartLoading?.();

    try {
      const archiveData: Array<
        Pick<GameArchive, 'gameDirectory' | 'liblist' | 'gameInfo'> & {
          data: Uint8Array;
        }
      > = [];
      for (const archive of archives) {
        const response = await fetch(archive.url);
        if (!response.ok) {
          throw new Error(
            `Failed to fetch ${archive.gameDirectory} game archive (HTTP ${response.status} ${response.statusText})`,
          );
        }

        archiveData.push({
          gameDirectory: archive.gameDirectory,
          liblist: archive.liblist,
          gameInfo: archive.gameInfo,
          data: new Uint8Array(await response.arrayBuffer()),
        });
      }

      const extrasBuffer = await this.fetchExtras();
      const xash = await this.initXash({
        canvas: options.canvas,
        selectedGame: options.selectedGame,
        launchArgs: this._buildLaunchArgs(options),
      });

      for (const archive of archiveData) {
        const gamePath = `${XASH_BASE_DIR}${archive.gameDirectory}`;
        xash.em.FS.mkdirTree(gamePath);
        xash.em.FS.writeFile(`${gamePath}/pak0.pk3`, archive.data);
        if (archive.liblist) {
          xash.em.FS.writeFile(
            `${gamePath}/liblist.gam`,
            new TextEncoder().encode(archive.liblist),
          );
        }
        if (archive.gameInfo) {
          xash.em.FS.writeFile(
            `${gamePath}/gameinfo.txt`,
            new TextEncoder().encode(archive.gameInfo),
          );
        }
      }

      await this.writeExtras(xash, extrasBuffer);
      xash.em.FS.chdir(XASH_BASE_DIR);
      xash.main();

      options.onEndLoading?.();
      return xash;
    } catch (error) {
      console.error('Failed to start Xash with game archives:', error);
      options.onEndLoading?.();
      throw error;
    }
  }

  public async onAfterLoad(options: PostLoadOptions): Promise<void> {
    window.addEventListener('beforeunload', onBeforeUnload);

    await delay(500); // Wait for xash to fully load first

    SaveManager.init(options.xash);

    // Determine the game ID for save transfer
    const gameId =
      options.customGameArg === DEFAULT_GAME_DIR
        ? options.selectedGame.name
        : options.customGameArg;

    await SaveManager.transferSavesToGame(gameId);

    if (options.enableCheats) {
      options.xash.Cmd_ExecuteString('sv_cheats 1');
    }
  }

  public static removeReloadListener() {
    window.removeEventListener('beforeunload', onBeforeUnload);
  }

  public static onExit() {
    this.removeReloadListener();
    window.location.reload();
  }
}

export default new XashLoader();