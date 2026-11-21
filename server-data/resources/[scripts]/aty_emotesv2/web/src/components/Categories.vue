<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { locales, categories, selectedCategory, emotes } = storeToRefs(menuData)

const hasAnimations = (category) => {
  if (category === 'All' || category === 'all') {
    return Object.values(emotes.value).length > 0
  } else if (category === 'Favorites' || category === 'favorites') {
    return menuData.favEmotes.length > 0
  } else if (category === 'Sequences' || category === 'sequences') {
    return menuData.sequences.length > 1
  } else {
    let count = 0

    Object.values(emotes.value).forEach((emote) => {
      if (emote.category === category) {
        count++
      }
    })

    return count > 0
  }
}
</script>

<template>
  <div class="categories">
    <div class="section-title">
      <div class="icon-wrapper">
        <svg
          width="21"
          height="18"
          viewBox="0 0 21 18"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path
            d="M3.0003 -6.10352e-05C2.17158 -6.10352e-05 1.50035 0.732212 1.50035 1.6363V4.09085V5.72721H15.7498H19.4996V3.27267C19.4996 2.36858 18.8284 1.6363 17.9997 1.6363H8.3995L7.93662 0.794151C7.66589 0.301605 7.17777 -6.10352e-05 6.65054 -6.10352e-05H3.0003ZM1.12683 7.36358C0.370114 7.36358 -0.171774 8.16327 0.0502168 8.952L2.27669 16.8446C2.47093 17.531 3.05224 17.9999 3.71072 17.9999H10.5H17.2893C17.9478 17.9999 18.5291 17.531 18.7233 16.8446L20.9498 8.952C21.1718 8.16327 20.6299 7.36358 19.8732 7.36358H10.5H1.12683Z"
            fill="white"
          />
        </svg>
      </div>

      <div class="title-wrapper">
        <div class="title">{{ locales.categories }}</div>
        <div class="subtitle">{{ locales.categories_desc }}</div>
      </div>
    </div>

    <div class="categories-wrapper">
      <transition-group name="fade">
        <template v-for="category in categories" :key="category">
          <div
            v-if="hasAnimations(category)"
            class="category"
            :class="{ active: selectedCategory === category }"
            @click="menuData.setCategory(category)"
          >
            <img :src="`./${category.toLowerCase()}.svg`" alt="" />
            {{ locales[category] || category }}
          </div>
        </template>
      </transition-group>
    </div>
  </div>
</template>

<style scoped>
.section-title {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.icon-wrapper {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.05) 0%,
    rgba(255, 255, 255, 0.045) 100%
  );
  outline: 3px solid rgba(255, 255, 255, 0.02);
  border-radius: 5px;
  width: 2.8125rem;
  height: 2.8125rem;
  display: flex;
  align-items: center;
  justify-content: center;
}

.title {
  font-family: 'Montserrat';
  font-weight: 500;
  font-size: 1.1rem;
  line-height: 100%;
  color: #ffffff;
}

.subtitle {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.6);
}

.categories-wrapper {
  margin-top: 1.5rem;
}

.category {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.05) 0%,
    rgba(255, 255, 255, 0.045) 100%
  );
  outline: 3px solid rgba(255, 255, 255, 0.02);
  border-radius: 5px;
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.5);
  padding: 0.7rem;
  line-height: 100%;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  gap: 0.5rem;
  margin-right: 0.5rem;
  margin-bottom: 0.5rem;
}

.category img {
  width: 1rem;
  height: 1rem;
  object-fit: contain;
  opacity: 0.5;
}

.category:hover {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.1) 0%,
    rgba(255, 255, 255, 0.09) 100%
  );
  outline: 3px solid rgba(255, 255, 255, 0.03);
  color: rgba(255, 255, 255, 0.8);
}

.category.active {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.07) 0%,
    rgba(255, 255, 255, 0.063) 100%
  );
  outline: 3px solid rgba(255, 255, 255, 0.03);
  color: rgba(255, 255, 255, 1);
}

.category.active img {
  opacity: 1;
}

.fade-move,
.fade-enter-active,
.fade-leave-active {
  transition: all 0.5s cubic-bezier(0.55, 0, 0.1, 1);
}

/* 2. declare enter from and leave to state */
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
  transform: scale(0.9);
}

/* 3. ensure leaving items are taken out of layout flow so that moving
      animations can be calculated correctly. */
.fade-leave-active {
  position: absolute;
}
</style>
