<script setup>
import { useDataStore } from '@/stores/data'
const dataStore = useDataStore()

import InfoIcon from '@/icons/InfoIcon.vue'

const emit = defineEmits(['setUser'])
</script>

<template>
  <div class="page">
    <div class="page-title-wrapper">
      <div class="page-title">Citizen Database</div>
      <div class="page-subtitle">List of registered citizens</div>
    </div>

    <div class="users-wrapper">
      <div
        class="user"
        v-for="user in dataStore.getCitizenDatabase"
        :key="user.identifier"
        @click="emit('setUser', user)"
      >
        <div class="user-info">
          <div class="user-title">Citizen</div>
          <div class="user-name">{{ user.firstname }} {{ user.lastname }}</div>
        </div>

        <div class="icon"><InfoIcon /></div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.users-wrapper {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.user {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: rgba(108, 108, 108, 0.15);
  border-radius: 5px;
  padding: 5px 8px;
  cursor: pointer;
}

.user:hover {
  background: rgba(108, 108, 108, 0.25);
}

.user-info {
  display: flex;
  flex-direction: column;
}

.user-title {
  font-size: 8px;
  line-height: 12px;
  color: rgba(255, 255, 255, 0.5);
}

.user-name {
  font-weight: 500;
  font-size: 10px;
  line-height: 15px;
  color: rgba(255, 255, 255, 0.75);
}

.icon {
  display: flex;
  align-items: center;
  justify-content: center;
  color: #6c6c6c;
  cursor: pointer;
}

.icon:hover {
  color: #69ffec;
}
</style>
