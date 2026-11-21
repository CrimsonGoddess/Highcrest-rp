<script setup>
import Categories from '@/components/Categories.vue'
import Header from '../Header.vue'
import EmotesBox from '../EmotesBox.vue'
import QuickEmotes from '../QuickEmotes.vue'
</script>

<template>
  <div class="main">
    <Header />
    <Categories />
    <EmotesBox />
    <QuickEmotes />
  </div>
</template>

<style scoped>
.main {
  position: absolute;
  left: 2rem;
  top: 2rem;
  background: #0b0c0d;
  outline: 5px solid rgba(16, 16, 16, 0.3);
  border-radius: 15px;
  width: 26vw;
  height: calc(100vh - 4rem);
  z-index: 1;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
}
</style>
