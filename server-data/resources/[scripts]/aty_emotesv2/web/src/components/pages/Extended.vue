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
  left: 50%;
  top: 50%;
  transform: translate(-50%, -50%);
  background: #0b0c0d;
  outline: 5px solid rgba(16, 16, 16, 0.3);
  border-radius: 15px;
  width: 50vw;
  height: 67vh;
  z-index: 1;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
}
</style>
