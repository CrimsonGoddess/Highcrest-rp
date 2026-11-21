<script setup>
import RouteIcon from '@/assets/route-icon.png'
import WorkerIcon from '@/assets/worker-icon.png'
import TimeIcon from '@/assets/time-icon.png'
import SalaryIcon from '@/assets/salary-icon.png'
import WheelIcon from '@/assets/wheel-icon.png'
import LockedIcon from '@/assets/lock-icon.png'
import Lines from '@/assets/lines.png'

defineProps({
  active: Boolean,
  locked: Boolean,
  routeName: String,
  routeData: Object,
  i: Number,
  playerRoutes: Number
})

import { useMenuData } from '@/stores/data'
const menuData = useMenuData()
</script>

<template>
  <div class="route-item" :class="{ active: active, locked: locked }">
    <div class="route-details-wrapper">
      <div class="route-title-wrapper">
        <div class="route-image"><img src="@/assets/profile-background.png" alt="route" /></div>
        <div class="route-name-wrapper">
          <div class="title">Route Name</div>
          <div class="value">{{ routeName }}</div>
        </div>
        <div class="route-salary-wrapper">
          <div class="title">Salary</div>
          <div class="value">${{ routeData.total }}</div>
        </div>
      </div>

      <div class="route-details" v-if="!locked">
        <div class="detail-box">
          <div class="detail-icon"><img :src="RouteIcon" alt="icon" /></div>
          <div class="detail-value-wrapper">
            <div class="title">Stops</div>
            <div class="value">{{ routeData.stops }}</div>
          </div>
        </div>

        <div class="detail-box">
          <div class="detail-icon"><img :src="WorkerIcon" alt="icon" /></div>
          <div class="detail-value-wrapper">
            <div class="title">Workers</div>
            <div class="value">
              {{ routeData.activeWorkers }}
              <svg
                width="5"
                height="5"
                viewBox="0 0 5 5"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <circle cx="2.5" cy="2.5" r="1.5" fill="#34ABDE" />
                <path
                  d="M3.14705 4.91481C3.51745 4.81557 3.86006 4.63244 4.14836 4.3796C4.43667 4.12676 4.66295 3.81099 4.8097 3.45671C4.95645 3.10243 5.01973 2.71914 4.99465 2.33649C4.96957 1.95384 4.8568 1.58209 4.66506 1.25C4.47333 0.917906 4.20777 0.63437 3.88893 0.421326C3.57008 0.208282 3.2065 0.0714406 2.82632 0.0213878C2.44613 -0.0286649 2.05952 0.00941257 1.6964 0.132675C1.33328 0.255937 1.00339 0.461079 0.732233 0.732233L1.08579 1.08579C1.30271 0.868864 1.56663 0.704749 1.85712 0.60614C2.14762 0.50753 2.4569 0.477068 2.76105 0.51711C3.0652 0.557152 3.35607 0.666626 3.61114 0.837061C3.86621 1.0075 4.07866 1.23432 4.23205 1.5C4.38544 1.76568 4.47565 2.06308 4.49572 2.36919C4.51578 2.67531 4.46516 2.98194 4.34776 3.26537C4.23036 3.54879 4.04934 3.80141 3.81869 4.00368C3.58805 4.20595 3.31396 4.35245 3.01764 4.43185L3.14705 4.91481Z"
                  fill="#34ABDE"
                />
              </svg>
            </div>
          </div>
        </div>

        <div class="detail-box">
          <div class="detail-icon"><img :src="TimeIcon" alt="icon" /></div>
          <div class="detail-value-wrapper">
            <div class="title">Est. Time</div>
            <div class="value">{{ routeData.time }}</div>
          </div>
        </div>

        <div class="detail-box">
          <div class="detail-icon"><img :src="SalaryIcon" alt="icon" /></div>
          <div class="detail-value-wrapper">
            <div class="title">Ticket Pri.</div>
            <div class="value">${{ routeData.price }}</div>
          </div>
        </div>
      </div>

      <div class="route-details" v-else>
        <img :src="Lines" alt="background" class="bg" />

        <div class="locked-text">
          <div class="icon"><img :src="LockedIcon" alt="icon" /></div>
          <p>Route Is Locked</p>
        </div>

        <div class="dependecy-text-wrapper">
          <div class="title-wrapper">
            <div class="title">Routes To Unlock</div>
            <div class="value">{{ playerRoutes + '/' + routeData.minRoutes }}</div>
          </div>

          <div class="icon"><img :src="RouteIcon" alt="icon" /></div>
        </div>
      </div>
    </div>

    <div class="start-button" v-if="locked">
      <div class="icon"><img :src="LockedIcon" alt="icon" /></div>
      <div class="title">Locked</div>
    </div>

    <div class="start-button" v-else @click="menuData.setSelectedRoute(i)">
      <div class="icon"><img :src="WheelIcon" alt="icon" /></div>
      <div class="title">{{ active ? 'Selected' : 'Select' }}</div>
    </div>
  </div>
</template>

<style scoped>
.route-item {
  width: 100%;
  display: flex;
  gap: 0.5vh;
}

.route-details-wrapper {
  display: flex;
  height: 10vh;
  width: calc(100% - 4vw);
  flex-direction: column;
  gap: 0.5vh;
}

.route-details-wrapper .route-title-wrapper {
  padding: 5px;
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  width: 100%;
  height: calc(55% - 0.25vh);
  display: flex;
  gap: 0.5vw;
}

.route-title-wrapper .route-image {
  height: 100%;
  width: 35%;
  overflow: hidden;
}

.route-title-wrapper .route-image img {
  height: 100%;
}

.route-title-wrapper .route-name-wrapper {
  width: 35%;
  display: flex;
  flex-direction: column;
  justify-content: center;
}

.route-title-wrapper .route-salary-wrapper {
  width: 30%;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: end;
  text-align: right;
}

.route-title-wrapper .title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.55);
}

.route-title-wrapper .value {
  font-family: 'Poppins';
  font-weight: 400;
  font-size: 13px;
  line-height: 110%;
  color: rgba(255, 255, 255, 1);
}

.route-title-wrapper .route-salary-wrapper .value {
  color: #89de34;
}

.route-details {
  border: 0.5px solid rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  width: 100%;
  height: calc(45% - 0.25vh);
  display: flex;
  justify-content: space-between;
  padding: 12px;
  position: relative;
  z-index: 1;
}

.route-details .bg {
  position: absolute;
  width: 100%;
  height: 100%;
  top: 0;
  left: 0;
  z-index: -1;
}

.detail-box {
  display: flex;
  align-items: center;
  gap: 0.5vw;
}

.detail-box .detail-icon {
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.detail-box .detail-icon img {
  height: 100%;
}

.detail-box .title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.55);
}

.detail-box .value {
  font-family: 'Poppins';
  font-weight: 400;
  font-size: 13px;
  line-height: 110%;
  color: rgba(255, 255, 255, 1);
  position: relative;
  width: fit-content;
}

.detail-box:nth-child(2) .value {
  color: #34abde;
}

.detail-box:nth-child(4) .value {
  color: #89de34;
}

.detail-box .value svg {
  position: absolute;
  top: -1px;
  right: -4px;
}

.start-button {
  width: calc(4vw - 0.5vh);
  height: 10vh;
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-direction: column;
  padding-bottom: 5px;
}

.start-button .icon {
  padding: 25%;
}

.start-button .icon img {
  width: 100%;
}

.start-button .title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 13px;
  color: rgba(255, 255, 255, 1);
}

.start-button:hover {
  background: rgba(255, 255, 255, 0.1);
}

.route-item.active .start-button {
  background: rgba(52, 171, 222, 0.25);
  border: 0.5px solid rgba(52, 171, 222, 0.5);
}

.route-item.locked .start-button,
.route-item.locked .start-button:hover {
  cursor: not-allowed;
  opacity: 0.5;
}

.route-item.locked .route-title-wrapper {
  opacity: 0.5;
}

.route-item.locked .start-button img,
.route-item.locked .route-details .locked-text img {
  filter: drop-shadow(0px 0px 22.5px rgba(255, 48, 58, 0.55));
}

.locked-text {
  display: flex;
  align-items: center;
  gap: 0.5vw;
}

.locked-text .icon {
  height: 100%;
}

.locked-text .icon img {
  height: 100%;
}

.locked-text p {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 13px;
  color: rgba(255, 255, 255, 0.55);
  line-height: 100%;
}

.dependecy-text-wrapper {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.5vw;
}

.dependecy-text-wrapper .title-wrapper {
  display: flex;
  flex-direction: column;
  justify-content: center;
  text-align: right;
}

.dependecy-text-wrapper .title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.55);
  line-height: 120%;
}

.dependecy-text-wrapper .value {
  font-family: 'Poppins';
  font-weight: 400;
  font-size: 13px;
  color: rgba(255, 255, 255, 1);
  line-height: 120%;
}

.dependecy-text-wrapper .icon {
  height: 100%;
}

.dependecy-text-wrapper .icon img {
  height: 100%;
}
</style>
