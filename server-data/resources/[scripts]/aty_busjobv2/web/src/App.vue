<script setup>
import HeaderComponent from './components/HeaderComponent.vue'
import HeaderDescription from './components/HeaderDescription.vue'
import PlayerProfile from './components/PlayerProfile.vue'
import RoutesComponent from './components/RoutesComponent.vue'
import RecentRoutes from './components/RecentRoutes.vue'
import RouteInfo from './components/popups/RouteInfo.vue'
import NotifyApp from './components/popups/NotifyApp.vue'
import nuiEvents from './utils/nui-events'
import MainLine from '@/assets/line-main.png'

import { onMounted } from 'vue'
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

onMounted(() => {
  nuiEvents()
})

const menuData = useMenuData()
const { open } = storeToRefs(menuData)

window.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    menuData.toggleMenu(false)
  }
})
</script>

<template>
  <RouteInfo />
  <NotifyApp />

  <main v-if="open">
    <div class="container">
      <div class="main-line">
        <img :src="MainLine" alt="line" />
      </div>
      <HeaderComponent />
      <HeaderDescription />
      <PlayerProfile />
      <RoutesComponent />
      <RecentRoutes />
      <div class="main-line">
        <img :src="MainLine" alt="line" />
      </div>
    </div>
  </main>
</template>

<style scoped>
.main-line {
  position: absolute;
  top: 0;
  right: -10%;
  width: 120%;
  z-index: 1;
}

.main-line img {
  width: 100%;
  height: auto;
}

.main-line:last-child {
  bottom: 0;
  top: auto;
}

.main-line:first-child::after {
  content: '';
  position: absolute;
  top: -50%;
  right: 30%;
  width: 20vw;
  height: 5vh;
  border-radius: 50%;
  background: #349dde;
  filter: blur(72px);
  z-index: -1;
}

.main-line:first-child::before {
  content: '';
  position: absolute;
  top: -40%;
  right: 0;
  width: 12vw;
  height: 4vh;
  border-radius: 50%;
  background: #fff;
  filter: blur(72px);
  z-index: -1;
}

.main-line:last-child::after {
  content: '';
  position: absolute;
  top: 50%;
  right: 50%;
  transform: translateX(50%);
  width: 100%;
  height: 4vh;
  border-radius: 50%;
  background: #349dde;
  filter: blur(72px);
  z-index: -1;
}
</style>
