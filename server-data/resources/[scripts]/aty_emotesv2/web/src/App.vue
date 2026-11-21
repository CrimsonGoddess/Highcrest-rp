<script setup>
import PageViewer from './components/PageViewer.vue'
import Settings from './components/Settings.vue'
import Request from './components/Request.vue'
import nuiEvents from './utils/nui-events'
import { onMounted } from 'vue'

import { useMenuData } from './stores/data'
import { storeToRefs } from 'pinia'
import { fetchNui } from './utils'

const menuData = useMenuData()
const { open, settingsOpen, selecting, request, settings } = storeToRefs(menuData)

onMounted(() => {
  nuiEvents()
  fetchNui('loaded', { settings: settings.value })
})

window.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && settingsOpen.value) {
    menuData.toggleSettings()
  } else if (e.key === 'Escape' && open.value) {
    menuData.toggleMenu(false)
    fetchNui('closeMenu')
  }
})
</script>

<template>
  <PageViewer />

  <Transition name="fade">
    <Settings v-if="settingsOpen && open && !selecting" />
  </Transition>

  <Transition name="fade">
    <Request v-if="Object.keys(request).length > 0" />
  </Transition>
</template>

<style scoped></style>
