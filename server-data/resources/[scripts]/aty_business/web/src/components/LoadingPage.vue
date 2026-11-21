<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { loading } = storeToRefs(menuData)
</script>

<template>
  <Transition name="fade">
    <div class="loading" v-if="loading"></div>
  </Transition>
</template>

<style scoped>
.loading {
  width: 100vw;
  height: 100vh;
  background: radial-gradient(50% 50% at 50% 50%, rgba(0, 0, 0, 0.2) 0%, rgba(0, 0, 0, 0.2) 100%);
  position: absolute;
  z-index: 9999;
  top: 0;
  left: 0;
}
</style>
