<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { request, locales } = storeToRefs(menuData)
</script>

<template>
  <div class="request-box">
    <div class="header">
      <div class="icon">
        <svg
          width="16"
          height="20"
          viewBox="0 0 16 20"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path
            d="M5.81129 1.875C5.81129 1.37772 6.05116 0.900805 6.47813 0.549175C6.90511 0.197544 7.48421 0 8.08804 0C8.69187 0 9.27097 0.197544 9.69795 0.549175C10.1249 0.900805 10.3648 1.37772 10.3648 1.875C10.3648 2.37228 10.1249 2.84919 9.69795 3.20083C9.27097 3.55246 8.69187 3.75 8.08804 3.75C7.48421 3.75 6.90511 3.55246 6.47813 3.20083C6.05116 2.84919 5.81129 2.37228 5.81129 1.875ZM7.70858 13.75V18.75C7.70858 19.4414 7.0303 20 6.19075 20C5.3512 20 4.67291 19.4414 4.67291 18.75V10.0352L3.31635 11.8945C2.88472 12.4844 1.9503 12.6758 1.23407 12.3203C0.517843 11.9648 0.285425 11.1953 0.717059 10.6055L3.48236 6.81641C4.30768 5.6875 5.78757 4.99609 7.38604 4.99609H8.79478C10.3932 4.99609 11.8731 5.6875 12.6985 6.81641L15.4638 10.6055C15.8954 11.1953 15.663 11.9648 14.9468 12.3203C14.2305 12.6758 13.2961 12.4844 12.8645 11.8945L11.5032 10.0352V18.75C11.5032 19.4414 10.8249 20 9.98533 20C9.14578 20 8.4675 19.4414 8.4675 18.75V13.75H7.70858Z"
            fill="white"
          />
        </svg>
      </div>

      <div class="title-wrapper">
        <div class="title">
          {{ request.targetEmote ? request.targetEmote['3'] : request.label }}
        </div>
        <div class="subtitle">{{ locales.request_received }}</div>
      </div>
    </div>

    <div class="buttons-wrapper">
      <div class="btn">
        <div class="key">Y</div>
        <div class="text">{{ locales.accept }}</div>
      </div>
      <div class="btn">
        <div class="key">N</div>
        <div class="text">{{ locales.decline }}</div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.request-box {
  position: absolute;
  top: 2rem;
  left: 50%;
  transform: translateX(-50%);
  background: radial-gradient(100% 671.12% at 100% 0%, #0d202a 0%, #0b0b0d 48.35%, #060e12 100%)
    /* warning: gradient uses a rotation that is not supported by CSS and may not behave as expected */;
  border-radius: 15px;
  outline: 5px solid rgba(16, 16, 16, 0.3);
  padding: 1.5rem;
  width: 20vw;
}

.header {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.icon {
  width: 2.2rem;
  height: 2.2rem;
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.05) 0%,
    rgba(255, 255, 255, 0.045) 100%
  );
  outline: 3px solid rgba(255, 255, 255, 0.02);
  border-radius: 5px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.title {
  font-family: 'Montserrat';
  font-weight: 600;
  font-size: 1.1rem;
  color: #ffffff;
}

.subtitle {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.9rem;
  line-height: 100%;
  color: rgba(255, 255, 255, 0.6);
}

.buttons-wrapper {
  display: flex;
  gap: 1rem;
  margin-top: 1rem;
}

.btn {
  width: calc(50% - 0.5rem);
  border-radius: 5px;
  padding: 0.5rem;
  position: relative;
  text-align: center;
}

.key {
  width: 1.625rem;
  height: 1.625rem;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 5px;
  position: absolute;
  left: 0.5rem;
  top: 50%;
  transform: translateY(-50%);
  font-family: 'Poppins';
}

.text {
  font-family: 'Poppins';
  font-size: 1rem;
}

.btn:first-child {
  background: rgba(52, 171, 222, 0.1);
  color: #34abde;
}

.btn:first-child .key {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgb(52, 171, 222, 0.1) 0%,
    rgba(52, 171, 222, 0.05) 100%
  );
}

.btn:last-child {
  background: rgba(255, 255, 255, 0.05);
  color: rgba(255, 255, 255, 0.5);
}

.btn:last-child .key {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.05) 0%,
    rgba(255, 255, 255, 0.045) 100%
  );
}
</style>
