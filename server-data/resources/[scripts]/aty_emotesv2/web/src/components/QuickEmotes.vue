<script setup>
import EmoteItem from './EmoteItem.vue'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { locales, savedEmotes } = storeToRefs(menuData)
</script>

<template>
  <div class="emotes">
    <div class="section-title">
      <div class="icon-wrapper"><img src="/saved.svg" alt="" /></div>

      <div class="title-wrapper">
        <div class="title">{{ locales.saved }}</div>
        <div class="subtitle">{{ locales.saved_desc }}</div>
      </div>
    </div>

    <div class="emotes-wrapper quick-emotes-wrapper">
      <template v-if="savedEmotes.length" v-for="emote in savedEmotes" :key="emote.name">
        <EmoteItem :emote="emote" :isSaved="true" />
      </template>

      <template v-else>
        <div class="no-emote"></div>
        <div class="no-emote"></div>
        <div class="no-emote"></div>
        <div class="no-emote"></div>
        <div class="no-emote"></div>
      </template>
    </div>
  </div>
</template>

<style scoped>
.section-title {
  display: flex;
  align-items: center;
  gap: 1rem;
  margin-bottom: 1rem;
}

.no-emote {
  width: calc(100% / 5 - 0.4rem);
  height: 5.4375rem;
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.03) 0%,
    rgba(255, 255, 255, 0.027) 100%
  );
  border-radius: 5px;
  display: inline-flex;
  margin-right: 0.5rem;
  margin-bottom: 0.5rem;
  flex-shrink: 0;
}

.no-emote:last-child {
  margin-right: 0;
}

.icon-wrapper {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.05) 0%,
    rgba(255, 255, 255, 0.045) 100%
  );
  outline: 3px solid rgba(255, 255, 255, 0.02);
  border-radius: 5px;
  width: 2rem;
  height: 2rem;
  display: flex;
  align-items: center;
  justify-content: center;
}

.title-wrapper {
  flex: 1;
}

.title {
  font-family: 'Montserrat';
  font-weight: 500;
  font-size: 1rem;
  line-height: 100%;
  color: #ffffff;
}

.subtitle {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.6);
}

.icon-wrapper img {
  width: 1rem;
  height: 1rem;
  object-fit: contain;
}

.emotes-wrapper {
  width: 100%;
  height: calc(5.4375rem);
  overflow-x: scroll;
  overflow-y: hidden;
  display: flex;
  flex-wrap: nowrap;
}

.emotes-wrapper::-webkit-scrollbar {
  width: 0;
  height: 0;
}
</style>
