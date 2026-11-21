<script setup>
import { useMenuData } from '@/stores/data'
import { fetchNui } from '@/utils'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { theme, favEmotes, savedEmotes, selecting, locales } = storeToRefs(menuData)

defineProps({
  emote: {
    type: Object,
    required: true
  },
  isSaved: {
    type: Boolean,
    default: false
  }
})
</script>

<template>
  <div
    class="emote"
    :data-name="emote.name"
    @click.self="selecting ? menuData.addToSequence(emote) : menuData.playEmote(emote)"
    @click.right="!selecting ? fetchNui('sendEmoteRequest', emote) : null"
    :class="theme"
  >
    <div class="emote-text-wrapper">
      <div class="emote-text">
        <div class="title">{{ locales.emote_name }}</div>
        <div class="value">{{ emote.label }}</div>
      </div>

      <div class="emote-text">
        <div class="title">{{ locales.command }}</div>
        <div class="value">{{ emote.command }}</div>
      </div>
    </div>

    <div class="buttons-wrapper">
      <div
        class="btn fav"
        :class="{ active: favEmotes.filter((e) => e.name === emote.name).length > 0 }"
        @click="menuData.toggleFav(emote)"
      >
        <svg width="6" height="6" viewBox="0 0 6 6" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path
            d="M2.14592 1.02235C2.52601 0.340741 2.71591 -6.10352e-05 3 -6.10352e-05C3.28409 -6.10352e-05 3.47399 0.340741 3.85408 1.02235L3.95248 1.19875C4.06047 1.39255 4.11447 1.48945 4.19847 1.55335C4.28247 1.61725 4.38747 1.64095 4.59746 1.68835L4.78826 1.73155C5.52624 1.89865 5.89493 1.98205 5.98283 2.26435C6.07043 2.54636 5.81903 2.84066 5.31594 3.42896L5.18575 3.58106C5.04295 3.74816 4.97125 3.83186 4.93915 3.93506C4.90705 4.03856 4.91785 4.15017 4.93945 4.37307L4.95925 4.57617C5.03515 5.36127 5.07325 5.75368 4.84346 5.92798C4.61366 6.10228 4.26807 5.94328 3.57749 5.62527L3.39839 5.54307C3.20219 5.45247 3.1041 5.40747 3 5.40747C2.8959 5.40747 2.7978 5.45247 2.60161 5.54307L2.42281 5.62527C1.73193 5.94328 1.38634 6.10228 1.15684 5.92828C0.926749 5.75368 0.964848 5.36127 1.04075 4.57617L1.06055 4.37337C1.08214 4.15017 1.09294 4.03856 1.06055 3.93536C1.02875 3.83186 0.957048 3.74816 0.814251 3.58136L0.684054 3.42896C0.180966 2.84096 -0.0704278 2.54666 0.0171701 2.26435C0.104768 1.98205 0.474059 1.89835 1.21204 1.73155L1.40284 1.68835C1.61253 1.64095 1.71723 1.61725 1.80153 1.55335C1.88583 1.48945 1.93952 1.39255 2.04752 1.19875L2.14592 1.02235Z"
            fill="white"
            fill-opacity="0.2"
          />
        </svg>
      </div>

      <div
        class="btn"
        @click="fetchNui('previewEmote', emote)"
        v-if="
          emote.category == 'Dances' ||
          emote.category == 'PropEmotes' ||
          emote.category == 'Emotes' ||
          emote.category == 'Shared'
        "
      >
        <svg width="6" height="6" viewBox="0 0 6 6" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path
            d="M2.3252 2.99995C2.3252 2.82093 2.39631 2.64924 2.5229 2.52265C2.64949 2.39607 2.82117 2.32495 3.0002 2.32495C3.17922 2.32495 3.35091 2.39607 3.47749 2.52265C3.60408 2.64924 3.6752 2.82093 3.6752 2.99995C3.6752 3.17897 3.60408 3.35066 3.47749 3.47725C3.35091 3.60384 3.17922 3.67495 3.0002 3.67495C2.82117 3.67495 2.64949 3.60384 2.5229 3.47725C2.39631 3.35066 2.3252 3.17897 2.3252 2.99995Z"
            fill="white"
            fill-opacity="0.2"
          />
          <path
            fill-rule="evenodd"
            clip-rule="evenodd"
            d="M0 2.99995C0 3.49195 0.1275 3.65725 0.3825 3.98874C0.8916 4.64995 1.7454 5.39995 3 5.39995C4.2546 5.39995 5.1084 4.64995 5.6175 3.98874C5.8725 3.65755 6 3.49165 6 2.99995C6 2.50795 5.8725 2.34265 5.6175 2.01115C5.1084 1.34995 4.2546 0.599945 3 0.599945C1.7454 0.599945 0.8916 1.34995 0.3825 2.01115C0.1275 2.34295 0 2.50825 0 2.99995ZM3 1.87495C2.70163 1.87495 2.41548 1.99347 2.2045 2.20445C1.99353 2.41543 1.875 2.70158 1.875 2.99995C1.875 3.29831 1.99353 3.58446 2.2045 3.79544C2.41548 4.00642 2.70163 4.12495 3 4.12495C3.29837 4.12495 3.58452 4.00642 3.7955 3.79544C4.00647 3.58446 4.125 3.29831 4.125 2.99995C4.125 2.70158 4.00647 2.41543 3.7955 2.20445C3.58452 1.99347 3.29837 1.87495 3 1.87495Z"
            fill="white"
            fill-opacity="0.2"
          />
        </svg>
      </div>

      <div
        class="btn"
        v-if="isSaved && savedEmotes.filter((e) => e.name === emote.name).length"
        @click="menuData.removeSavedEmote(emote)"
      >
        <svg width="4" height="6" viewBox="0 0 4 6" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path
            d="M4 0.333333H3L2.71429 0H1.28571L1 0.333333H0V1H4M0.285714 5.33333C0.285714 5.51014 0.345918 5.67971 0.453082 5.80474C0.560245 5.92976 0.705591 6 0.857143 6H3.14286C3.29441 6 3.43975 5.92976 3.54692 5.80474C3.65408 5.67971 3.71429 5.51014 3.71429 5.33333V1.33333H0.285714V5.33333Z"
            fill="white"
            fill-opacity="0.2"
          />
        </svg>
      </div>
    </div>
  </div>
</template>

<style scoped>
.emote {
  width: calc(100% / 5 - 0.4rem);
  height: 5.4375rem;
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.03) 0%,
    rgba(255, 255, 255, 0.027) 100%
  );
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 5px;
  padding: 0.7rem;
  display: inline-flex;
  justify-content: space-between;
  align-items: center;
  margin-right: 0.5rem;
  margin-bottom: 0.5rem;
  cursor: pointer;
  flex-shrink: 0;
}

.emote.minified {
  width: calc(100% / 3 - 0.4rem);
  padding: 0.6rem;
}

.emote:hover {
  background: rgba(255, 255, 255, 0.05);
}

.emote.minified:nth-child(3n) {
  margin-right: 0;
}

.emote.extended:nth-child(5n) {
  margin-right: 0;
}

.emote.minified .title {
  font-size: 0.6rem;
}

.emote.minified .value {
  font-size: 0.7rem;
}

.emote-text-wrapper {
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  height: 100%;
  pointer-events: none;
}

.title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.7rem;
  color: rgba(255, 255, 255, 0.6);
  line-height: 120%;
}

.value {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.8rem;
  color: #ffffff;
  line-height: 120%;
}

.emote-text:last-child .value {
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.8);
}

.minified .emote-text:last-child .value {
  font-size: 0.6rem;
  color: rgba(255, 255, 255, 0.8);
}

.buttons-wrapper {
  width: 1rem;
  height: 100%;
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}

.btn {
  width: 1rem;
  height: 1rem;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 0.1rem;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.btn:hover {
  background: rgba(255, 255, 255, 0.1);
}

.fav.active {
  background: rgba(222, 196, 52, 0.1);
}

.fav.active svg path {
  fill: #dec434;
  fill-opacity: 1;
}

.btn svg {
  width: 50%;
  height: 50%;
  object-fit: contain;
}
</style>
