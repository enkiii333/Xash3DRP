<template>
  <div class="loading-slideshow" aria-hidden="true">
    <div
      class="loading-slideshow__slide"
      :style="{ backgroundImage: `url(${currentSlide})` }"
    />
    <div class="loading-slideshow__vignette" />
  </div>
</template>

<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue';

const SLIDES: string[] = [
  '/backgrounds/alex_gem_our_small_fleet.jpg',
  '/backgrounds/battleghost_alyx.png',
  '/backgrounds/betel_arg_welcome_to_gmod.jpg',
  '/backgrounds/brezz_prop_wars.jpg',
  '/backgrounds/busti_crazy_builders.jpg',
  '/backgrounds/candyapple_kleiner_and_lamarr.jpg',
  '/backgrounds/chernobill_gary_mod.jpg',
  '/backgrounds/cobalt_tables_have_turned.jpg',
  '/backgrounds/con_citizens_revolt.png',
  '/backgrounds/cptsledgehammer_gmod_chapel.jpg',
  '/backgrounds/dipski_garrys_express.png',
  '/backgrounds/dirtypeso_a_world_of_pure_imagination.png',
  '/backgrounds/du_citadel_core_meltdown.jpg',
  '/backgrounds/edd_construct_isometric.png',
  '/backgrounds/filmchae_making_way.jpg',
  '/backgrounds/gizmo_the_canbine.jpg',
  '/backgrounds/glassesman_metrocop_in_tunnel.jpg',
  '/backgrounds/hauptmann_cone_thief.jpg',
  '/backgrounds/hiddenwave8d_noshpa_gmod_workshop.png',
  '/backgrounds/hydralisk_fire.png',
  '/backgrounds/idiotdoug_bucket_by_the_window.png',
  '/backgrounds/idiotdoug_red_and_blue.png',
  '/backgrounds/ink_railroad.jpg',
  '/backgrounds/intruso_orangebox_race.jpg',
  '/backgrounds/ivretor_super_valve_bros.png',
  '/backgrounds/kushpew_i_want_that_physgun.jpg',
  '/backgrounds/kushpew_mom_help.jpg',
  '/backgrounds/lemon_juice_dome_land.jpg',
  '/backgrounds/lukaswbrr_one_new_universe.png',
  '/backgrounds/lunascribbles_poker_in_space.png',
  '/backgrounds/madsonium_welcome_to_gmod.jpg',
  '/backgrounds/minic23_discover.png',
  '/backgrounds/noga_gm.jpg',
  '/backgrounds/noga_meeting_in_the_ruins.jpg',
  '/backgrounds/noga_the_first_snow.png',
  '/backgrounds/noshpa_pick_up_that_can.jpg',
  '/backgrounds/olmate_ubafest_kowloon_sky_city.jpg',
  '/backgrounds/olmate_ubafest_shrine_of_the_physgod.jpg',
  '/backgrounds/operator7191_gravity.jpg',
  '/backgrounds/pajtajster_gwick.jpg',
  '/backgrounds/paz_3_star_check_in.jpg',
  '/backgrounds/paz_prop_hunt_alyx.jpg',
  '/backgrounds/piggo_flight_of_the_construct.jpg',
  '/backgrounds/ribbit_stools_and_drinks.png',
  '/backgrounds/sekai_memories.png',
  '/backgrounds/shikardos007_under_the_bridge.png',
  '/backgrounds/shut_up_bofreemian_rhapsody.jpg',
  '/backgrounds/teops_g_planet.png',
  '/backgrounds/thenebeskymuz_city_seventeen.png',
  '/backgrounds/underain_midway.jpg',
  '/backgrounds/xenonuke_gateway_station.png',
];

const index = ref(0);
const currentSlide = computed(() => SLIDES[index.value]);
let timer: ReturnType<typeof setInterval> | null = null;

function preloadNext(nextIdx: number) {
  const img = new Image();
  img.src = SLIDES[nextIdx];
}

onMounted(() => {
  preloadNext(1 % SLIDES.length);
  timer = setInterval(() => {
    index.value = (index.value + 1) % SLIDES.length;
    preloadNext((index.value + 1) % SLIDES.length);
  }, 2000);
});

onBeforeUnmount(() => {
  if (timer) clearInterval(timer);
});
</script>

<style scoped>
.loading-slideshow {
  position: fixed;
  inset: 0;
  z-index: 15;
  pointer-events: none;
  overflow: hidden;
  background: #010a04;
}

.loading-slideshow__slide {
  position: absolute;
  inset: 0;
  background-size: cover;
  background-position: center;
  background-repeat: no-repeat;
  transition: background-image 0.35s ease-in-out;
}

.loading-slideshow__vignette {
  position: absolute;
  inset: 0;
  background: radial-gradient(circle at center, rgba(0, 0, 0, 0) 0%, rgba(0, 0, 0, 0) 100%);
}
</style>
