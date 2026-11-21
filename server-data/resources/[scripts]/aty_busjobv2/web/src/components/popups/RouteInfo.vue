<script setup>
import BusIconBlue from '@/assets/bus-icon-blue.png'
import RouteIcon from '@/assets/route-icon-2.png'
import MoneyIcon from '@/assets/money-icon.png'
import PassengerIcon from '@/assets/passenger-icon.png'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { routeData } = storeToRefs(menuData)
</script>

<template>
  <Transition name="slide-in">
    <div class="info-box" v-if="routeData?.active">
      <div class="header-box">
        <div class="icon"><img :src="BusIconBlue" alt="icon" /></div>
        <div class="title">ROUTE INFORMATION</div>
        <div class="icon"><img :src="BusIconBlue" alt="icon" /></div>
      </div>

      <div class="data-wrapper">
        <div class="data-box">
          <div class="data-icon"><img :src="RouteIcon" alt="icon" /></div>
          <div class="data-title-wrapper">
            <div class="data-title">Next Stop</div>
            <div class="data-value">{{ routeData.nextStop }}</div>
          </div>
        </div>
        <div class="data-box">
          <div class="data-icon"><img :src="MoneyIcon" alt="icon" /></div>
          <div class="data-title-wrapper">
            <div class="data-title">Ticket Earnings</div>
            <div class="data-value">${{ routeData.ticketPrice }}</div>
          </div>
        </div>
        <div class="data-box">
          <div class="data-icon"><img :src="PassengerIcon" alt="icon" /></div>
          <div class="data-title-wrapper">
            <div class="data-title">Total passengers in bus</div>
            <div class="data-value">{{ routeData.passengers }}</div>
          </div>
        </div>
      </div>
    </div>
  </Transition>
</template>

<style scoped>
.info-box {
  position: absolute;
  top: 2vh;
  left: 2vh;
  width: 18vw;
  height: fit-content;
  padding: 1vh;
  background: rgba(0, 0, 0, 0.35);
  border: 0.5px solid rgba(255, 255, 255, 0.25);
  border-radius: 2px;
  display: flex;
  flex-direction: column;
  gap: 1.5vh;
}

.header-box {
  width: 100%;
  height: fit-content;
  text-align: center;
  position: relative;
  background: rgba(52, 171, 222, 0.25);
  border: 0.5px solid #34abde;
  border-radius: 2px;
  font-family: 'Sporty Pro';
  font-weight: 400;
  font-size: 14px;
  line-height: 100%;
  color: #ffffff;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 5px;
}

.header-box img {
  height: 2vh;
}

.header-box .icon {
  display: flex;
}

.data-wrapper {
  display: flex;
  flex-direction: column;
  gap: 0.75vh;
}

.data-box {
  width: 100%;
  height: 4vh;
  gap: 0.5vw;
  display: flex;
}

.data-box .data-icon {
  width: 4vh;
  height: 4vh;
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.data-box .data-icon img {
  height: 2vh;
}

.data-box .data-title-wrapper {
  display: flex;
  flex-direction: column;
  justify-content: center;
  height: 4vh;
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  width: calc(100% - 4vh - 0.5vw);
  padding-left: 0.5vw;
}

.data-box .data-title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 11px;
  line-height: 100%;
  color: #ffffff;
  opacity: 0.55;
}

.data-box .data-value {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 13px;
  line-height: 100%;
  color: #ffffff;
}

.data-box:first-child .data-value {
  color: #34abde;
  text-shadow: 0px 0px 16.4px #34abde;
}

.data-box:nth-child(2) .data-value {
  color: #89de34;
  text-shadow: 0px 0px 16.4px #89de34;
}

.slide-in-enter-active,
.slide-in-leave-active {
  transition: all 0.3s;
}

.slide-in-enter-from,
.slide-in-leave-to {
  transform: translateY(-100%);
  opacity: 0;
}
</style>
