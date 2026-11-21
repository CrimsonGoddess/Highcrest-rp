<script setup>
import { fetchNui } from '@/utils'

defineProps({
  weedDna: {
    type: String,
    required: true
  },
  weedName: {
    type: String,
    required: true
  },
  weedHealth: {
    type: Number,
    required: true
  },
  weedWater: {
    type: Number,
    required: true
  },
  weedFertilizer: {
    type: Number,
    required: true
  },
  weedGrowth: {
    type: Number,
    required: true
  },
  weedQuality: {
    type: Number,
    required: true
  },
  weedStage: {
    type: Number,
    required: true
  },
  isUnknown: {
    type: Boolean,
    default: false
  },
  isCop: {
    type: Boolean,
    default: false
  },
  speedMultiplier: {
    type: Number,
    default: 1
  }
})
</script>

<template>
  <div class="card">
    <div class="card-header">
      <div class="header-icon">
        <svg
          width="16"
          height="20"
          viewBox="0 0 16 20"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path
            d="M7.5 20V15.35C7 16.13 6 17.09 4.03 17.81C4.03 17.81 4.53 16.1 5.94 14.95C4.64 15.23 2.68 15.19 0 14C0 14 2.47 12.59 5.28 12.97C3.69 12 1.7 10.08 0.17 6.11C0.17 6.11 4.67 7.34 6.91 11.14C4.88 6.24 8 0 8 0C10.43 5.47 9.91 9.1 9.12 11.1C11.37 7.33 15.83 6.11 15.83 6.11C14.3 10.08 12.31 12 10.72 12.97C13.53 12.59 16 14 16 14C13.32 15.19 11.36 15.23 10.06 14.95C11.47 16.1 11.97 17.81 11.97 17.81C10 17.09 9 16.13 8.5 15.35V20H7.5Z"
            fill="white"
          />
        </svg>
      </div>

      <div class="header-title">
        <div class="title">{{ isUnknown ? 'Unknown Weed' : weedName }}</div>
        <div class="subtitle">{{ isUnknown ? 'Unknown DNA' : 'DNA (' + weedDna + ')' }}</div>
      </div>
    </div>

    <div class="card-description" v-if="!isUnknown">
      Weeds quality will drop if you don’t water or fertilize it regularly.
    </div>

    <div class="card-description" v-else>
      This is a weed owned by an unknown citizen. What do you want to do with it?
    </div>

    <div class="card-content">
      <div class="weed-progress-wrapper" v-if="!isUnknown">
        <div class="progress-title-wrapper">
          <div class="title">Health</div>
          <div class="value">{{ Math.round(weedHealth) }}%</div>
        </div>

        <div class="progress-bar">
          <div class="progress" :style="{ width: Math.round(weedHealth) + '%' }"></div>
        </div>
      </div>

      <div class="weed-progress-wrapper" v-if="!isUnknown">
        <div class="progress-title-wrapper">
          <div class="title">Water</div>
          <div class="value">{{ Math.round(weedWater) }}%</div>
        </div>

        <div class="progress-bar">
          <div class="progress" :style="{ width: Math.round(weedWater) + '%' }"></div>
        </div>
      </div>

      <div class="weed-progress-wrapper" v-if="!isUnknown">
        <div class="progress-title-wrapper">
          <div class="title">Fertilizer</div>
          <div class="value">{{ Math.round(weedFertilizer) }}%</div>
        </div>

        <div class="progress-bar">
          <div class="progress" :style="{ width: Math.round(weedFertilizer) + '%' }"></div>
        </div>
      </div>

      <div class="weed-progress-wrapper">
        <div class="progress-title-wrapper">
          <div class="title">Growth</div>
          <div class="value">{{ Math.round(weedGrowth) }}% ({{ speedMultiplier }}x)</div>
        </div>

        <div class="progress-bar">
          <div class="progress" :style="{ width: Math.round(weedGrowth) + '%' }"></div>
        </div>
      </div>

      <div class="weed-progress-wrapper" v-if="!isUnknown">
        <div class="progress-title-wrapper">
          <div class="title">Quality</div>
          <div class="value">{{ Math.round(weedQuality) }}%</div>
        </div>
        <div class="progress-bar">
          <div class="progress" :style="{ width: Math.round(weedQuality) + '%' }"></div>
        </div>
      </div>
    </div>

    <div class="buttons-wrapper">
      <template v-if="weedStage == 5 && !isUnknown">
        <div class="button" @click="fetchNui('harvestWeed')">Harvest</div>
      </template>
      <template v-else-if="isUnknown">
        <div class="button secondary" v-if="weedStage == 5" @click="fetchNui('harvestWeed')">
          Steal
        </div>
        <div class="button" v-if="isCop" @click="fetchNui('identify')">Identify</div>
      </template>
    </div>
  </div>
</template>

<style scoped>
.weed-progress-wrapper {
  width: 100%;
}

.progress-title-wrapper {
  display: flex;
  justify-content: space-between;
  font-family: 'Montserrat';
  font-weight: 500;
  font-size: 12px;
  color: #ffffff;
  margin-bottom: 4px;
}

.progress-title-wrapper .value {
  opacity: 0.5;
}

.progress-bar {
  width: 100%;
  height: 6px;
  background-color: rgba(255, 255, 255, 0.05);
  border-radius: 20px;
}

.progress {
  height: 100%;
  background-color: #34abde;
  box-shadow: 0px 0px 20px rgba(52, 171, 222, 0.1);
  border-radius: 20px;
}
</style>
