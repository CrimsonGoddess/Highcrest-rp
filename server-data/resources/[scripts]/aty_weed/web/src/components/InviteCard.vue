<script setup>
import { fetchNui } from '@/utils'
</script>

<template>
  <div class="card">
    <div class="card-header">
      <div class="header-icon">
        <svg
          width="12"
          height="20"
          viewBox="0 0 12 20"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path
            d="M4.19842 1.875C4.19842 1.37772 4.38803 0.900805 4.72554 0.549175C5.06305 0.197544 5.52081 0 5.99813 0C6.47544 0 6.9332 0.197544 7.27071 0.549175C7.60822 0.900805 7.79783 1.37772 7.79783 1.875C7.79783 2.37228 7.60822 2.84919 7.27071 3.20083C6.9332 3.55246 6.47544 3.75 5.99813 3.75C5.52081 3.75 5.06305 3.55246 4.72554 3.20083C4.38803 2.84919 4.19842 2.37228 4.19842 1.875ZM5.69817 13.75V18.75C5.69817 19.4414 5.16201 20 4.49837 20C3.83473 20 3.29857 19.4414 3.29857 18.75V10.0352L2.22624 11.8945C1.88505 12.4844 1.14642 12.6758 0.580262 12.3203C0.0141043 11.9648 -0.169616 11.1953 0.171579 10.6055L2.35747 6.81641C3.00986 5.6875 4.17967 4.99609 5.44322 4.99609H6.55678C7.82033 4.99609 8.99014 5.6875 9.64253 6.81641L11.8284 10.6055C12.1696 11.1953 11.9859 11.9648 11.4197 12.3203C10.8536 12.6758 10.115 12.4844 9.77376 11.8945L8.69768 10.0352V18.75C8.69768 19.4414 8.16152 20 7.49788 20C6.83424 20 6.29808 19.4414 6.29808 18.75V13.75H5.69817Z"
            fill="white"
          />
        </svg>
      </div>

      <div class="header-title">
        <div class="title">Door Knocking</div>
        <div class="subtitle">Someone is here.</div>
      </div>
    </div>

    <div class="card-description">Someone is knocking on the door.</div>

    <div class="buttons-wrapper">
      <div class="button primary" @click="fetchNui('acceptInvite')">Accept</div>
      <div class="button" @click="fetchNui('declineInvite')">Decline</div>
    </div>
  </div>
</template>

<style scoped>
.input-wrapper {
  display: flex;
  flex-direction: column;
}

.input-wrapper label {
  font-family: 'Montserrat';
  font-weight: 500;
  font-size: 12px;
  color: #ffffff;
  margin-bottom: 3px;
}

.input-wrapper input {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.03) 0%,
    rgba(255, 255, 255, 0.027) 100%
  );
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 5px;
  padding: 0.8vh;
  outline: none;
  font-family: 'Poppins';
  font-weight: 400;
  font-size: 10px;
  color: #ffffff;
}

input:disabled {
  color: rgba(255, 255, 255, 0.5);
}

input:disabled {
  cursor: not-allowed;
}

input::-webkit-inner-spin-button,
input::-webkit-outer-spin-button {
  -webkit-appearance: none;
  margin: 0;
}
</style>
