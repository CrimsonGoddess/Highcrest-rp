<script setup>
import RecentRouteItem from './RecentRouteItem.vue'
import SectionTitle from './SectionTitle.vue'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { recentRoutes } = storeToRefs(menuData)
</script>

<template>
  <div class="recent-routes">
    <SectionTitle title="Last Route History" />

    <div class="routes-wrapper">
      <template v-for="route in recentRoutes">
        <RecentRouteItem :routeName="route.routeName" :routeDate="route.time" />
      </template>
    </div>

    <div class="start-button" @click="menuData.startJob()">Start</div>
  </div>
</template>

<style scoped>
.recent-routes {
  width: calc(100% + 1vh);
}

.routes-wrapper {
  display: flex;
  flex-direction: column;
  gap: 0.5vh;
  height: calc(3.5vh * 3 + 1.5vh);
  overflow-y: auto;
  padding-bottom: 1px;
  margin-bottom: 1vh;
  transform: translateX(1vh);
  padding-right: 1vh;
}

.routes-wrapper::-webkit-scrollbar {
  width: 1px;
  border-radius: 2px;
}

.routes-wrapper::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.25);
  border-radius: 2px;
}

.routes-wrapper::-webkit-scrollbar-track {
  background: rgba(255, 255, 255, 0.15);
  border-radius: 2px;
}

.start-button {
  width: calc(100% - 1vh);
  margin-left: 1vh;
  height: 4vh;
  background: rgba(52, 171, 222, 0.25);
  border: 0.5px solid #34abde;
  border-radius: 2px;
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 12px;
  line-height: 100%;
  color: #ffffff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.start-button:hover {
  background: rgba(52, 171, 222, 0.35);
}
</style>
