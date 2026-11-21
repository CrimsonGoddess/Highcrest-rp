<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { keyCoords, showKey } = storeToRefs(menuData)
</script>

<template>
  <div
    class="key"
    v-if="showKey"
    :style="{
      position: 'absolute',
      left: keyCoords.x + '%',
      top: keyCoords.y + '%',
      transform: 'translate(-' + keyCoords.x + '%, -' + keyCoords.y + '%)'
    }"
  >
    E
  </div>
</template>

<style lang="css" scoped>
.key {
  width: 2vw;
  height: 2vw;
  background: #0b0c0d;
  outline: 3px solid rgba(16, 16, 16, 0.5);
  border-radius: 5px;
  display: flex;
  justify-content: center;
  align-items: center;
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.8vw;
  color: #ffffff;
}
</style>
