<script setup>
defineProps({
  title: String
})
</script>

<template>
  <div class="section-title">
    <p>{{ title }}</p>
  </div>
</template>

<style scoped>
.section-title {
  width: 100%;
  display: flex;
  justify-content: flex-end;
  justify-content: end;
  font-family: 'Sporty Pro';
  font-weight: 400;
  font-size: 14px;
  line-height: 100%;
  text-align: right;
  color: #ffffff;
  position: relative;
  margin-bottom: 1vh;
}

.section-title::after {
  content: '';
  position: absolute;
  right: -3vw;
  top: 50%;
  width: 8vw;
  height: 1px;
  background: linear-gradient(90deg, rgba(255, 255, 255, 0) 0%, rgba(255, 255, 255, 0.15) 100%);
}
</style>
