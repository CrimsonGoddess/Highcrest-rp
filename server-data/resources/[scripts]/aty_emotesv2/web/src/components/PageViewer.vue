<script setup>
import Extended from './pages/Extended.vue'
import Minified from './pages/Minified.vue'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { theme, open } = storeToRefs(menuData)
</script>

<template>
  <transition name="fade">
    <Extended v-if="theme === 'extended' && open" />
  </transition>

  <transition name="fade">
    <Minified v-if="theme === 'minified' && open" />
  </transition>
</template>

<style scoped></style>
