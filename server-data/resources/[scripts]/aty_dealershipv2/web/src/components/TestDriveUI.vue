<script setup>
defineProps({
  time: Number,
  locales: Object
})
</script>

<template>
  <div class="test-drive-container">
    <div class="test-drive-card">
      <div class="test-drive-header">
        <div class="icon">
          <svg
            width="24"
            height="24"
            viewBox="0 0 24 24"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              d="M21 12C21 16.9706 16.9706 21 12 21C7.02944 21 3 16.9706 3 12C3 7.02944 7.02944 3 12 3C16.9706 3 21 7.02944 21 12Z"
              stroke="currentColor"
              stroke-width="2"
            />
            <path
              d="M12 7V12L15 15"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
              stroke-linejoin="round"
            />
          </svg>
        </div>
        <div class="info">
          <div class="title">{{ locales.test_drive || 'Test Drive Mode' }}</div>
          <div class="subtitle">
            {{ locales.test_drive_started || 'Explore the vehicle performance' }}
          </div>
        </div>
        <div class="timer" :class="{ 'low-time': time < 10 }">{{ time }}<span>s</span></div>
      </div>
      <div class="progress-bar">
        <div class="progress-fill" :style="{ width: (time / 60) * 100 + '%' }"></div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.test-drive-container {
  position: fixed;
  bottom: 2vh;
  left: 50%;
  transform: translateX(-50%);
  z-index: 9999;
  pointer-events: none;
}

.test-drive-card {
  background: rgba(12, 14, 18, 0.95);
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 1rem 1.2rem;
  border-radius: 8px;
  min-width: 300px;
  display: flex;
  flex-direction: column;
  gap: 0.8rem;
}

.test-drive-header {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.icon {
  color: var(--primary-color);
  background: var(--primary-color-01);
  width: 44px;
  height: 44px;
  border-radius: 5px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.info {
  flex-grow: 1;
}

.title {
  color: #fff;
  font-family: 'Poppins', sans-serif;
  font-weight: 500;
  font-size: 0.85rem;
}

.subtitle {
  color: rgba(255, 255, 255, 0.5);
  font-family: 'Poppins', sans-serif;
  font-size: 0.6rem;
}

.timer {
  font-family: 'Outfit', sans-serif;
  font-weight: 600;
  font-size: 1.5rem;
  color: #fff;
  display: flex;
  align-items: baseline;
  min-width: 50px;
  justify-content: flex-end;
  transition: all 0.3s ease;
}

.timer span {
  font-size: 0.8rem;
  opacity: 0.5;
  margin-left: 2px;
}

.low-time {
  color: var(--status-error);
  text-shadow: 0 0 15px var(--status-error);
  animation: pulse 1s infinite;
}

.progress-bar {
  width: 100%;
  height: 3px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 10px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: var(--primary-color);
  transition: width 0.3s linear;
  box-shadow: 0 0 10px var(--primary-color);
}

@keyframes pulse {
  0% {
    opacity: 1;
  }
  50% {
    opacity: 0.7;
  }
  100% {
    opacity: 1;
  }
}
</style>
