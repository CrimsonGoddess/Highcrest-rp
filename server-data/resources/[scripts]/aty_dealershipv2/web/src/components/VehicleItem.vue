<script setup>
import { computed, reactive, onMounted, watch } from 'vue'

import { useMenuData } from '@/stores/data'
const menuData = useMenuData()

let props = defineProps({
  vehicle: {
    type: Object,
    required: true
  },
  selected: {
    type: Boolean,
    required: true
  }
})

const discountData = computed(() => {
  return menuData.getIsVehicleDiscountedAndPrice(props.vehicle)
})

const formatCurrency = (amount) => {
  return amount.toLocaleString('en-US', { style: 'currency', currency: 'USD' })
}

const imageUrls = reactive({
  remote: computed(() => `https://docs.fivem.net/vehicles/${props.vehicle.model}.webp`),
  fallback: computed(() => `${props.vehicle.model}.png`),
  current: computed(() => `https://docs.fivem.net/vehicles/${props.vehicle.model}.webp`),
  error: './error.png'
})

const validImage = reactive({
  current: null,
  fallback: null
})

async function imageExists(url) {
  return new Promise((resolve) => {
    const img = new Image()
    img.onload = () => resolve(true)
    img.onerror = () => resolve(false)
    img.crossOrigin = 'anonymous'
    img.src = url
  })
}

async function validateImages() {
  validImage.current = await imageExists(imageUrls.current)
  if (!validImage.current) {
    validImage.fallback = await imageExists(imageUrls.fallback)
  }
}

onMounted(() => {
  validateImages()
})

watch(
  () => imageUrls.current,
  () => {
    validateImages()
  }
)
</script>

<template>
  <div class="vehicle-item" :class="{ selected: selected }">
    <div class="title-wrapper">
      <div class="subtitle">{{ vehicle.category }}</div>
      <div class="title">
        {{ vehicle.label }}
      </div>
    </div>

    <div class="arrows" v-if="selected">
      <svg
        width="16"
        height="16"
        viewBox="0 0 16 16"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        <path
          d="M0 0H14C15.1046 0 16 0.895431 16 2V16L0 0Z"
          fill="var(--primary-color)"
          fill-opacity="1"
        />
      </svg>

      <svg
        width="16"
        height="16"
        viewBox="0 0 16 16"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        <path
          d="M0 0H14C15.1046 0 16 0.895431 16 2V16L0 0Z"
          fill="var(--primary-color)"
          fill-opacity="1"
        />
      </svg>
    </div>

    <div class="arrows" v-else>
      <svg
        width="16"
        height="16"
        viewBox="0 0 16 16"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        <path d="M0 0H14C15.1046 0 16 0.895431 16 2V16L0 0Z" fill="white" fill-opacity="0.1" />
      </svg>

      <svg
        width="16"
        height="16"
        viewBox="0 0 16 16"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        <path d="M0 0H14C15.1046 0 16 0.895431 16 2V16L0 0Z" fill="white" fill-opacity="0.1" />
      </svg>
    </div>

    <div class="image">
      <template v-if="validImage.current">
        <img :src="imageUrls.current" loading="lazy" />
      </template>
      <template v-else-if="validImage.fallback">
        <img :src="imageUrls.fallback" loading="lazy" />
      </template>
      <template v-else>
        <img :src="imageUrls.error" loading="lazy" />
      </template>
    </div>

    <div class="price-container">
      <div v-if="discountData.hasDiscount" class="original-price">
        {{ formatCurrency(discountData.originalPrice) }}
      </div>
      <div class="price" :class="{ discounted: discountData.hasDiscount }">
        {{ formatCurrency(discountData.discountedPrice) }}
      </div>
    </div>
  </div>
</template>

<style scoped>
.vehicle-item {
  width: 100%;
  background: rgba(255, 255, 255, 0.06);
  border-radius: 2px;
  position: relative;
  display: flex;
  justify-content: space-between;
  padding: 1.2rem;
  cursor: pointer;
  border: 1px solid transparent;
  transition: all 0.1s ease;
}

.vehicle-item:hover {
  background: rgba(255, 255, 255, 0.1);
}

.subtitle {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.5);
  text-transform: capitalize;
}

.title {
  font-family: 'Poppins';
  font-size: 1rem;
  font-weight: 600;
  color: var(--text-primary);
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.image {
  width: 44%;
  height: 10vh;
  display: flex;
  align-items: center;
}

.image img {
  width: 100%;
  height: auto;
  object-fit: contain;
}

.price-container {
  position: absolute;
  left: 0;
  bottom: 0;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  background: var(--primary-color-01);
  border-radius: 0px 20px 0px 0px;
  padding: 0.3rem 1rem;
}

.original-price {
  font-family: 'Poppins';
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.3);
  text-decoration: line-through;
  margin-bottom: -0.2rem;
}

.price {
  font-family: 'Poppins';
  font-size: 1.1rem;
  color: var(--primary-color);
}

.arrows {
  position: absolute;
  right: 0.5rem;
  top: 0.5rem;
  height: calc(100% - 1rem);
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  transition: padding 0.2s ease;
}

.arrows svg:last-child {
  transform: rotate(90deg);
}

.vehicle-item:hover .arrows {
  padding: 0.3rem;
}

.vehicle-item.selected {
  background: radial-gradient(
      86.5% 180.86% at 50% 100%,
      var(--primary-color-016) 0%,
      rgba(105, 255, 236, 0) 100%
    ),
    rgba(255, 255, 255, 0.06);
  border: 1px solid var(--primary-color);
  border-radius: 2px;
}

.vehicle-item:active {
  transform: scale(0.98);
}
</style>
