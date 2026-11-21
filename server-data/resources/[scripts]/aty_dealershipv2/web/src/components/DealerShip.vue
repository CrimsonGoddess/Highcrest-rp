<script setup>
import SearchIcon from '@/assets/search.svg'
import CategoryIcon from '@/assets/category-icon.svg'
import ArrowIcon from '@/assets/arrow.svg'
import SpecsIcon from '@/assets/specs-icon.svg'
import ColorsIcon from '@/assets/color-icon.svg'

import SpeedIcon from '@/assets/speed-icon.svg'
import AccelerationIcon from '@/assets/acceleration-icon.svg'
import HandlingIcon from '@/assets/handling-icon.svg'
import BrakeIcon from '@/assets/braking-icon.svg'
import TractionIcon from '@/assets/traction-icon.svg'
import { fetchNui } from '@/utils'

import VehicleItem from './VehicleItem.vue'

let colors = [
  '#000000',
  '#ffffff',
  '#da1918',
  '#ffc91f',
  '#f27d20',
  '#a94744',
  '#66b81f',
  '#637ba7',
  '#d6e7f1',
  '#0b9cf1',
  '#282c4d',
  '#916532',
  '#752b19',
  '#fffff6',
  '#f2ad2e'
]

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { vehicles, selectedVehicle, locales } = storeToRefs(menuData)

import { computed, onMounted, ref } from 'vue'

let dropdown = ref(false)
let selectedCategory = ref('all')
let selectedCategoryLabel = ref('All')
let searchText = ref('')
let showAmount = ref(30)

let filteredVehicles = computed(() => {
  let vehiclesList = vehicles.value

  if (selectedCategory.value !== 'all') {
    vehiclesList = vehiclesList.filter((vehicle) => vehicle.category === selectedCategory.value)
  }

  if (searchText.value) {
    vehiclesList = vehiclesList.filter((vehicle) =>
      vehicle.label.toLowerCase().includes(searchText.value.toLowerCase())
    )
  }

  return vehiclesList
})

let renderedVehicles = computed(() => {
  return filteredVehicles.value.slice(0, showAmount.value)
})

import { watch } from 'vue'

watch([selectedCategory, searchText], () => {
  showAmount.value = 30
  const el = document.querySelector('.vehicles')
  if (el) el.scrollTop = 0
})

const handleScroll = (e) => {
  const { scrollTop, clientHeight, scrollHeight } = e.target
  if (scrollTop + clientHeight >= scrollHeight - 50) {
    if (showAmount.value < filteredVehicles.value.length) {
      showAmount.value += 30
    }
  }
}

onMounted(() => {
  const items = document.querySelectorAll('.item')
  items.forEach((item) => {
    item.addEventListener('click', () => {
      selectedCategory.value = item.dataset.category
      selectedCategoryLabel.value = item.innerText

      dropdown.value = false
    })
  })

  let box = document.getElementById('vehicle-box')
  let scrolling = false
  let targetSpeed = 0.0
  let currentSpeed = 0.0
  let moveX = 0
  let moveY = 0

  let targetZoom = 1.0
  let currentZoom = 1.0

  if (box) {
    box.addEventListener('mousedown', function () {
      scrolling = true
      targetSpeed = 0
    })

    box.addEventListener('mouseup', function () {
      scrolling = false
      targetSpeed = 0
    })

    box.addEventListener('mousemove', function (event) {
      if (scrolling) {
        targetSpeed = Math.sqrt(event.movementX ** 2 + event.movementY ** 2)
        moveX = event.movementX
        moveY = event.movementY
      }
    })

    box.addEventListener('wheel', function (event) {
      if (event.deltaY < 0) {
        targetZoom += 0.1
      } else if (event.deltaY > 0) {
        targetZoom -= 0.1
      }

      targetZoom = Math.max(0.5, Math.min(2.0, targetZoom))
    })

    box.addEventListener('mouseleave', function () {
      scrolling = false
      targetSpeed = 0
    })
  }

  function update() {
    const smoothing = 0.1
    const zoomSmoothing = 0.05

    currentSpeed += (targetSpeed - currentSpeed) * smoothing

    currentZoom += (targetZoom - currentZoom) * zoomSmoothing

    if (currentSpeed > 0.01) {
      fetchNui('scroll', {
        x: moveX,
        y: moveY,
        speed: currentSpeed
      })
    } else {
      currentSpeed = 0
    }

    if (Math.abs(currentZoom - targetZoom) > 0.001) {
      fetchNui('zoom', {
        zoom: currentZoom
      })
    }

    requestAnimationFrame(update)
  }

  update()
})

const hexToRgb = (hex) => {
  let r = 0,
    g = 0,
    b = 0

  // 3 digits
  if (hex.length === 4) {
    r = parseInt(hex[1] + hex[1], 16)
    g = parseInt(hex[2] + hex[2], 16)
    b = parseInt(hex[3] + hex[3], 16)
  }
  // 6 digits
  else if (hex.length === 7) {
    r = parseInt(hex[1] + hex[2], 16)
    g = parseInt(hex[3] + hex[4], 16)
    b = parseInt(hex[5] + hex[6], 16)
  }

  return { r, g, b }
}

const setColor = (color, type) => {
  let rgb = hexToRgb(color)

  if (selectedVehicle.value) {
    fetchNui('setColor', { rgb, type })
  }
}

const categories = computed(() => {
  const existingCategories = new Set()
  vehicles.value.forEach((vehicle) => {
    existingCategories.add(vehicle.category)
  })
  return Array.from(existingCategories).map((category) => ({
    label: category.charAt(0).toUpperCase() + category.slice(1),
    value: category
  }))
})

const primaryColorInput = ref(null)
const secondaryColorInput = ref(null)

const openColorPicker = (type) => {
  if (type === 'primary') {
    primaryColorInput.value?.click()
  } else {
    secondaryColorInput.value?.click()
  }
}

const handleCustomColor = (event, type) => {
  setColor(event.target.value, type)
}

const finalPrice = computed(() => {
  const data = menuData.getIsVehicleDiscountedAndPrice(selectedVehicle.value)
  return data.hasDiscount ? data.discountedPrice : data.originalPrice
})

const formatCurrency = (amount) => {
  return amount.toLocaleString('en-US', { style: 'currency', currency: 'USD' })
}

const initiatePurchase = () => {
  if (!selectedVehicle.value) return

  menuData.setPopup({
    active: true,
    type: 'purchase',
    title: locales.value?.purchase || 'Purchase',
    description: `You are about to purchase ${selectedVehicle.value.label || selectedVehicle.value.model} for ${formatCurrency(finalPrice.value)}.`,
    vehicle: selectedVehicle.value,
    price: finalPrice.value,
    button: {
      label: locales.value?.confirm_purchase || 'Confirm',
      action: async (payload) => {
        let method = payload.paymentMethod
        let months = 0

        if (payload.isInstallment) {
          method = 'finance'
          months = payload.installmentDuration
        }

        let resp = await fetchNui('purchaseVehicle', {
          model: selectedVehicle.value,
          method: method,
          months: months,
          coupon: payload.coupon || null
        })

        if (resp) {
          menuData.closePopup()
        }
      }
    }
  })
}

const testDrive = async () => {
  if (selectedVehicle.value) {
    let loadingTimeout = setTimeout(() => {
      menuData.loading = true
    }, menuData.loaderDelay || 100)

    menuData.setHide(true)
    await fetchNui('testDriveVehicle', selectedVehicle.value)

    clearTimeout(loadingTimeout)
    menuData.loading = false
  }
}
</script>

<template>
  <div class="dealership">
    <div class="vehicle-box" id="vehicle-box"></div>

    <div class="vehicles-section">
      <div class="title-wrapper">
        <div class="title">
          <span>{{ locales.car }}</span>
          <span>{{ locales.dealership }}</span>
        </div>
        <div class="subtitle">
          {{ locales.welcome }}
        </div>
      </div>

      <div class="search-wrapper">
        <div class="search-box">
          <div class="icon"><img :src="SearchIcon" alt="Search Icon" /></div>
          <input type="text" :placeholder="locales.search_vehicle" v-model="searchText" />
        </div>

        <div class="categories-box" :class="{ active: dropdown }" @click="dropdown = !dropdown">
          <div class="icon"><img :src="CategoryIcon" alt="Category Icon" /></div>
          <div class="text">{{ selectedCategoryLabel }}</div>
          <div class="dropdown-box">
            <img :src="ArrowIcon" alt="Arrow Icon" />
          </div>

          <div class="items" v-show="dropdown">
            <div class="item" data-category="all">{{ locales.all }}</div>
            <div
              class="item"
              v-for="category in categories"
              :key="category.value"
              :data-category="category.value"
            >
              {{ category.label }}
            </div>
          </div>
        </div>
      </div>

      <div class="vehicles" @scroll="handleScroll">
        <template v-for="value in renderedVehicles" :key="value.name">
          <VehicleItem
            v-if="value.stock > 0"
            :vehicle="value"
            :selected="(selectedVehicle?.model && value.model === selectedVehicle.model) || false"
            @click="menuData.selectVehicle(value)"
          />
        </template>
      </div>
    </div>

    <div class="specs-section">
      <div class="close-wrapper">
        <div class="label">{{ locales.exit }}</div>
        <div class="button">ESC</div>
      </div>

      <div class="specs-wrapper">
        <div class="title-item">
          <div class="icon"><img :src="SpecsIcon" alt="Specs Icon" /></div>
          <div class="text">{{ locales.technical_specifications }}</div>
        </div>

        <div class="spec-items">
          <div class="spec-item">
            <div class="spec-title-wrapper">
              <div class="spec-title">
                <div class="spec-icon"><img :src="SpeedIcon" alt="Speed Icon" /></div>
                <div class="spec-label">{{ locales.max_speed }}</div>
              </div>

              <div class="spec-value">{{ (selectedVehicle?.speed * 3.6).toFixed(0) }} KMH</div>
            </div>

            <div class="bars-wrapper">
              <div
                class="bar"
                v-for="n in 7"
                :key="n"
                :class="{ active: n <= (selectedVehicle?.speed / 100) * 7 }"
              ></div>
            </div>
          </div>

          <div class="spec-item">
            <div class="spec-title-wrapper">
              <div class="spec-title">
                <div class="spec-icon"><img :src="AccelerationIcon" alt="Acceleration Icon" /></div>
                <div class="spec-label">{{ locales.acceleration }}</div>
              </div>

              <div class="spec-value">{{ selectedVehicle?.acceleration.toFixed(0) }}</div>
            </div>

            <div class="bars-wrapper">
              <div
                class="bar"
                v-for="n in 7"
                :key="n"
                :class="{ active: n <= (selectedVehicle?.acceleration / 100) * 7 }"
              ></div>
            </div>
          </div>

          <div class="spec-item">
            <div class="spec-title-wrapper">
              <div class="spec-title">
                <div class="spec-icon"><img :src="HandlingIcon" alt="Handling Icon" /></div>
                <div class="spec-label">{{ locales.handling }}</div>
              </div>

              <div class="spec-value">{{ selectedVehicle?.handling.toFixed(0) }}</div>
            </div>

            <div class="bars-wrapper">
              <div
                class="bar"
                v-for="n in 7"
                :key="n"
                :class="{ active: n <= (selectedVehicle?.handling / 100) * 7 }"
              ></div>
            </div>
          </div>

          <div class="spec-item">
            <div class="spec-title-wrapper">
              <div class="spec-title">
                <div class="spec-icon"><img :src="BrakeIcon" alt="Braking Icon" /></div>
                <div class="spec-label">{{ locales.braking }}</div>
              </div>

              <div class="spec-value">{{ selectedVehicle?.braking.toFixed(0) }}</div>
            </div>

            <div class="bars-wrapper">
              <div
                class="bar"
                v-for="n in 7"
                :key="n"
                :class="{ active: n <= (selectedVehicle?.braking / 100) * 7 }"
              ></div>
            </div>
          </div>

          <div class="spec-item">
            <div class="spec-title-wrapper">
              <div class="spec-title">
                <div class="spec-icon"><img :src="TractionIcon" alt="Traction Icon" /></div>
                <div class="spec-label">{{ locales.traction }}</div>
              </div>

              <div class="spec-value">{{ selectedVehicle?.traction.toFixed(0) }}</div>
            </div>

            <div class="bars-wrapper">
              <div
                class="bar"
                v-for="n in 7"
                :key="n"
                :class="{ active: n <= (selectedVehicle?.traction / 100) * 7 }"
              ></div>
            </div>
          </div>
        </div>
      </div>

      <div class="colors-wrapper">
        <div class="title-item">
          <div class="icon"><img :src="ColorsIcon" alt="Color Icon" /></div>
          <div class="text">{{ locales.choose_color }}</div>
        </div>

        <span>{{ locales.primary }}</span>

        <div class="colors-wrapper">
          <div
            class="color"
            v-for="color in colors"
            :key="color"
            :style="{ backgroundColor: color }"
            @click="setColor(color, 'primary')"
          ></div>
          <div class="color color-picker" @click="openColorPicker('primary')">
            <img :src="ColorsIcon" alt="Picker" />
            <input
              type="color"
              ref="primaryColorInput"
              class="hidden-input"
              @input="handleCustomColor($event, 'primary')"
            />
          </div>
        </div>

        <span>{{ locales.secondary }}</span>

        <div class="colors-wrapper">
          <div
            class="color"
            v-for="color in colors"
            :key="color"
            :style="{ backgroundColor: color }"
            @click="setColor(color, 'secondary')"
          ></div>
          <div class="color color-picker" @click="openColorPicker('secondary')">
            <img :src="ColorsIcon" alt="Picker" />
            <input
              type="color"
              ref="secondaryColorInput"
              class="hidden-input"
              @input="handleCustomColor($event, 'secondary')"
            />
          </div>
        </div>
      </div>

      <div class="price-wrapper">
        <div class="price-box-wrapper">
          <div class="title">{{ locales.total_price || 'Total Price' }}</div>
          <div class="price-box">
            {{ formatCurrency(finalPrice) }}
          </div>
        </div>

        <div class="buttons-wrapper">
          <div class="btn" @click="testDrive()">{{ locales.test_drive }}</div>
          <div class="btn" @click="initiatePurchase()">{{ locales.purchase }}</div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.dealership {
  width: 100vw;
  height: 100vh;
  overflow: hidden;
  background: radial-gradient(
    50% 83.66% at 50% 50%,
    rgba(14, 17, 23, 0) 20%,
    rgba(14, 17, 23, 0.9) 100%
  );
  display: flex;
  justify-content: space-between;
}

.vehicles-section {
  width: 24.8vw;
  height: 100%;
  padding: 50px;
  padding-right: 0;
  display: flex;
  flex-direction: column;
  gap: 2vh;
}

.title {
  display: flex;
  align-items: center;
  gap: 0.2vw;
}

.title span:first-child {
  font-family: 'Poppins';
  font-weight: 700;
  font-size: 1.5rem;
  background: linear-gradient(
    106.13deg,
    var(--button-secondary-start) 5.82%,
    var(--button-secondary-end) 117.57%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  -webkit-text-fill-color: transparent;
  text-shadow: 0px 18px 80px rgba(255, 255, 255, 0.6);
}

.title span:last-child {
  font-family: 'Christopher';
  font-weight: 500;
  font-size: 4rem;
  background: linear-gradient(
    94.32deg,
    var(--button-primary-start) 4.17%,
    var(--button-primary-end) 129.78%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  -webkit-text-fill-color: transparent;
  text-shadow: 0px 18px 80px var(--primary-color-06);
}

.subtitle {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.5);
  width: 75%;
}

.search-wrapper {
  display: flex;
  gap: 0.5vw;
  z-index: 999;
  position: relative;
}

.search-box {
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.06);
  border-radius: 2px;
  padding: 0.6rem 0.8rem;
  gap: 0.4vw;
  width: calc(63% - 0.5vw);
}

.search-box .icon {
  display: flex;
}

.search-box .icon img {
  width: 1rem;
  height: 1rem;
}

.search-box input {
  background: transparent;
  border: none;
  outline: none;
  color: white;
  font-size: 0.9rem;
  font-family: 'Poppins';
  line-height: 100%;
}

.categories-box {
  background: rgba(255, 255, 255, 0.06);
  border-radius: 2px;
  width: 37%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0.6rem 0.8rem;
  padding-right: 0.6rem;
  position: relative;
  cursor: pointer;
}

.categories-box:hover {
  background: rgba(255, 255, 255, 0.1);
}

.categories-box.active {
  background: var(--background-secondary);
  border-radius: 2px 2px 0 0;
}

.categories-box.active .dropdown-box img {
  scale: -1;
}

.categories-box .items {
  position: absolute;
  left: 0;
  top: 100%;
  background: var(--background-secondary);
  border-radius: 0 0 2px 2px;
  padding: 0.7rem;
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.categories-box .items .item {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: var(--text-primary);
  border: 0.5px solid rgba(255, 255, 255, 0.2);
  border-radius: 5px;
  padding: 0.4rem 0.5rem;
  text-align: center;
  cursor: pointer;
}

.categories-box .items .item:hover {
  background: rgba(255, 255, 255, 0.05);
}

.categories-box .text {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.3);
}

.categories-box .icon {
  display: flex;
}

.categories-box .icon img {
  width: 1rem;
  height: 1rem;
}

.categories-box .dropdown-box {
  display: flex;
  width: 1.2rem;
  height: 1.2rem;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  cursor: pointer;
}

.categories-box .dropdown-box:hover {
  background: rgba(255, 255, 255, 0.2);
}

.categories-box .dropdown-box img {
  width: 0.5vw;
  height: auto;
}

.vehicles {
  width: 100%;
  height: fit-content;
  overflow-y: scroll;
  overflow-x: hidden;
  display: flex;
  flex-direction: column;
  gap: 0.7rem;
}

.vehicles::-webkit-scrollbar {
  width: 0;
}

.specs-section {
  width: 18.2vw;
  height: 100%;
  padding: 50px;
  padding-left: 0;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
}

.close-wrapper {
  width: 100%;
  display: flex;
  justify-content: flex-end;
  align-items: center;
  gap: 0.7rem;
  font-family: 'Poppins';
  font-size: 0.8rem;
  text-align: right;
  color: rgba(255, 255, 255, 0.5);
}

.close-wrapper .button {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.8rem;
  color: var(--text-primary);
  background: rgba(255, 255, 255, 0.1);
  border-radius: 5px;
  padding: 0.3rem 0.6rem;
}

.specs-section .title-item {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 1rem;
  text-align: center;
  color: var(--text-primary);
  gap: 0.3rem;
  background: radial-gradient(
      44.5% 86.97% at 26.5% 100%,
      rgba(255, 255, 255, 0.1) 0%,
      rgba(255, 255, 255, 0) 100%
    ),
    radial-gradient(
      51.17% 100% at 77.33% 0%,
      rgba(255, 255, 255, 0.1) 0%,
      rgba(255, 255, 255, 0) 100%
    ),
    rgba(255, 255, 255, 0.06);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  padding: 0.75rem;
}

.specs-wrapper {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-direction: column;
}

.specs-section .title-item .icon {
  width: 0.8rem;
  height: 0.8rem;
  display: flex;
}

.specs-section .title-item .icon img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.spec-items {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  width: 100%;
}

.spec-item {
  background: rgba(255, 255, 255, 0.06);
  border-radius: 2px;
  padding: 1rem;
}

.spec-title-wrapper {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 0.5rem;
}

.spec-title {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: var(--text-primary);
}

.spec-title .spec-icon {
  display: flex;
  height: 1.1rem;
  width: 1.1rem;
}

.spec-icon img {
  height: 100%;
  width: 100%;
  object-fit: contain;
  /* Filter to make SVG icons match primary color */
  /* This creates a turkuaz/primary color effect on the SVG */
  filter: brightness(0) saturate(100%) invert(75%) sepia(65%) saturate(1803%) hue-rotate(135deg)
    brightness(101%) contrast(101%);
}

.spec-value {
  font-family: 'Poppins';
  font-weight: 600;
  font-size: 0.9rem;
  text-align: right;
  color: var(--text-primary);
}

.bars-wrapper {
  display: flex;
  gap: 0.3rem;
  height: 4px;
  width: 100%;
}

.bar {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  height: 4px;
  width: calc(100% / 7);
}

.bar.active {
  background: var(--primary-color);
  box-shadow: 0px 2px 11.8px var(--primary-color-03);
}

.colors-wrapper {
  width: 100%;
  height: fit-content;
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}

.colors-wrapper span {
  color: rgba(255, 255, 255, 1);
  font-family: 'Poppins';
  font-size: 0.8rem;
  margin-top: 0.2rem;
}

.color {
  width: calc(100% / 8 - 0.5rem);
  border-radius: 50%;
  aspect-ratio: 1 / 1;
  cursor: pointer;
  opacity: 0.7;
  transition: all 0.1s ease;
}

.color:hover {
  opacity: 1;
}

.color:active {
  transform: scale(0.95);
}

.color-picker {
  background: rgba(255, 255, 255, 0.1);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0.2rem;
}

.color-picker img {
  width: 60%;
  height: 60%;
  opacity: 0.5;
}

.hidden-input {
  position: absolute;
  opacity: 0;
  pointer-events: none;
  width: 0;
  height: 0;
}

.price-wrapper {
  display: flex;
  align-items: center;
  flex-direction: column;
  width: 100%;
  gap: 0.5rem;
}

.price-wrapper .price-box-wrapper {
  background: rgba(255, 255, 255, 0.06);
  border-radius: 2px;
  width: 100%;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 13px;
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 1rem;
  color: var(--text-primary);
}

.price-box {
  background: var(--primary-color-01);
  border-radius: 5px;
  font-family: 'Poppins';
  font-style: normal;
  font-size: 1rem;
  color: var(--primary-color);
  padding: 0.4rem 0.8rem;
}

.buttons-wrapper {
  display: flex;
  gap: 0.5rem;
  width: 100%;
}

.btn {
  width: 100%;
  text-align: center;
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 1rem;
  color: var(--text-primary);
  padding: 0.8rem;
  border-radius: 2px;
  cursor: pointer;
}

.btn:first-child {
  background: radial-gradient(
    101.35% 122% at 50.34% 0%,
    var(--primary-color-02) 0%,
    var(--primary-dark-color-02) 100%
  );
}

.btn:nth-child(2) {
  background: radial-gradient(
      70.67% 100% at 50.34% 0%,
      rgba(237, 158, 112, 0.2) 0%,
      rgba(135, 90, 64, 0.2) 100%
    )
    /* warning: gradient uses a rotation that is not supported by CSS and may not behave as expected */;
}

.btn:last-child {
  background: radial-gradient(
    50% 100% at 50% 0%,
    rgba(141, 236, 116, 0.2) 0%,
    rgba(80, 134, 66, 0.2) 100%
  );
  width: 100%;
}

.btn:first-child:hover {
  background: radial-gradient(
    101.35% 122% at 50.34% 0%,
    var(--primary-color-03) 0%,
    var(--primary-dark-color-03) 100%
  );
}

.btn:nth-child(2):hover {
  background: radial-gradient(
      70.67% 100% at 50.34% 0%,
      rgba(237, 158, 112, 0.3) 0%,
      rgba(135, 90, 64, 0.3) 100%
    )
    /* warning: gradient uses a rotation that is not supported by CSS and may not behave as expected */;
}

.btn:last-child:hover {
  background: radial-gradient(
    50% 100% at 50% 0%,
    rgba(141, 236, 116, 0.3) 0%,
    rgba(80, 134, 66, 0.3) 100%
  );
}

.vehicle-box {
  position: absolute;
  z-index: 999;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 30vw;
  height: 30vw;
}
</style>
