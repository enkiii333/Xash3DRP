<template>
  <div
    class="derma-loading"
    role="progressbar"
    :aria-valuenow="displayPercent"
    aria-valuemin="0"
    aria-valuemax="100"
    :aria-label="statusText"
  >
    <div class="derma-loading__label">{{ statusText }}</div>
    <div class="derma-loading__row">
      <div class="derma-loading__track">
        <span
          v-for="n in SEGMENT_COUNT"
          :key="n"
          class="derma-loading__block"
          :class="{ 'is-filled': n <= filledBlocks }"
        />
      </div>
      <button
        type="button"
        class="derma-loading__cancel"
        @click="cancelLoad"
      >
        Cancel
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue';
import { storeToRefs } from 'pinia';
import { useXashStore } from '/@/stores/store';
import type { BootPhase } from '/@/services/xash-loader.ts';
import XashLoader from '/@/services/xash-loader.ts';

const SEGMENT_COUNT = 22;

const store = useXashStore();
const { bootPhase, bootPercent, loadingProgress } = storeToRefs(store);

const phase = computed<BootPhase>(() => bootPhase.value ?? 'download');
const rawPercent = computed(() => bootPercent.value ?? loadingProgress.value ?? 0);
const displayPercent = computed(() => Math.max(0, Math.min(100, Math.round(rawPercent.value))));

// Indeterminate ticker for phases without byte counts (engine / filesystem / starting)
const pulseStep = ref(0);
let pulseTimer: ReturnType<typeof setInterval> | null = null;

onMounted(() => {
  pulseTimer = setInterval(() => {
    pulseStep.value = (pulseStep.value + 1) % (SEGMENT_COUNT + 1);
  }, 160);
});

onBeforeUnmount(() => {
  if (pulseTimer) clearInterval(pulseTimer);
});

const filledBlocks = computed(() => {
  if (phase.value === 'starting') return SEGMENT_COUNT;
  if (bootPercent.value != null || loadingProgress.value > 0) {
    return Math.round((displayPercent.value / 100) * SEGMENT_COUNT);
  }
  return Math.max(3, pulseStep.value);
});

const statusText = computed(() => {
  switch (phase.value) {
    case 'download':
      return bootPercent.value != null
        ? `Downloading game/dmrp.zip (${displayPercent.value}%)`
        : 'Downloading game/dmrp.zip...';
    case 'engine':
      return 'Loading Xash3D engine...';
    case 'filesystem':
      return 'Mounting game files...';
    case 'starting':
      return 'Connecting to server...';
    default:
      return 'Loading...';
  }
});

function cancelLoad() {
  XashLoader.allowUnload();
  const url = new URL(window.location.href);
  url.searchParams.delete('autoplay');
  window.location.href = url.toString();
}
</script>

<style scoped lang="scss">
.derma-loading {
  position: fixed;
  right: 1rem;
  bottom: 1rem;
  z-index: 20;
  box-sizing: border-box;
  width: min(26rem, calc(100vw - 2rem));
  padding: 8px 10px;
  border: 1px solid #292929;
  background: #666;
  color: #f3f3f3;
  font: 12px Arial, Helvetica, sans-serif;
  box-shadow: inset 1px 1px #888, inset -1px -1px #444, 1px 1px 4px rgba(0, 0, 0, 0.65);
  pointer-events: auto;

  &__label {
    margin: 0 0 6px;
    color: #f3f3f3;
    font-size: 12px;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  &__row {
    display: flex;
    align-items: center;
    gap: 8px;
  }

  &__track {
    flex: 1 1 auto;
    display: grid;
    grid-template-columns: repeat(22, 1fr);
    gap: 2px;
    height: 18px;
    padding: 3px 4px;
    border: 1px solid #353535;
    background: #484848;
    box-shadow: inset 1px 1px #2f2f2f, inset -1px -1px #6a6a6a;
  }

  &__block {
    display: block;
    height: 100%;
    background: transparent;

    &.is-filled {
      background: #f4f4f4;
    }
  }

  &__cancel {
    flex: 0 0 auto;
    height: 24px;
    padding: 0 12px;
    border: 1px solid #353535;
    background: #c8c8c8;
    color: #1f1f1f;
    font: 12px Arial, Helvetica, sans-serif;
    box-shadow: inset 1px 1px #ededed, inset -1px -1px #8c8c8c;
    cursor: pointer;

    &:hover {
      background: #d6d6d6;
    }

    &:active {
      background: #b5b5b5;
      box-shadow: inset 1px 1px #7c7c7c, inset -1px -1px #e5e5e5;
    }
  }
}
</style>
