<script setup></script>

<template>
  <header>
    <div class="title-wrapper">
      <h1><span>BUS</span> DRIVER</h1>
      <p>JOB MENU</p>
    </div>
  </header>
</template>

<style scoped>
header {
  width: 75%;
  display: flex;
  justify-content: flex-end;
  justify-content: end;
}

.title-wrapper:after {
  content: '';
  position: absolute;
  bottom: 0;
  right: -3vw;
  width: calc(200% + 3vw);
  height: 1px;
  background: linear-gradient(90deg, rgba(255, 255, 255, 0) 0%, rgba(255, 255, 255, 0.15) 100%);
}

.title-wrapper::before {
  content: '';
  position: absolute;
  bottom: 0;
  right: 0;
  width: 100%;
  height: 1px;
  background: #34abde;
}

.title-wrapper {
  width: fit-content;
  text-align: right;
  padding-bottom: 2vh;
  position: relative;
}

.title-wrapper h1 {
  font-family: 'Sporty Pro';
  font-size: 40px;
  color: #ffffff;
  font-weight: 400;
}

.title-wrapper h1 span {
  color: #34abde;
}

.title-wrapper p {
  font-family: 'd_Kallisto';
  font-weight: 400;
  font-size: 12px;
  line-height: 14px;
  letter-spacing: 2.36em;
  color: #ffffff;
  margin-right: -2.36em;
}
</style>
