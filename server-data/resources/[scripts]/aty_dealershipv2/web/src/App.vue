<script setup>
import Dealership from './components/DealerShip.vue'
import BossMenu from './components/BossMenu.vue'
import AdminMenu from './components/AdminMenu.vue'
import InstallmentsMenu from './components/InstallmentsMenu.vue'
import Popup from './components/PopUp.vue'
import DevTools from './components/DevTools.vue'
import DirectSale from './components/DirectSale.vue'
import Loader from './components/Loader.vue'
import TestDriveUI from './components/TestDriveUI.vue'

import nuiEvents from './utils/nui-events'
import { onMounted } from 'vue'

onMounted(() => {
  nuiEvents()
})

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { menu, popupData, hide, testDriveActive, locales } = storeToRefs(menuData)

window.addEventListener('keydown', (event) => {
  if (event.key === 'Escape') {
    if (popupData.value.active) {
      menuData.closePopup()
    } else if (menu) {
      menuData.closeMenu()
    }
  }
})
</script>

<template>
  <Transition name="fade">
    <Dealership v-if="menu === 'dealership' && !hide" />
  </Transition>

  <Transition name="fade">
    <BossMenu v-if="menu === 'boss'" :class="{ hidden: hide }" />
  </Transition>

  <Transition name="fade">
    <Popup v-if="popupData.active" :class="{ hidden: hide }" />
  </Transition>

  <Transition name="fade">
    <AdminMenu v-if="menu === 'admin'" :class="{ hidden: hide }" />
  </Transition>

  <Transition name="fade">
    <InstallmentsMenu v-if="menu === 'installments'" :class="{ hidden: hide }" />
  </Transition>

  <Transition name="fade">
    <DirectSale v-if="menu === 'direct-sale'" :class="{ hidden: hide }" />
  </Transition>

  <DevTools />
  <Loader />

  <Transition name="fade">
    <TestDriveUI v-if="testDriveActive" :time="menuData.getDriveTime" :locales="locales" />
  </Transition>
</template>

<style scoped>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.3s;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

.hidden {
  opacity: 0.5 !important;
  transform: translate(50%, -50%);
}
</style>
