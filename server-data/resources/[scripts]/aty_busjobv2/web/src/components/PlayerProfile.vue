<script setup>
import SectionTitle from './SectionTitle.vue'
import LevelBg from '@/assets/level-bg.png'
import ExpBg from '@/assets/exp-bg.png'
import ImageIcon from '@/assets/image-icon.png'
import RouteBg from '@/assets/profile-background.png'
import RouteIcon from '@/assets/route-icon.png'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { level, exp, name, profilePicture, recentRoutes } = storeToRefs(menuData)
</script>

<template>
  <div class="player-profile-wrapper">
    <SectionTitle title="Player Profile" />

    <div class="player-data-wrapper">
      <div class="box level">
        <img :src="LevelBg" alt="background icon" class="bg" />
        <div class="level">{{ level }}</div>
        <div class="title">LVL</div>
      </div>
      <div class="box exp">
        <img :src="ExpBg" alt="background icon" class="bg" />
        <div class="level">{{ exp }}</div>
        <div class="title">EXP</div>
      </div>
      <div class="box name">
        <div class="name-wrapper">
          <div class="title">Player Name</div>
          <div class="name">{{ name }}</div>
        </div>
        <div class="image-wrapper">
          <img :src="profilePicture" alt="profile picture" class="bg-image" />
          <img :src="profilePicture" alt="profile picture" class="bg-blur" />
          <div class="image-button"><img :src="ImageIcon" alt="icon" /></div>
        </div>
      </div>
    </div>

    <div class="routes-box">
      <div class="bg">
        <img :src="RouteBg" alt="background" />
      </div>

      <div class="routes-wrapper">
        <div class="title-wrapper">
          <div class="title">Route Went</div>
          <div class="value">{{ recentRoutes?.length || 0 }}</div>
        </div>

        <div class="icon-wrapper"><img :src="RouteIcon" alt="icon" /></div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.player-profile-wrapper {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  width: 100%;
}

.player-data-wrapper {
  width: 100%;
  display: flex;
  gap: 0.5vw;
  margin-bottom: 1vh;
}

.box {
  height: 6vh;
  width: 3vw;
  padding: 1vh;
  box-shadow: 0 0 1px 0 rgba(255, 255, 255, 0.15);
  border-radius: 2px;
  position: relative;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  z-index: 1;
  font-family: 'Sporty Pro';
  font-weight: 400;
  font-size: 14px;
  color: #ffffff;
}

.box .title {
  font-family: 'Poppins';
  font-size: 12px;
  color: rgba(255, 255, 255, 0.55);
}

.box img {
  position: absolute;
  width: 80%;
  height: auto;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  z-index: -1;
}

.box.name {
  width: calc(100% - 7vw);
  flex-direction: row;
  justify-content: end;
  align-items: center;
  text-align: right;
  gap: 0.5vw;
  padding-right: 1vh;
  font-family: 'Poppins';
  line-height: 100%;
}

.image-wrapper {
  display: flex;
  justify-content: center;
  align-items: center;
  background: rgba(0, 0, 0, 0.46);
  border-radius: 1px;
  padding: 4px;
  width: 5vh;
  height: 5vh;
  z-index: 1;
  position: relative;
}

.image-wrapper .bg-image {
  width: 100%;
  height: 100%;
  position: relative;
  z-index: 1;
}

.bg-blur {
  filter: blur(15px);
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
}

.image-button {
  width: 2vh;
  height: 2vh;
  position: absolute;
  bottom: -0.5vh;
  right: -0.5vh;
  z-index: 2;
  background: #34abde;
  box-shadow: 0px 6px 12.2px rgba(52, 171, 222, 0.55);
  border-radius: 5px;
  cursor: pointer;
}

.image-button img {
  width: 70%;
  height: 70%;
}

.routes-box {
  width: 100%;
  height: 6vh;
  position: relative;
  z-index: 1;
  border: 1px solid rgba(255, 255, 255, 0.15);
  display: flex;
  align-items: center;
  justify-content: end;
  padding: 5px;
}

.routes-box .bg {
  width: 100%;
  height: 100%;
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
  padding: 5px;
}

.routes-box .bg img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  border-radius: 2px;
}

.routes-wrapper {
  display: flex;
  align-items: center;
  justify-content: end;
  gap: 0.5vw;
  padding-right: 5px;
  position: relative;
  z-index: 1;
  width: 100%;
  height: 100%;
  text-align: right;
  overflow: hidden;
}

.routes-wrapper::after {
  content: '';
  width: 100%;
  height: 100%;
  position: absolute;
  right: 0;
  top: 0;
  z-index: -1;
  background: linear-gradient(270deg, rgba(11, 12, 13, 0.56) 0%, rgba(11, 12, 13, 0) 100%);
}

.routes-wrapper .icon-wrapper {
  width: 4vh;
  height: 4vh;
  border: 1px solid rgba(255, 255, 255, 0.15);
  display: flex;
  justify-content: center;
  align-items: center;
  position: relative;
}

.routes-wrapper .icon-wrapper::after {
  content: '';
  position: absolute;
  width: 5vw;
  height: 3vh;
  border-radius: 50%;
  right: -3vw;
  top: 50%;
  transform: translateY(-50%);
  background: #34abde;

  filter: blur(45.15px);
}

.routes-wrapper .icon-wrapper img {
  width: 50%;
  height: 50%;
}

.routes-wrapper .title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.55);
}

.routes-wrapper .value {
  font-family: 'Poppins';
  font-weight: 400;
  font-size: 14px;
  color: #ffffff;
}
</style>
