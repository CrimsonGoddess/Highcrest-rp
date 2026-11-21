<script setup>
import BusIconRed from '@/assets/bus-icon-red.png'
import BusIconGren from '@/assets/bus-icon-green.png'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { errors, notifications, routeData } = storeToRefs(menuData)
</script>

<template>
  <TransitionGroup name="fade" tag="div" class="errors-box">
    <template v-for="error in errors" :key="error.id">
      <div class="box-outer">
        <div class="error-box">
          <div class="header-box">
            <div class="icon"><img :src="BusIconRed" alt="icon" /></div>
            <div class="title">Attention!</div>
            <div class="icon"><img :src="BusIconRed" alt="icon" /></div>
          </div>

          <div class="data-wrapper">
            <div class="title">{{ error.title }}</div>
            <p>{{ error.text }}</p>
          </div>
        </div>
      </div>
    </template>
  </TransitionGroup>

  <TransitionGroup
    name="fade"
    tag="div"
    class="notifications-box"
    :style="{ top: routeData?.active ? '23vh' : '2vh' }"
  >
    <template v-for="notification in notifications" :key="notification.id">
      <div class="box-outer">
        <div class="notification-box">
          <div class="header-box">
            <div class="icon"><img :src="BusIconGren" alt="icon" /></div>
            <div class="title">Information</div>
            <div class="icon"><img :src="BusIconGren" alt="icon" /></div>
          </div>

          <div class="data-wrapper">
            <div class="title">{{ notification.title }}</div>
            <p>{{ notification.text }}</p>
          </div>
        </div>
      </div>
    </template>
  </TransitionGroup>
</template>

<style scoped>
.errors-box {
  left: 50%;
  transform: translateX(-50%);
}

.errors-box,
.notifications-box {
  width: 18vw;
  position: absolute;
  top: 2vh;
  display: flex;
  gap: 1vh;
  flex-direction: column;
}

.notifications-box {
  top: 24vh;
  left: 2vh;
  min-height: 15vh;
  transition: top 0.5s ease;
}

.box-outer {
  height: fit-content;
  padding: 1vh;
  background: rgba(0, 0, 0, 0.35);
  border: 0.5px solid rgba(255, 255, 255, 0.25);
  border-radius: 2px;
  width: 100%;
}

.notification-box {
  border: 0.5px solid #89de34;
  border-radius: 2px;
  display: flex;
  flex-direction: column;
}

.error-box {
  border: 0.5px solid #ff777e;
  border-radius: 2px;
  display: flex;
  flex-direction: column;
}

.header-box {
  width: calc(100% + 2px);
  transform: translate(-1px, -1px);
  height: fit-content;
  text-align: center;
  position: relative;
  background: rgba(222, 52, 52, 0.25);
  border: 0.5px solid #ff777e;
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

.notifications-box .header-box {
  background: rgba(52, 222, 52, 0.25);
  border: 0.5px solid #89de34;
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
  text-align: center;
  padding: 1vh;
}

.error-box .title,
.notification-box .title {
  font-family: 'Sporty Pro';
  font-weight: 400;
  font-size: 14px;
  line-height: 100%;
  text-align: center;
  color: #ffffff;
}

.error-box .data-wrapper .title,
.notification-box .data-wrapper .title {
  font-family: 'Poppins';
  font-weight: 400;
  font-size: 14px;
  line-height: 100%;
  text-align: center;
  color: #ffffff;
}

.error-box p,
.notification-box p {
  font-family: 'Poppins';
  font-style: normal;
  font-weight: 300;
  font-size: 12px;
  line-height: 100%;
  text-align: center;
  color: #ffffff;
}

.fade-move, /* apply transition to moving elements */
.fade-enter-active,
.fade-leave-active {
  transition: all 0.5s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
  transform: translateX(-50%);
}

/* ensure leaving items are taken out of layout flow so that moving
   animations can be calculated correctly. */
.fade-leave-active {
  position: absolute;
}
</style>
