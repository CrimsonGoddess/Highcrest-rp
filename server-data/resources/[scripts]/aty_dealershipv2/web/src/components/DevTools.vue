<script setup>
import { onMounted, ref } from 'vue'
import { mockData } from '@/utils/mockData'

const isDev = ref(false)

onMounted(() => {
  if (!window.invokeNative) {
    isDev.value = true
    setTimeout(() => {
      // Auto-load common data
      window.postMessage({
        action: 'setLocales',
        locales: mockData.locales,
        colors: mockData.colors
      })
    }, 500)
  }
})

const openMenu = (type) => {
  if (type === 'admin') {
    window.postMessage(
      {
        action: 'openAdminMenu',
        dealerships: mockData.dealerships
      },
      '*'
    )
  } else if (type === 'boss') {
    window.postMessage(
      {
        action: 'openBossMenu',
        shop: mockData.bossShop
      },
      '*'
    )
  } else if (type === 'dealership') {
    window.postMessage(
      {
        action: 'openShop',
        vehicles: mockData.shopVehicles,
        selectedVehicle: mockData.shopVehicles[0]
      },
      '*'
    )
  } else if (type === 'installments') {
    window.postMessage(
      {
        action: 'openInstallmentsMenu',
        installments: mockData.installments
      },
      '*'
    )
  }
}
</script>

<template>
  <div class="dev-tools" v-if="isDev">
    <div class="header">Dev Tools</div>
    <div class="buttons">
      <button @click="openMenu('admin')">Admin</button>
      <button @click="openMenu('boss')">Boss</button>
      <button @click="openMenu('dealership')">Dealership</button>
      <button @click="openMenu('installments')">Installments</button>
    </div>
  </div>
</template>

<style scoped>
.dev-tools {
  position: fixed;
  top: 10px;
  right: 10px;
  background: rgba(0, 0, 0, 0.8);
  border: 1px solid rgba(255, 255, 255, 0.2);
  padding: 10px;
  border-radius: 8px;
  z-index: 9999;
  color: white;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.header {
  font-weight: bold;
  text-align: center;
  font-family: sans-serif;
  font-size: 14px;
}

.buttons {
  display: flex;
  gap: 5px;
}

button {
  background: #333;
  color: white;
  border: 1px solid #555;
  padding: 5px 10px;
  border-radius: 4px;
  cursor: pointer;
  font-family: sans-serif;
  font-size: 12px;
}

button:hover {
  background: #444;
}
</style>
