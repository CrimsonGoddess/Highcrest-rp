<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { locales } = storeToRefs(menuData)
</script>

<template>
  <div v-if="menuData.loading" class="loader-overlay">
    <div class="loader-content">
      <div class="spinner">
        <div class="inner-circle"></div>
        <div class="glow"></div>
      </div>
      <div class="loader-text">{{ locales.loading_vehicle || 'Loading Vehicle...' }}</div>
    </div>
  </div>
</template>

<style scoped>
.loader-overlay {
  position: fixed;
  inset: 0;
  z-index: 999999;
  background: rgba(0, 0, 0, 0.7);
  display: flex;
  align-items: center;
  justify-content: center;
  pointer-events: all;
}

.loader-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2rem;
}

.spinner {
  position: relative;
  width: 100px;
  height: 100px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.inner-circle {
  width: 100%;
  height: 100%;
  border: 4px solid rgba(105, 255, 236, 0.1);
  border-top: 4px solid var(--button-primary-start);
  border-radius: 50%;
  animation: spin 1s cubic-bezier(0.4, 0, 0.2, 1) infinite;
}

.glow {
  position: absolute;
  width: 100%;
  height: 100%;
  border-radius: 50%;
  box-shadow: 0 0 30px var(--primary-color-06);
  opacity: 0.5;
  animation: pulse 2s ease-in-out infinite;
}

.loader-text {
  font-family: 'Christopher';
  font-size: 2.5rem;
  background: linear-gradient(
    94.32deg,
    var(--button-primary-start) 4.17%,
    var(--button-primary-end) 129.78%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  text-shadow: 0px 10px 40px var(--primary-color-06);
  letter-spacing: 2px;
  animation: text-pulse 2s ease-in-out infinite;
}

@keyframes spin {
  from {
    transform: rotate(0deg);
  }
  to {
    transform: rotate(360deg);
  }
}

@keyframes pulse {
  0%,
  100% {
    transform: scale(1);
    opacity: 0.3;
  }
  50% {
    transform: scale(1.1);
    opacity: 0.6;
  }
}

@keyframes text-pulse {
  0%,
  100% {
    filter: brightness(1);
  }
  50% {
    filter: brightness(1.3);
  }
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.3s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
