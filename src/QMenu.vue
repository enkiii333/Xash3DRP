<template>
  <section class="qmenu" role="dialog" aria-modal="true" aria-label="Drawing menu">
    <img
      v-for="(layer, index) in templateLayers"
      :key="index"
      class="qmenu-template"
      :src="layer"
      alt=""
    />

    <div class="top-labels">
      <span>Drawing</span>
      <span>NPCs</span>
    </div>
    <button class="close-button" type="button" aria-label="Close menu" @click="emit('close')">
      ›
    </button>

    <nav class="spawn-tabs" aria-label="Menu sections">
      <button
        v-for="tab in tabs"
        :key="tab"
        type="button"
        :class="{ active: selectedTab === tab }"
        @click="selectTab(tab)"
      >
        {{ tab }}
      </button>
    </nav>

    <label class="search-box">
      <span class="sr-only">Search menu</span>
      <input v-model="searchTerm" type="search" placeholder="Search..." />
    </label>

    <aside class="category-list" aria-label="Categories">
      <section v-for="group in visibleGroups" :key="group.name" class="category-group">
        <h3>{{ group.name }}</h3>
        <button
          v-for="category in group.categories"
          :key="category"
          type="button"
          :class="{ active: selectedCategory === category }"
          @click="selectedCategory = category"
        >
          {{ category }}
        </button>
      </section>
    </aside>

    <main class="item-panel">
      <header class="panel-heading">
        <strong>{{ selectedTab }}</strong>
        <span>{{ selectedCategory }}</span>
      </header>
      <div v-if="visibleItems.length" class="item-grid">
        <button
          v-for="item in visibleItems"
          :key="item.modelPath"
          class="item-card"
          type="button"
          :title="modelFileName(item.modelPath)"
          :aria-label="modelFileName(item.modelPath)"
          @click="selectItem(item)"
        >
          <span
            v-if="item.thumbnail"
            class="item-thumbnail-wrap"
            aria-hidden="true"
          >
            <img class="item-thumbnail" :src="item.thumbnail" alt="" />
            <span class="item-thumbnail-name">{{ modelFileName(item.modelPath) }}</span>
          </span>
          <template v-else>
            <span class="item-icon" aria-hidden="true">{{ item.icon }}</span>
            <span>{{ modelFileName(item.modelPath) }}</span>
          </template>
        </button>
      </div>
      <p v-else class="empty-state">
        {{ emptyMessage }}
      </p>
    </main>

    <nav class="tool-tabs" aria-label="Tool panels">
      <button
        v-for="panel in toolPanels"
        :key="panel"
        type="button"
        :class="{ active: selectedToolPanel === panel }"
        @click="selectedToolPanel = panel"
      >
        {{ panel }}
      </button>
    </nav>

    <aside ref="toolListEl" class="tool-list" aria-label="Tools">
      <button
        v-for="tool in visibleTools"
        :key="tool.name"
        type="button"
        :class="{ active: selectedTool === tool.name }"
        @click="selectTool(tool)"
      >
        {{ tool.name }}
      </button>
    </aside>
    <section class="tool-details" aria-live="polite">
      <strong>{{ selectedTool }}</strong>
      <p>{{ selectedToolDescription }}</p>
      <label v-if="selectedTool === 'Stacker'" class="tool-setting">
        <span>Stack Direction</span>
        <select :value="props.stackerDirection" @change="changeStackerDirection">
          <option value="front">Front</option>
          <option value="back">Back</option>
          <option value="left">Left</option>
          <option value="right">Right</option>
          <option value="up">Up</option>
          <option value="down">Down</option>
        </select>
      </label>
      <div
        v-if="selectedTool === 'Button' || selectedTool === 'Fading Door'"
        class="tool-setting"
      >
        <span>Numpad Key</span>
        <div class="numpad-grid" role="radiogroup" aria-label="Numpad key">
          <button
            v-for="key in numpadKeys"
            :key="key"
            type="button"
            role="radio"
            class="numpad-key"
            :class="{ active: selectedNumpadKey === key, wide: key === '0' }"
            :aria-checked="selectedNumpadKey === key"
            @click="selectNumpadKey(key)"
          >
            {{ key }}
          </button>
        </div>
        <template v-if="selectedTool === 'Button'">
          <span>Button Mode</span>
          <select :value="selectedNumpadMode" @change="changeNumpadMode">
            <option value="hold">Hold</option>
            <option value="toggle">Toggle</option>
          </select>
        </template>
      </div>
      <div
        v-if="selectedTool === 'Material'"
        class="material-picker"
        role="listbox"
        aria-label="Materials"
      >
        <button
          v-for="material in materials"
          :key="material.key"
          type="button"
          role="option"
          class="material-card"
          :class="{ active: selectedMaterial === material.key }"
          :aria-selected="selectedMaterial === material.key"
          :title="material.name"
          @click="selectMaterial(material)"
        >
          <span class="material-preview" aria-hidden="true">
            <span class="material-swatch" :class="`swatch-${material.key}`"></span>
          </span>
          <span class="material-name">{{ material.name }}</span>
        </button>
      </div>
    </section>
  </section>
</template>

<script setup lang="ts">
  import { computed, nextTick, onMounted, ref, watch } from 'vue';
  import layer1 from '../../../server/hlds/ts/layer 1.png';
  import layer2 from '../../../server/hlds/ts/layer 2.png';
  import layer4 from '../../../server/hlds/ts/layer 4.png';
  import layer5 from '../../../server/hlds/ts/layer 5.png';
  import layer7 from '../../../server/hlds/ts/layer 7.png';
  import buttonThumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/button.png';
  import gateThumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/dnc_gate1.png';
  import doorThumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/door2d.png';
  import doorFrameThumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/doornormal2-2d.png';
  import fenceThumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/fence.png';
  import wall1x1Thumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/wall1x1.png';
  import wall2x2Thumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/wall2x2.png';
  import wall4x4Thumbnail from '../../../server/hlds/ts/models/player/DarkRP Props/wall4x4.png';

  const templateLayers = [layer1, layer2, layer4, layer5, layer7];

  type MenuTab =
    | 'Spawnlists'
    | 'Weapons'
    | 'Entities'
    | 'NPCs'
    | 'Vehicles'
    | 'Post Process'
    | 'Constraints';

  type ToolPanel = 'Tools' | 'Utilities' | 'Options';

  interface CategoryGroup {
    name: string;
    categories: string[];
  }

  interface MenuItem {
    modelPath: string;
    category: string;
    icon: string;
    description: string;
    command?: string;
    thumbnail?: string;
    mafiaOnly?: boolean;
  }

  interface ToolItem {
    name: string;
    description: string;
    command?: string;
  }

  type StackerDirection = 'front' | 'back' | 'left' | 'right' | 'up' | 'down';

  const props = defineProps<{
    stackerDirection: StackerDirection;
    activeToolMode?: string;
    isMafia?: boolean;
    activeMaterial?: string;
    activeNumpadKey?: string;
    activeNumpadMode?: string;
  }>();

  const emit = defineEmits<{
    close: [];
    command: [command: string];
    toolCommand: [command: string];
    stackerDirectionChange: [direction: StackerDirection];
  }>();

  const tabs: MenuTab[] = [
    'Spawnlists',
    'Weapons',
    'Entities',
    'NPCs',
    'Vehicles',
    'Post Process',
    'Constraints',
  ];
  const toolPanels: ToolPanel[] = ['Tools', 'Utilities', 'Options'];

  const categoriesByTab: Record<MenuTab, CategoryGroup[]> = {
    Spawnlists: [
      { name: 'Your Spawnlists', categories: ['Construction Props', 'Mini Props'] },
      {
        name: 'Half-Life 2',
        categories: ['Characters', 'Vehicles', 'Items', 'Props'],
      },
      { name: 'Team Fortress 2', categories: ['Characters', 'Vehicles'] },
      { name: 'Counter-Strike', categories: ['Characters', 'Weapons', 'Maps'] },
      {
        name: 'Builder',
        categories: [
          'General',
          'Seats',
          'Doors',
          'Ragdolls',
          'Robotics',
          'Rails',
          'Wheels',
          'Specialized',
        ],
      },
      { name: 'Browse', categories: ['Addons', 'Games'] },
    ],
    Weapons: [
      { name: 'Weapons', categories: ['Pistols', 'Shotguns', 'Rifles', 'Melee'] },
      { name: 'Browse', categories: ['Addons', 'Games'] },
    ],
    Entities: [
      { name: 'Entities', categories: ['DarkRP', 'Construction Props'] },
      { name: 'Browse', categories: ['Addons', 'Games'] },
    ],
    NPCs: [
      { name: 'NPCs', categories: ['Characters', 'Allies', 'Enemies'] },
      { name: 'Browse', categories: ['Addons', 'Games'] },
    ],
    Vehicles: [
      { name: 'Vehicles', categories: ['Cars', 'Air', 'Other'] },
      { name: 'Browse', categories: ['Addons', 'Games'] },
    ],
    'Post Process': [
      { name: 'Effects', categories: ['Color', 'Lighting', 'Motion'] },
      { name: 'Browse', categories: ['Addons', 'Games'] },
    ],
    Constraints: [
      { name: 'Constraints', categories: ['Construction', 'Ropes', 'Mechanical'] },
      { name: 'Browse', categories: ['Addons', 'Games'] },
    ],
  };

  const items: MenuItem[] = [
    {
      modelPath: 'models/darkrp_props/button.mdl',
      category: 'Construction Props',
      icon: 'B',
      description: 'Spawn a functional Button set to owner Numpad 5 in Hold mode.',
      command: 'arp_spawnprop button',
      thumbnail: buttonThumbnail,
    },
    {
      modelPath: 'models/darkrp_props/dnc_gate1.mdl',
      category: 'Construction Props',
      icon: 'G',
      description: 'Spawn a construction gate.',
      command: 'arp_spawnprop gate',
      thumbnail: gateThumbnail,
    },
    {
      modelPath: 'models/darkrp_props/door2d.mdl',
      category: 'Construction Props',
      icon: 'D',
      description: 'Spawn a construction door.',
      command: 'arp_spawnprop door',
      thumbnail: doorThumbnail,
    },
    {
      modelPath: 'models/darkrp_props/doornormal2-2d.mdl',
      category: 'Construction Props',
      icon: 'F',
      description: 'Spawn a construction door frame.',
      command: 'arp_spawnprop doorframe',
      thumbnail: doorFrameThumbnail,
    },
    {
      modelPath: 'models/darkrp_props/fence.mdl',
      category: 'Construction Props',
      icon: 'W',
      description: 'Spawn a construction fence.',
      command: 'arp_spawnprop fence',
      thumbnail: fenceThumbnail,
    },
    {
      modelPath: 'models/darkrp_props/wall1x1.mdl',
      category: 'Construction Props',
      icon: 'W',
      description: 'Spawn a 1x1 construction wall.',
      command: 'arp_spawnprop wall1x1',
      thumbnail: wall1x1Thumbnail,
    },
    {
      modelPath: 'models/darkrp_props/wall2x2.mdl',
      category: 'Construction Props',
      icon: 'W',
      description: 'Spawn a 2x2 construction wall.',
      command: 'arp_spawnprop wall2x2',
      thumbnail: wall2x2Thumbnail,
    },
    {
      modelPath: 'models/darkrp_props/wall4x4.mdl',
      category: 'Construction Props',
      icon: 'W',
      description: 'Spawn a 4x4 construction wall.',
      command: 'arp_spawnprop wall4x4',
      thumbnail: wall4x4Thumbnail,
    },
    {
      modelPath: 'models/darkrp/money_printer.mdl',
      category: 'DarkRP',
      icon: '$',
      description: 'Spawn a money printer.',
      command: 'arp_spawnprinter',
    },
    {
      modelPath: 'models/darkrp_props/plant_pot.mdl',
      category: 'DarkRP',
      icon: 'P',
      description: 'Cocaine Plant ($1000). Mafia only.',
      command: 'arp_spawncoke plantpot',
      mafiaOnly: true,
    },
    {
      modelPath: 'models/darkrp_props/stove_1.mdl',
      category: 'DarkRP',
      icon: 'S',
      description: 'Stove ($1000). Mafia only.',
      command: 'arp_spawncoke stove',
      mafiaOnly: true,
    },
    {
      modelPath: 'models/darkrp_props/mex_pan.mdl',
      category: 'DarkRP',
      icon: 'P',
      description: 'Stove Pot ($1000). Mafia only.',
      command: 'arp_spawncoke pan',
      mafiaOnly: true,
    },
    {
      modelPath: 'models/darkrp_props/w_gascan.mdl',
      category: 'DarkRP',
      icon: 'G',
      description: 'Gasoline ($1000). Mafia only.',
      command: 'arp_spawncoke gasoline',
      mafiaOnly: true,
    },
    {
      modelPath: 'models/darkrp_props/door2.mdl',
      category: 'Construction Props',
      icon: 'C',
      description: 'Spawn a door.',
      command: 'arp_spawnprop door2',
    },
    {
      modelPath: 'models/darkrp_props/keypad2.mdl',
      category: 'Construction Props',
      icon: 'C',
      description: 'Spawn a keypad.',
      command: 'arp_spawnprop keypad2',
    },
    {
      modelPath: 'models/darkrp_props/zp_fence02.mdl',
      category: 'Construction Props',
      icon: 'C',
      description: 'Spawn a fence.',
      command: 'arp_spawnprop zp_fence02',
    },
  ];

  const modelFileName = (modelPath: string) => {
    const fileName = modelPath.slice(modelPath.lastIndexOf('/') + 1);
    const extensionIndex = fileName.lastIndexOf('.');
    return extensionIndex < 0 ? fileName : fileName.slice(0, extensionIndex);
  };

  const toolItems: Record<ToolPanel, ToolItem[]> = {
    Tools: [
      { name: 'Constraints', description: 'Choose a constraint tool.' },
      { name: 'Axis', description: 'Join objects with an axis constraint.' },
      { name: 'Ball Socket', description: 'Join objects with a ball socket.' },
      { name: 'Elastic', description: 'Connect objects with an elastic rope.' },
      { name: 'Hydraulic', description: 'Connect objects with a hydraulic constraint.' },
      { name: 'Motor', description: 'Add a powered rotating constraint.' },
      { name: 'Muscle', description: 'Add a powered muscle constraint.' },
      { name: 'Pulley', description: 'Connect objects with a pulley.' },
      { name: 'Rope', description: 'Connect objects with a rope.' },
      { name: 'Slider', description: 'Join objects with a sliding constraint.' },
      { name: 'Weld', description: 'Weld objects together.' },
      { name: 'Winch', description: 'Connect objects with a winch.' },
      { name: 'Construction', description: 'Choose a construction tool.' },
      {
        name: 'Stacker',
        description: 'Duplicate your prop edge-to-edge in the selected direction.',
        command: 'arp_toolmode stacker',
      },
      { name: 'Precision', description: 'Adjust placement precisely.' },
      { name: 'Particle Maker', description: 'Choose a particle maker tool.' },
      { name: 'Balloons', description: 'Choose a balloon tool.' },
      {
        name: 'Button',
        description: 'Left-click a spawned Button to assign the selected numpad key and Hold/Toggle mode; press Reload to switch modes.',
        command: 'arp_toolmode button',
      },
      {
        name: 'Fading Door',
        description: 'Click your prop to link or unlink it to the selected owner numpad key.',
        command: 'arp_toolmode fadingdoor',
      },
      { name: 'Duplicator', description: 'Choose a duplicator tool.' },
      { name: 'Dynamite', description: 'Choose a dynamite tool.' },
      { name: 'Emitter', description: 'Choose an emitter tool.' },
      { name: 'Hoverball', description: 'Choose a hoverball tool.' },
      { name: 'Lamps', description: 'Choose a lamp tool.' },
      { name: 'Light', description: 'Choose a light tool.' },
      {
        name: 'No Collide',
        description: 'Click a spawned prop to toggle its collision.',
        command: 'arp_toolmode nocollide',
      },
      { name: 'Physical Properties', description: 'Adjust physical properties.' },
      {
        name: 'Freeze',
        description: 'Click a prop to freeze or unfreeze it.',
        command: 'arp_toolmode freeze',
      },
      {
        name: 'Mass',
        description: 'Click a prop to toggle it between normal and heavy weight.',
        command: 'arp_toolmode mass',
      },
      {
        name: 'Remover',
        description: 'Click a spawned prop or entity to remove it.',
        command: 'arp_toolmode remover',
      },
      {
        name: 'Thruster',
        description: 'Click an unfrozen prop to push it in the direction you are aiming.',
        command: 'arp_toolmode thruster',
      },
      { name: 'Wheel', description: 'Choose a wheel tool.' },
      { name: 'Camera', description: 'Choose a camera tool.' },
      {
        name: 'Colour',
        description: 'Click a prop to change its colour.',
        command: 'arp_toolmode color',
      },
      {
        name: 'Material',
        description: 'Pick a material below, then click one of your spawned props. Press Reload to cycle materials. Textscreens cycle Normal/Translucent/Additive.',
        command: 'arp_toolmode material',
      },
      { name: 'Posing', description: 'Choose a posing tool.' },
      { name: 'Eye Poser', description: 'Choose an eye posing tool.' },
      { name: 'Face Poser', description: 'Choose a face posing tool.' },
      { name: 'Finger Poser', description: 'Choose a finger posing tool.' },
      { name: 'Inflator', description: 'Choose an inflator tool.' },
      { name: 'Render', description: 'Choose a render tool.' },
      {
        name: '3D2D Textscreens',
        description: 'Place a 3D2D textscreen where you aim. Type /text in chat to set its text.',
        command: 'arp_toolmode textscreens',
      },
    ],
    Utilities: [
      { name: 'Cleanup', description: 'Cleanup options are not available in this menu.' },
      { name: 'Properties', description: 'View object properties.' },
      { name: 'Settings', description: 'Utility settings.' },
    ],
    Options: [
      { name: 'General', description: 'General menu options.' },
      { name: 'Display', description: 'Display options.' },
      { name: 'Controls', description: 'Press Q to open or close this menu.' },
    ],
  };

  const selectedTab = ref<MenuTab>('Spawnlists');
  const selectedCategory = ref('Construction Props');
  const selectedToolPanel = ref<ToolPanel>('Tools');
  const selectedTool = ref('Constraints');
  const toolListEl = ref<HTMLElement>();
  const searchTerm = ref('');

  interface MaterialItem {
    key: string;
    name: string;
  }

  // Keys match the plugin's arp_material command.
  const materials: MaterialItem[] = [
    { key: 'normal', name: 'Normal' },
    { key: 'glass', name: 'Glass' },
    { key: 'ghost', name: 'Ghost' },
    { key: 'neon', name: 'Neon' },
    { key: 'chrome', name: 'Chrome' },
    { key: 'warp', name: 'Warp Sheet' },
    { key: 'stasis', name: 'Stasis Shield' },
    { key: 'static', name: 'TV Static' },
  ];
  const selectedMaterial = ref(props.activeMaterial || 'glass');

  // Numpad channel used by the Button and Fading Door tools (matches the plugin's
  // arp_numpad command). A Button sends its channel when pressed; every Fading Door
  // linked to the same channel fades, so different keys give independent doors.
  const numpadKeys = ['7', '8', '9', '4', '5', '6', '1', '2', '3', '0'];
  const selectedNumpadKey = ref(
    numpadKeys.includes(props.activeNumpadKey ?? '') ? props.activeNumpadKey! : '5',
  );
  const selectedNumpadMode = ref(props.activeNumpadMode === 'toggle' ? 'toggle' : 'hold');

  const sendNumpad = () => {
    // The mode is only sent for the Button tool; Fading Doors ignore it.
    const mode = selectedTool.value === 'Button' ? ` ${selectedNumpadMode.value}` : '';
    emit('toolCommand', `arp_numpad ${selectedNumpadKey.value}${mode}`);
  };

  const selectNumpadKey = (key: string) => {
    selectedNumpadKey.value = key;
    sendNumpad();
  };

  const changeNumpadMode = (event: Event) => {
    const target = event.target;
    if (!(target instanceof HTMLSelectElement)) return;
    if (target.value !== 'hold' && target.value !== 'toggle') return;
    selectedNumpadMode.value = target.value;
    sendNumpad();
  };

  // Follow the server ([NUMPAD] console line, Reload switching hold/toggle).
  watch(
    () => props.activeNumpadKey,
    (key) => {
      if (key && numpadKeys.includes(key)) selectedNumpadKey.value = key;
    },
  );
  watch(
    () => props.activeNumpadMode,
    (mode) => {
      if (mode === 'hold' || mode === 'toggle') selectedNumpadMode.value = mode;
    },
  );

  const selectMaterial = (material: MaterialItem) => {
    selectedMaterial.value = material.key;
    // Selecting a material also switches the toolgun to Material mode.
    emit('toolCommand', `arp_material ${material.key}`);
  };

  // Follow the material the server reports ([MATERIAL] console line, Reload cycling).
  watch(
    () => props.activeMaterial,
    (key) => {
      if (key && materials.some((material) => material.key === key)) {
        selectedMaterial.value = key;
      }
    },
  );

  // Ask the server whether we are on a Mafia job each time the menu opens.
  onMounted(() => emit('toolCommand', 'arp_mafiacheck'));

  const visibleGroups = computed(() => {
    const search = searchTerm.value.trim().toLocaleLowerCase();
    const groups = categoriesByTab[selectedTab.value];
    if (!search) return groups;

    return groups
      .map((group) => ({
        ...group,
        categories: group.categories.filter((category) =>
          category.toLocaleLowerCase().includes(search),
        ),
      }))
      .filter(
        (group) =>
          group.name.toLocaleLowerCase().includes(search) ||
          group.categories.length > 0,
      );
  });

  const visibleItems = computed(() => {
    const search = searchTerm.value.trim().toLocaleLowerCase();
    return items.filter(
      (item) =>
        item.category === selectedCategory.value &&
        (item.category === 'DarkRP'
          ? selectedTab.value === 'Entities'
          : selectedTab.value === 'Spawnlists') &&
        (!search ||
          modelFileName(item.modelPath).toLocaleLowerCase().includes(search) ||
          item.category.toLocaleLowerCase().includes(search)),
    );
  });

  const visibleTools = computed(() => {
    const search = searchTerm.value.trim().toLocaleLowerCase();
    return toolItems[selectedToolPanel.value].filter(
      (tool) =>
        !search ||
        tool.name.toLocaleLowerCase().includes(search) ||
        tool.description.toLocaleLowerCase().includes(search),
    );
  });

  const emptyMessage = computed(() => {
    if (searchTerm.value.trim()) return 'No matching items.';
    if (selectedTab.value === 'Spawnlists' || selectedTab.value === 'Entities') {
      return 'No items in this category.';
    }
    return `${selectedTab.value} are not available in this game mode.`;
  });

  const selectedToolDescription = computed(
    () =>
      toolItems[selectedToolPanel.value].find(
        (tool) => tool.name === selectedTool.value,
      )?.description ?? 'Select an item to see its details.',
  );

  const selectTab = (tab: MenuTab) => {
    selectedTab.value = tab;
    selectedCategory.value = categoriesByTab[tab][0]?.categories[0] ?? '';
  };

  const selectItem = (item: MenuItem) => {
    if (item.command) emit('command', item.command);
  };

  const selectTool = (tool: ToolItem) => {
    selectedTool.value = tool.name;
    if (tool.command) emit('toolCommand', tool.command);
  };

  // Follow the mode the server reports (right-click cycling, Q menu, joining).
  // An entry is linked to a mode when its command is 'arp_toolmode <mode>'.
  watch(
    () => props.activeToolMode,
    (mode) => {
      if (!mode) return;
      const tool = toolItems.Tools.find(
        (item) => item.command === `arp_toolmode ${mode}`,
      );
      if (!tool) return;
      selectedToolPanel.value = 'Tools';
      selectedTool.value = tool.name;
      nextTick(() =>
        toolListEl.value
          ?.querySelector<HTMLElement>('button.active')
          ?.scrollIntoView?.({ block: 'nearest' }),
      );
    },
    { immediate: true },
  );

  const changeStackerDirection = (event: Event) => {
    const target = event.target;
    if (!(target instanceof HTMLSelectElement)) return;
    const direction = target.value;
    if (
      direction === 'front' ||
      direction === 'back' ||
      direction === 'left' ||
      direction === 'right' ||
      direction === 'up' ||
      direction === 'down'
    ) {
      emit('stackerDirectionChange', direction);
    }
  };
</script>

<style scoped lang="scss">
  .qmenu {
    position: fixed;
    z-index: 40;
    inset: 0;
    overflow: hidden;
    color: #25292c;
    font-family: Arial, Helvetica, sans-serif;
    font-size: clamp(3px, 0.68vw, 14px);
    line-height: 1.25;
  }

  .qmenu-template {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    pointer-events: none;
  }

  .top-labels {
    position: absolute;
    top: 0.25%;
    left: 0.45%;
    display: flex;
    gap: 1.2em;
    color: #1c2226;
  }

  button,
  input {
    font: inherit;
  }

  button {
    color: inherit;
    cursor: pointer;
  }

  .close-button {
    position: absolute;
    top: 0.15%;
    right: 0.25%;
    padding: 0 0.35em;
    border: 0;
    background: transparent;
    font-size: 1.3em;
    line-height: 1;
  }

  :global(.qmenu *) {
    scrollbar-width: none !important;
    -ms-overflow-style: none;
  }

  :global(.qmenu *::-webkit-scrollbar) {
    display: none !important;
    width: 0 !important;
    height: 0 !important;
  }

  .spawn-tabs {
    position: absolute;
    top: 4%;
    left: 4.85%;
    display: flex;
    width: 29.6%;
    height: 1.7%;
    gap: 2px;
    overflow-x: hidden;

    button {
      flex: 0 0 auto;
      padding: 0.15em 0.35em 0.15em 1.55em;
      border: 0;
      background: transparent;
      font-size: 0.92em;
      white-space: nowrap;
    }

    button.active {
      font-weight: 700;
    }
  }

  .search-box {
    position: absolute;
    top: 6.15%;
    left: 5.05%;
    width: 15.15%;
    height: 1.55%;
    box-sizing: border-box;

    input {
      width: 100%;
      height: 100%;
      box-sizing: border-box;
      padding: 0.15em 0.45em;
      border: 1px solid #a4a8aa;
      border-radius: 0;
      background: #fff;
      color: #202326;
      font-size: 0.9em;
      outline-color: #72b9f4;
    }
  }

  .category-list {
    position: absolute;
    top: 7.8%;
    bottom: 2.4%;
    left: 5.05%;
    width: 15.15%;
    overflow-x: hidden;
    overflow-y: auto;
    background: rgb(255 255 255 / 5%);
  }

  .category-group {
    padding-bottom: 0.55em;

    h3 {
      margin: 0;
      padding: 0.3em 0.55em;
      font-size: 0.95em;
      font-weight: 700;
    }

    button {
      display: block;
      width: 100%;
      padding: 0.2em 0.55em 0.2em 1.15em;
      border: 0;
      background: transparent;
      text-align: left;
    }

    button:hover,
    button.active {
      background: #8ec5f2;
    }
  }

  .item-panel {
    position: absolute;
    top: 6.25%;
    bottom: 2.5%;
    left: 20.7%;
    width: 37.5%;
    overflow: hidden;
  }

  .panel-heading {
    display: flex;
    align-items: center;
    gap: 0.75em;
    min-height: 2em;
    padding: 0.15em 0.45em;
    color: #f5f5f5;
    background: rgb(70 74 77 / 40%);

    span {
      opacity: 0.85;
    }
  }

  .item-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(78px, 1fr));
    gap: 0.45em;
    height: calc(100% - 2.3em);
    padding: 0.45em;
    overflow-x: hidden;
    overflow-y: auto;
    align-content: start;
  }

  .item-card {
    display: flex;
    min-width: 0;
    flex-direction: column;
    align-items: center;
    gap: 0.35em;
    padding: 0.35em;
    border: 1px solid rgb(70 74 77 / 25%);
    background: rgb(245 245 245 / 72%);
    font-size: 0.9em;
    text-align: center;

    &:hover,
    &:focus-visible {
      border-color: #66aee9;
      background: #d7ecfb;
    }
  }

  .item-icon {
    display: grid;
    width: 4.2em;
    height: 4.2em;
    place-items: center;
    border: 1px solid #babfc1;
    background: linear-gradient(145deg, #f8f8f8, #c8ccce);
    color: #687176;
    font-size: 1.25em;
    font-weight: 700;
  }

  .item-thumbnail-wrap {
    position: relative;
    display: grid;
    width: 100%;
    aspect-ratio: 1;
    place-items: center;
  }

  .item-thumbnail {
    width: 100%;
    height: 100%;
    object-fit: contain;
  }

  .item-thumbnail-name {
    position: absolute;
    right: 0;
    bottom: 0;
    left: 0;
    padding: 0.25em;
    background: rgb(25 30 34 / 85%);
    color: #fff;
    opacity: 0;
    transition: opacity 0.15s ease;
  }

  .item-card:hover .item-thumbnail-name,
  .item-card:focus-visible .item-thumbnail-name {
    opacity: 1;
  }

  .empty-state {
    margin: 1em;
    padding: 0.65em;
    background: rgb(255 255 255 / 72%);
  }

  .tool-tabs {
    position: absolute;
    top: 3.9%;
    left: 59.4%;
    display: flex;
    width: 15.2%;
    height: 2.1%;
    gap: 2px;
    overflow: hidden;

    button {
      flex: 1 1 0;
      min-width: 0;
      padding: 0;
      border: 0;
      background: transparent;
      font-size: 0.82em;
      white-space: nowrap;
    }

    button.active {
      font-weight: 700;
    }
  }

  .tool-list {
    position: absolute;
    top: 6.15%;
    bottom: 2.4%;
    left: 59.4%;
    width: 6.4%;
    overflow-x: hidden;
    overflow-y: auto;
    background: rgb(255 255 255 / 68%);

    button {
      display: block;
      width: 100%;
      min-height: 1.9em;
      padding: 0.2em 0.45em;
      border: 0;
      background: transparent;
      text-align: left;
    }

    button:hover,
    button.active {
      background: #8ec5f2;
    }
  }

  .tool-details {
    position: absolute;
    top: 5.8%;
    bottom: 2.4%;
    left: 66.5%;
    width: 28.4%;
    box-sizing: border-box;
    padding: 0.8em;
    overflow-x: hidden;
    overflow-y: auto;
    background: rgb(255 255 255 / 96%);

    p {
      margin: 0.6em 0;
    }
  }

  .tool-setting {
    display: flex;
    flex-direction: column;
    gap: 0.3em;
    margin-top: 1em;

    select {
      padding: 0.35em;
      border: 1px solid #a4a8aa;
      background: #fff;
      color: #202326;
    }
  }

  .numpad-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 0.35em;
    max-width: 14em;
  }

  .numpad-key {
    padding: 0.5em 0;
    border: 1px solid rgb(70 74 77 / 35%);
    background: rgb(245 245 245 / 85%);
    font-weight: 700;

    &.wide {
      grid-column: span 2;
    }

    &:hover,
    &:focus-visible {
      border-color: #66aee9;
      background: #d7ecfb;
    }

    &.active {
      border-color: #2f8fe0;
      background: #8ec5f2;
    }
  }

  .material-picker {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(6em, 1fr));
    gap: 0.5em;
    margin-top: 1em;
  }

  .material-card {
    display: flex;
    min-width: 0;
    flex-direction: column;
    align-items: center;
    gap: 0.3em;
    padding: 0.35em;
    border: 1px solid rgb(70 74 77 / 25%);
    background: rgb(245 245 245 / 72%);
    font-size: 0.9em;
    text-align: center;

    &:hover,
    &:focus-visible {
      border-color: #66aee9;
      background: #d7ecfb;
    }

    &.active {
      border-color: #2f8fe0;
      background: #8ec5f2;
      font-weight: 700;
    }
  }

  // Checkerboard behind each swatch so transparent materials read as transparent.
  .material-preview {
    position: relative;
    display: block;
    width: 100%;
    aspect-ratio: 1;
    overflow: hidden;
    border: 1px solid #babfc1;
    background-color: #e4e6e7;
    background-image:
      linear-gradient(45deg, #b9bdc0 25%, transparent 25%, transparent 75%, #b9bdc0 75%),
      linear-gradient(45deg, #b9bdc0 25%, transparent 25%, transparent 75%, #b9bdc0 75%);
    background-position: 0 0, 0.45em 0.45em;
    background-size: 0.9em 0.9em;
  }

  .material-swatch {
    position: absolute;
    inset: 0;
  }

  .swatch-normal {
    background: #8a9096;
  }

  .swatch-glass {
    background: linear-gradient(135deg, rgb(190 225 245 / 65%), rgb(150 200 235 / 35%));
    box-shadow: inset 0 0 0 1px rgb(255 255 255 / 60%);
  }

  .swatch-ghost {
    background: rgb(225 235 245 / 18%);
    box-shadow: inset 0 0 0 1px rgb(255 255 255 / 35%);
  }

  .swatch-neon {
    background: #19f0ff;
    box-shadow:
      inset 0 0 0.8em #e8ffff,
      0 0 0.8em #19f0ff;
  }

  .swatch-chrome {
    background: linear-gradient(135deg, #f4f6f8, #8c949c 35%, #e3e7ea 55%, #6f777e 80%, #c9ced2);
  }

  // Animated materials. They mirror the in-game presets:
  // Warp Sheet = swirling blue/purple/cyan, Stasis Shield = pulsing blue sheet,
  // TV Static = flickering noise.
  .swatch-warp {
    inset: -40%;
    background: conic-gradient(#2850d8, #8a3cd8, #20c8e8, #2850d8);
    animation: material-warp-spin 3s linear infinite;
  }

  .swatch-stasis {
    background: linear-gradient(160deg, rgb(60 140 255 / 85%), rgb(30 90 220 / 55%));
    box-shadow: inset 0 0 0.9em rgb(170 215 255 / 90%);
    animation: material-stasis-pulse 1.3s ease-in-out infinite alternate;
  }

  .swatch-static {
    background-color: #888;
    background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='48' height='48'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>");
    background-size: 48px 48px;
    filter: grayscale(1) contrast(1.5);
    animation: material-static-flicker 0.4s steps(1) infinite;
  }

  @keyframes material-warp-spin {
    to {
      transform: rotate(360deg);
    }
  }

  @keyframes material-stasis-pulse {
    from {
      opacity: 0.3;
    }

    to {
      opacity: 1;
    }
  }

  @keyframes material-static-flicker {
    0% {
      background-position: 0 0;
    }

    20% {
      background-position: -12px 8px;
    }

    40% {
      background-position: 20px -14px;
    }

    60% {
      background-position: -6px -20px;
    }

    80% {
      background-position: 16px 10px;
    }
  }

  @media (prefers-reduced-motion: reduce) {
    .swatch-warp,
    .swatch-stasis,
    .swatch-static {
      animation: none;
    }
  }

  .sr-only {
    position: absolute;
    width: 1px;
    height: 1px;
    padding: 0;
    overflow: hidden;
    clip: rect(0, 0, 0, 0);
    white-space: nowrap;
    border: 0;
  }
</style>