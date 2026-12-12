<template>
  <div class="xash-settings">
    <LoadingSlideshow v-if="loading || launching" />

    <!-- Landing page — TS only -->
    <XashLanding v-if="!loading" />

    <!-- Loading / download progress screen overlaid on top of the slideshow -->
    <XashLoading v-if="loading" />
  </div>
</template>

<script setup lang="ts">
import { storeToRefs } from 'pinia';
import { defineAsyncComponent } from 'vue';
import { useXashStore } from '/@/stores/store';
import XashLanding from '/@/components/XashLanding.vue';
import LoadingSlideshow from '/@/components/LoadingSlideshow.vue';

const XashLoading = defineAsyncComponent(
  () => import('/@/components/XashLoading.vue'),
);
const store = useXashStore();
const { loading, launching } = storeToRefs(store);
</script>
