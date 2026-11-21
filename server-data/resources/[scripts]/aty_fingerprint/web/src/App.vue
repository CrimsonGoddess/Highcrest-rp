<script setup>
// Other
import { ref } from 'vue'
import { useDataStore } from '@/stores/data'
const dataStore = useDataStore()

// Icons
import SignalIcon from './icons/SignalIcon.vue'
import DashboardIcon from './icons/DashboardIcon.vue'
import UserIcon from './icons/UserIcon.vue'
import DatabaseIcon from './icons/DatabaseIcon.vue'

// Pages
import DashboardPage from './pages/DashboardPage.vue'
import UserPage from './pages/UserPage.vue'
import DatabasePage from './pages/DatabasePage.vue'
import RegisterPage from './pages/RegisterPage.vue'
import DevicesMenu from './components/DevicesMenu.vue'

let time = ref('01:41 PM')
let page = ref('dashboard')
let registerTargetId = ref('')
let registerEditMode = ref(false)
let registerInitialData = ref({})
let batteryLevel = ref(100)

let devicesMenuShow = ref(false)
let devicesMenuData = ref({ inventory: [], charging: [] })

function onDevicesClose() {
  devicesMenuShow.value = false
  fetch('https://aty_fingerprint/closeDevicesMenu', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({}),
  })
}

function onChargeDevice(slot) {
  fetch('https://aty_fingerprint/chargeDevice', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ slot }),
  })
}

function onClaimDevice(id) {
  fetch('https://aty_fingerprint/claimDevice', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ id }),
  })
}

function onClaimAllDevices() {
  fetch('https://aty_fingerprint/claimAllDevices', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({}),
  })
}

setInterval(() => {
  time.value = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
}, 1000)

const citizenData = ref([])
let loading = ref(false)

function setUser(user) {
  console.log(user)
  citizenData.value = user
  page.value = 'user'
}

function openEditUser(user) {
  registerTargetId.value = user.id
  registerInitialData.value = user
  registerEditMode.value = true
  page.value = 'register'
}

let isHolding = ref(false)
let progress = ref(0)
let holdInterval = null

function startHold() {
  if (isHolding.value) return
  isHolding.value = true
  progress.value = 0

  holdInterval = setInterval(() => {
    progress.value += 100 / (3000 / 10)
    if (progress.value >= 100) {
      finishHold()
    }
  }, 10)
}

function stopHold() {
  if (!isHolding.value) return
  isHolding.value = false
  clearInterval(holdInterval)
  if (progress.value < 100) {
    progress.value = 0
  }
}

function finishHold() {
  clearInterval(holdInterval)
  isHolding.value = false
  progress.value = 0
  dataStore.setUiOpen(false)
  dataStore.setIsRequested(false)

  fetch('https://aty_fingerprint/fingerprintResponse', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ response: true }),
  })
}

window.addEventListener('message', function (event) {
  if (event.data.action === 'open') {
    dataStore.setUiOpen(true)
    dataStore.setCitizenDatabase(event.data.citizens)
    dataStore.setManualRegister(event.data.manualRegister)
    dataStore.setIsRequested(false)
    if (event.data.battery !== undefined) {
      batteryLevel.value = event.data.battery
    }
  }

  if (event.data.action === 'openRequestMenu') {
    dataStore.setIsRequested(true)
    dataStore.setUiOpen(true)
  }

  if (event.data.action === 'openDevicesMenu') {
    devicesMenuData.value = event.data.devices
    devicesMenuShow.value = true
  }

  if (event.data.action === 'closeDevicesMenu') {
    devicesMenuShow.value = false
  }
})

window.addEventListener('keydown', function (event) {
  if (event.key === 'Escape') {
    if (dataStore.getIsRequested) {
      fetch('https://aty_fingerprint/fingerprintResponse', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ response: false }),
      })
    }

    fetch('https://aty_fingerprint/close', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({}),
    })

    dataStore.setUiOpen(false)
    dataStore.setIsRequested(false)
    devicesMenuShow.value = false

    page.value = 'dashboard'
  }
})

async function sendFingerprintRequest() {
  loading.value = true

  const response = await fetch(`https://aty_fingerprint/fingerprintRequest`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({}),
  })
  loading.value = false

  let data = await response.json()

  if (data.response) {
    if (data.citizenData) {
      setUser(data.citizenData)
    } else if (dataStore.getManualRegister) {
      registerTargetId.value = data.playerId
      registerEditMode.value = false
      registerInitialData.value = {}
      page.value = 'register'
    } else {
      console.log('Not found in DB')
    }
  } else {
    console.log('YOOĞK')
  }
}
</script>

<template>
  <Transition name="slide">
    <main :class="{ requested: dataStore.getIsRequested }" v-if="dataStore.getUiOpen">
      <img src="/body.png" alt="body" class="body" />

      <div
        class="finger-button"
        v-if="dataStore.getIsRequested"
        @mousedown="startHold"
        @mouseup="stopHold"
        @mouseleave="stopHold"
        @touchstart="startHold"
        @touchend="stopHold"
      >
        <div class="scan-line" v-if="isHolding"></div>
        <div class="progress-bar" v-if="isHolding">
          <div class="progress-fill" :style="{ width: progress + '%' }"></div>
        </div>
      </div>

      <div class="screen">
        <template v-if="loading">
          <div class="loading">
            <div class="spinner"></div>
            <div class="loading-text">Loading...</div>
          </div>
        </template>

        <template v-else>
          <div class="header">
            <div class="time">{{ time }}</div>
            <div class="status-icons">
              <span class="battery-text">%{{ batteryLevel }}</span>
              <SignalIcon />
            </div>
          </div>

          <div class="page-wrapper">
            <DashboardPage
              v-if="page === 'dashboard'"
              @send-fingerprint-request="sendFingerprintRequest"
            />
            <UserPage v-if="page === 'user'" :user="citizenData" @edit-user="openEditUser" />
            <DatabasePage v-if="page === 'database'" @set-user="setUser" />
            <RegisterPage
              v-if="page === 'register'"
              :target-id="registerTargetId"
              :edit-mode="registerEditMode"
              :initial-data="registerInitialData"
              @set-user="setUser"
              @back="page = Object.keys(citizenData).length ? 'user' : 'dashboard'"
            />
          </div>

          <div class="nav">
            <div
              class="nav-item"
              @click="page = 'dashboard'"
              :class="{ active: page === 'dashboard' }"
            >
              <DashboardIcon />
            </div>
            <div
              class="nav-item"
              @click="Object.keys(citizenData).length ? (page = 'user') : null"
              :class="{ active: page === 'user', deactive: !Object.keys(citizenData).length }"
            >
              <UserIcon />
            </div>
            <div
              class="nav-item"
              @click="page = 'database'"
              :class="{ active: page === 'database' }"
            >
              <DatabaseIcon />
            </div>
          </div>
        </template>
      </div>
    </main>
  </Transition>

  <DevicesMenu
    :show="devicesMenuShow"
    :devices="devicesMenuData"
    @close="onDevicesClose"
    @charge="onChargeDevice"
    @claim="onClaimDevice"
    @claimAll="onClaimAllDevices"
  />
</template>

<style scoped>
main {
  position: absolute;
  right: 4vw;
  bottom: 4vw;
  height: 60vh;
}

.loading {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
}

.loading .spinner {
  width: 20px;
  height: 20px;
  border-radius: 50%;
  border: 2px solid #6c6c6c;
  border-top-color: #69ffec;
  animation: spin 1s linear infinite;
}

.loading .loading-text {
  font-size: 10px;
  line-height: 100%;
  color: #ffffff87;
}

@keyframes spin {
  0% {
    transform: rotate(0deg);
  }
  100% {
    transform: rotate(360deg);
  }
}

.requested {
  bottom: -40%;
}

main .body {
  height: 100%;
  pointer-events: none;
}

main .screen {
  position: absolute;
  top: 39%;
  left: 50%;
  transform: translateX(-50%);
  width: 66%;
  height: 45%;
  padding: 7px;
  display: flex;
  gap: 10px;
  background: #151519;
  flex-direction: column;
}

.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;

  font-size: 10px;
  line-height: 100%;
  color: #ffffff87;
}

.status-icons {
  display: flex;
  align-items: center;
  gap: 5px;
}

.battery-text {
  font-size: 10px;
  font-weight: 500;
  margin-top: 1px;
}

.page-wrapper {
  width: 100%;
  flex: 1;
  overflow-y: auto;
  overflow-x: hidden;
}

.nav {
  display: flex;
  width: 100%;
}

.nav-item {
  flex: 1;
  background: rgba(108, 108, 108, 0.15);
  display: flex;
  align-items: center;
  justify-content: center;
  height: 30px;
  color: #6c6c6c;
  cursor: pointer;
}

.nav-item:first-child {
  border-radius: 5px 0px 0px 5px;
}

.nav-item:last-child {
  border-radius: 0px 5px 5px 0px;
}

.nav-item:hover {
  background: rgba(108, 108, 108, 0.25);
}

.nav-item.active {
  background: rgba(105, 255, 236, 0.15);
  color: #69ffec;
}

.nav-item.deactive {
  opacity: 0.5;
  cursor: not-allowed;
}

.finger-button {
  position: absolute;
  top: 8.8%;
  left: 50%;
  transform: translateX(-50%);
  width: 62px;
  height: 74px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.finger-button:hover {
  background: rgba(108, 108, 108, 0.1);
}

.scan-line {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 2px;
  background: #69ffec;
  box-shadow: 0 0 15px #69ffec;
  animation: scan 1.5s linear infinite;
  z-index: 5;
}

@keyframes scan {
  0% {
    top: 0%;
  }
  50% {
    top: 100%;
  }
  100% {
    top: 0%;
  }
}

.progress-bar {
  position: absolute;
  bottom: -23px;
  left: 50%;
  transform: translateX(-50%);
  width: 120%;
  height: 4px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: #69ffec;
  box-shadow: 0 0 10px #69ffec;
  transition: width 0.01s linear;
}

.slide-enter-active,
.slide-leave-active {
  transition:
    transform 0.4s ease-in-out,
    opacity 0.4s ease-in-out;
}

.slide-enter-from,
.slide-leave-to {
  transform: translateY(100vh);
  opacity: 0;
}
</style>
