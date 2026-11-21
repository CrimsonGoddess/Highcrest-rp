<script setup>
import RouteItem from './RouteItem.vue'
import SectionTitle from './SectionTitle.vue'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { routes, selectedRoute, recentRoutes } = storeToRefs(menuData)
</script>

<template>
  <div class="routes">
    <SectionTitle title="Routes" />

    <div class="routes-wrapper">
      <template v-for="(route, i) in routes">
        <RouteItem
          :i="i"
          :active="selectedRoute === i"
          :locked="route.minRoutes > recentRoutes?.length || 0"
          :playerRoutes="recentRoutes?.length || 0"
          :routeName="route.routeName"
          :routeData="{
            stops: Object.values(route.Stops).length,
            activeWorkers: route.activeWorkers,
            time: route.time,
            price: route.price,
            total: route.salary,
            minRoutes: route.minRoutes
          }"
        />
      </template>
    </div>
  </div>
</template>

<style scoped>
.routes {
  width: calc(100% + 1vh);
}

.routes-wrapper {
  display: flex;
  flex-direction: column;
  gap: 1vh;
  height: calc(10vh * 3 + 2vh);
  overflow-y: auto;
  padding-right: 1vh;
  transform: translateX(1vh);
  padding-bottom: 1px;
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
</style>
