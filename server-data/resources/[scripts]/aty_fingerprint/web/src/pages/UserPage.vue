<script setup>
import { useDataStore } from '@/stores/data'

const dataStore = useDataStore()
const emit = defineEmits(['editUser'])

defineProps({
  user: {
    type: Object,
    required: true,
  },
})
</script>

<template>
  <div class="page">
    <div
      class="page-title-wrapper"
      style="display: flex; justify-content: space-between; align-items: flex-start"
    >
      <div>
        <div class="page-title">Citizen Details</div>
        <div class="page-subtitle">Information about the citizen</div>
      </div>
      <button v-if="dataStore.getManualRegister" class="edit-btn" @click="emit('editUser', user)">
        Edit
      </button>
    </div>

    <div class="info-wrapper">
      <div class="user-info">
        <div class="title">Citizen ID</div>
        <div class="value smaller">{{ user.id }}</div>
      </div>
      <div class="user-info">
        <div class="title">Firstname</div>
        <div class="value">{{ user.firstname }}</div>
      </div>
      <div class="user-info">
        <div class="title">Lastname</div>
        <div class="value">{{ user.lastname }}</div>
      </div>
      <div class="user-info">
        <div class="title">Date of Birth</div>
        <div class="value">{{ user.dateOfBirth }}</div>
      </div>
      <div class="user-info">
        <div class="title">Gender</div>
        <div class="value">{{ user.gender }}</div>
      </div>
      <div class="user-info" v-if="user.nationality">
        <div class="title">Nationality</div>
        <div class="value">{{ user.nationality }}</div>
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

.info-wrapper {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.title {
  font-weight: 500;
  font-size: 10px;
  line-height: 15px;
  color: rgba(255, 255, 255, 0.5);
}

.value {
  font-weight: 500;
  font-size: 12px;
  line-height: 120%;
  color: rgba(255, 255, 255, 0.75);
  word-break: break-all;
}

.smaller {
  font-size: 10px;
}

.edit-btn {
  background: rgba(105, 255, 236, 0.15);
  color: #69ffec;
  border: none;
  border-radius: 4px;
  padding: 4px 12px;
  font-size: 9px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  margin-top: 6px;
}

.edit-btn:hover {
  background: rgba(105, 255, 236, 0.25);
}
</style>
