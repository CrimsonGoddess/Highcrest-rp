<script setup>
import FingerprintIcon from '@/icons/FingerprintIcon.vue'

const emit = defineEmits(['send-fingerprint-request'])

function sendFingerprintRequest() {
  emit('send-fingerprint-request')
}
</script>

<template>
  <div class="page">
    <div class="req-section">
      <div class="title-wrapper">
        <div class="title">Send Request</div>
        <div class="subtitle">Press to send a request to the closest citizen</div>
      </div>

      <div class="send-button" @click="sendFingerprintRequest">
        <FingerprintIcon />
      </div>
    </div>
  </div>
</template>

<style scoped>
.page {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.req-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
  flex: 1;
}

.title-wrapper {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 5px;
  text-align: center;
}

.title {
  font-size: 13px;
  font-weight: 600;
  color: #ffffff;
}

.subtitle {
  font-size: 9px;
  line-height: 120%;
  color: #ffffff87;
}

.send-button {
  width: 70px;
  height: 70px;
  border-radius: 50%;
  background: rgba(108, 108, 108, 0.15);
  display: flex;
  align-items: center;
  justify-content: center;
  color: #6c6c6c;
  cursor: pointer;
}

.send-button:hover {
  background: rgba(108, 108, 108, 0.25);
}
</style>
