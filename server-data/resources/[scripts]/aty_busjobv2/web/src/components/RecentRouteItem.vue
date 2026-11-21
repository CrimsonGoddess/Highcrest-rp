<script setup>
import RecentIcon from '@/assets/recent-icon.png'

defineProps({
  routeName: String,
  routeDate: String
})
</script>

<template>
  <div class="recent-route-item">
    <div class="icon"><img :src="RecentIcon" alt="icon" /></div>
    <div class="route-name">{{ routeName }}</div>
    <div class="route-date">{{ routeDate }}</div>
  </div>
</template>

<style scoped>
.recent-route-item {
  width: 100%;
  display: flex;
  gap: 0.5vh;
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  height: 3.5vh;
  padding: 5px;
  align-items: center;
}

.icon {
  width: calc(3.5vh - 10px);
  height: calc(3.5vh - 10px);
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.icon img {
  width: 60%;
  height: 60%;
}

.route-name {
  flex: 1;
  font-family: 'Poppins';
  font-weight: 400;
  font-size: 12px;
  line-height: 100%;
  color: #34abde;
  text-shadow: 0px 0px 16.4px #34abde;
}

.route-date {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 11px;
  line-height: 100%;
  color: #fff;
  padding-right: 5px;
}
</style>
