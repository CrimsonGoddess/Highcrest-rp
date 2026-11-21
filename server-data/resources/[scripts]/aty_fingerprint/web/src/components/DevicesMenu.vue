<script setup>
import { computed } from 'vue'

const props = defineProps({
  show: Boolean,
  devices: {
    type: Object,
    default: () => ({ inventory: [], charging: [] }),
  },
})

const emit = defineEmits(['close', 'charge', 'claim', 'claimAll'])

const paddedInventory = computed(() => {
  const inv = [...props.devices.inventory]
  const padded = []

  const slotMap = {}
  inv.forEach((d) => {
    slotMap[d.slot] = d
  })

  for (let i = 0; i < inv.length; i++) {
    padded.push(inv[i])
  }

  while (padded.length < 8) {
    padded.push(null)
  }
  return padded
})

const paddedCharging = computed(() => {
  const chg = [...props.devices.charging]
  const totalSlots = Math.max(4, Math.ceil(chg.length / 4) * 4)
  const padded = []
  for (let i = 0; i < chg.length; i++) {
    padded.push(chg[i])
  }
  while (padded.length < totalSlots || padded.length < 4) {
    padded.push(null)
  }
  return padded
})

function onImgError(e) {
  e.target.style.display = 'none'
  e.target.nextElementSibling.style.display = 'block'
}

function handleCharge(item) {
  if (item) {
    emit('charge', item.slot)
  }
}

function handleClaim(item) {
  if (item) {
    emit('claim', item.id)
  }
}

function handleClaimAll() {
  if (props.devices.charging.length > 0) {
    emit('claimAll')
  }
}
</script>

<template>
  <Transition name="fade-scale">
    <div class="devices-menu-overlay" v-if="show" @click.self="emit('close')">
      <div class="devices-menu">
        <div class="menu-header">
          <div class="menu-title">Charging Station</div>
          <button class="close-btn" @click="emit('close')">
            <i class="fas fa-times"></i>
          </button>
        </div>

        <div class="menu-body">
          <div class="section">
            <div class="section-title">Your Devices</div>
            <div class="grid">
              <div
                v-for="(item, index) in paddedInventory"
                :key="'inv-' + index"
                class="device-card"
                :class="{ empty: !item, interactable: item }"
                @click="handleCharge(item)"
              >
                <template v-if="item">
                  <div class="badge battery-badge">{{ Math.floor(item.battery) }}%</div>
                  <div class="device-img-container">
                    <img src="/body.png" alt="Device" @error="onImgError" />
                    <i class="fas fa-tablet-alt fallback-icon" style="display: none"></i>
                  </div>
                  <div class="card-label">Slot {{ item.slot }}</div>
                </template>
              </div>
            </div>
          </div>

          <div class="section mt-3">
            <div class="section-title">Charging Devices</div>
            <div class="grid">
              <div
                v-for="(item, index) in paddedCharging"
                :key="'chg-' + index"
                class="device-card"
                :class="{ empty: !item, interactable: item }"
                @click="handleClaim(item)"
              >
                <template v-if="item">
                  <div class="badge icon-badge">
                    <svg
                      width="13"
                      height="10"
                      viewBox="0 0 13 10"
                      fill="none"
                      xmlns="http://www.w3.org/2000/svg"
                    >
                      <path
                        fill-rule="evenodd"
                        clip-rule="evenodd"
                        d="M0 5C0 2.64313 -7.7486e-08 1.46437 0.7618 0.7325C1.5236 0.000624955 2.74885 0 5.2 0H6.175C8.62615 0 9.85205 -7.45058e-08 10.6132 0.7325C11.2268 1.32187 11.3457 2.2 11.3691 3.75H11.7C12.3129 3.75 12.6191 3.75 12.8096 3.93313C13 4.11625 13 4.41062 13 5C13 5.58938 13 5.88375 12.8096 6.06687C12.6191 6.25 12.3129 6.25 11.7 6.25H11.3691C11.3457 7.8 11.2261 8.67812 10.6132 9.2675C9.85205 10 8.62615 10 6.175 10H5.2C2.74885 10 1.52295 10 0.7618 9.2675C0.000649953 8.535 0 7.35687 0 5ZM6.487 2.765C6.58626 2.84459 6.6486 2.95882 6.6603 3.08258C6.672 3.20634 6.63211 3.32951 6.5494 3.425L5.59065 4.53125H6.825C6.91763 4.53128 7.00834 4.55669 7.08649 4.6045C7.16465 4.65231 7.22702 4.72054 7.26631 4.80121C7.30559 4.88187 7.32016 4.97162 7.30831 5.05996C7.29646 5.1483 7.25868 5.23156 7.1994 5.3L5.5744 7.175C5.4906 7.2671 5.37267 7.32404 5.2458 7.33366C5.11892 7.34327 4.99317 7.3048 4.8954 7.22646C4.79763 7.14812 4.7356 7.03612 4.72256 6.9144C4.70951 6.79267 4.7465 6.67086 4.8256 6.575L5.78435 5.46875H4.55C4.45737 5.46872 4.36666 5.44331 4.28851 5.3955C4.21035 5.34769 4.14798 5.27946 4.10869 5.19879C4.06941 5.11813 4.05484 5.02838 4.06669 4.94004C4.07854 4.8517 4.11632 4.76844 4.1756 4.7L5.8006 2.825C5.88337 2.72955 6.00217 2.66962 6.13088 2.65837C6.2596 2.64711 6.38769 2.68547 6.487 2.765Z"
                        fill="white"
                        fill-opacity="0.35"
                      />
                    </svg>
                  </div>
                  <div class="device-img-container">
                    <img src="/body.png" alt="Device" @error="onImgError" />
                  </div>
                  <div class="card-label">{{ Math.floor(item.currentBattery) }}%</div>
                </template>
              </div>
            </div>
          </div>
        </div>

        <div class="menu-footer">
          <button class="take-all-btn" @click="handleClaimAll">Take All</button>
        </div>
      </div>
    </div>
  </Transition>
</template>

<style scoped>
.devices-menu-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100vw;
  height: 100vh;
  z-index: 100;
  display: flex;
  align-items: center;
  justify-content: center;
}

.devices-menu {
  width: 500px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  background: #151519;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 24px;
}

.menu-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.menu-title {
  font-weight: 500;
  font-size: 16px;
  color: #ffffff;
}

.close-btn {
  background: rgba(255, 255, 255, 0.05);
  border: none;
  color: #adb5bd;
  width: 32px;
  height: 32px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s ease;
}

.close-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  color: white;
}

.menu-body {
  display: flex;
  flex-direction: column;
}

.section {
  display: flex;
  flex-direction: column;
}

.mt-3 {
  margin-top: 24px;
}

.section-title {
  font-weight: 500;
  font-size: 14px;
  color: rgba(255, 255, 255, 0.75);
  margin-bottom: 4px;
}

.grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
}

.device-card {
  background: rgba(255, 255, 255, 0.02);
  border: 1px solid rgba(255, 255, 255, 0.02);
  border-radius: 10px;
  aspect-ratio: 1;
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  transition: all 0.2s ease;
}

.device-card.interactable {
  cursor: pointer;
}

.device-card.interactable:hover {
  background-color: #23252a;
  border-color: rgba(255, 255, 255, 0.1);
}

.device-card.empty {
  background-color: #1a1a1e;
}

.badge {
  position: absolute;
  top: 5px;
  right: 5px;
  font-size: 13px;
  font-weight: 600;
  color: #8c8c8c;
}

.icon-badge {
  color: #cbd5e1;
  width: 24px;
  height: 24px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
}

.device-img-container {
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 10px 0;
}

.device-img-container img {
  height: 100%;
  object-fit: contain;
}

.fallback-icon {
  font-size: 40px;
  color: #4b5563;
}

.card-label {
  font-size: 12px;
  font-weight: 500;
  color: rgba(255, 255, 255, 0.75);
  width: 100%;
  text-align: center;
  background: rgba(255, 255, 255, 0.02);
  padding: 2px 0;
  margin-top: auto;
}

.menu-footer {
  margin-top: 30px;
}

.take-all-btn {
  width: 100%;
  background: rgba(105, 255, 236, 0.15);
  color: #69ffec;
  border: none;
  border-radius: 8px;
  padding: 14px 0;
  font-size: 16px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.take-all-btn:hover {
  background: rgba(105, 255, 236, 0.2);
}

.fade-scale-enter-active,
.fade-scale-leave-active {
  transition:
    opacity 0.2s ease,
    transform 0.2s ease;
}

.fade-scale-enter-from,
.fade-scale-leave-to {
  opacity: 0;
  transform: scale(0.95);
}
</style>
