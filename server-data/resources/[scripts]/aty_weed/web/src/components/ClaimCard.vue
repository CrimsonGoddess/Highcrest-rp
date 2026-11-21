<script setup>
import { fetchNui } from '@/utils'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { buildingPrice, buildingName } = storeToRefs(menuData)

async function purchaseBuilding() {
  let resp = await fetchNui('purchaseBuilding', {
    price: buildingPrice.value,
    buildingName: buildingName.value
  })

  menuData.closePurchaseBuilding()
}
</script>

<template>
  <div class="card">
    <div class="card-header">
      <div class="header-icon">
        <svg
          width="18"
          height="18"
          viewBox="0 0 18 18"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path
            d="M9 0C7.21997 0 5.47991 0.527841 3.99987 1.51677C2.51983 2.50571 1.36628 3.91131 0.685088 5.55585C0.00389954 7.20038 -0.17433 9.00998 0.172936 10.7558C0.520203 12.5016 1.37737 14.1053 2.63604 15.364C3.89471 16.6226 5.49836 17.4798 7.24419 17.8271C8.99002 18.1743 10.7996 17.9961 12.4442 17.3149C14.0887 16.6337 15.4943 15.4802 16.4832 14.0001C17.4722 12.5201 18 10.78 18 9C17.9977 6.61376 17.0487 4.32593 15.3614 2.63861C13.6741 0.951283 11.3862 0.00232463 9 0ZM9.65854 14.0488V14.7424C9.65854 14.9171 9.58916 15.0846 9.46566 15.2081C9.34216 15.3316 9.17466 15.401 9 15.401C8.82535 15.401 8.65785 15.3316 8.53435 15.2081C8.41085 15.0846 8.34147 14.9171 8.34147 14.7424V14.0488C7.76927 13.9632 7.23325 13.7165 6.7961 13.3376C6.48406 13.076 6.22712 12.7549 6.04021 12.3932C5.8533 12.0314 5.74014 11.6361 5.70732 11.2302C5.69621 11.1005 5.7238 10.9704 5.78662 10.8563C5.84943 10.7423 5.94465 10.6494 6.06024 10.5895C6.17582 10.5295 6.30658 10.5052 6.436 10.5195C6.56541 10.5339 6.68767 10.5862 6.78732 10.67C6.92174 10.7819 7.00687 10.9421 7.02439 11.1161C7.04119 11.3509 7.10503 11.58 7.21213 11.7897C7.31922 11.9993 7.46739 12.1853 7.64781 12.3366C8.01064 12.6467 8.47962 12.8041 8.9561 12.7756C10.3259 12.7756 10.9756 12.2488 10.9756 11.1776C10.9756 10.4663 10.3522 9.70244 9 9.70244C6.13756 9.70244 5.70732 7.94634 5.70732 6.93658C5.73072 6.30689 5.94712 5.69962 6.32721 5.19703C6.70729 4.69444 7.23268 4.32083 7.8322 4.12683C7.99903 4.07532 8.16878 4.03727 8.34147 4.01268V3.3278C8.34147 3.15315 8.41085 2.98565 8.53435 2.86215C8.65785 2.73865 8.82535 2.66927 9 2.66927C9.17466 2.66927 9.34216 2.73865 9.46566 2.86215C9.58916 2.98565 9.65854 3.15315 9.65854 3.3278V4.03902C10.3479 4.15399 10.9799 4.49354 11.4563 5.00487C11.9327 5.51619 12.2267 6.17061 12.2927 6.86634C12.2999 7.0343 12.2426 7.19866 12.1325 7.32575C12.0225 7.45283 11.868 7.533 11.7007 7.54984C11.5334 7.56668 11.3661 7.51891 11.2329 7.41632C11.0997 7.31372 11.0108 7.16408 10.9844 6.99805C10.9356 6.52153 10.7066 6.08164 10.3443 5.76829C9.98201 5.45494 9.5137 5.29179 9.03512 5.31219H8.87708C8.66319 5.31051 8.45021 5.34009 8.24488 5.4C8.02021 5.47328 7.81265 5.59115 7.63462 5.74655C7.45658 5.90195 7.31175 6.09168 7.20878 6.30439C7.10319 6.51484 7.04334 6.74525 7.03317 6.98049C7.03317 7.70049 7.27025 8.40292 9.00878 8.40292C11.1688 8.40292 12.3015 9.8078 12.3015 11.1951C12.3132 11.5567 12.2529 11.9169 12.1242 12.255C11.9955 12.593 11.8009 12.9021 11.5518 13.1644C11.3026 13.4266 11.0039 13.6367 10.6728 13.7825C10.3418 13.9283 9.98507 14.0069 9.62342 14.0137L9.65854 14.0488Z"
            fill="white"
          />
        </svg>
      </div>

      <div class="header-title">
        <div class="title">Purchase Building</div>
        <div class="subtitle">Building Details</div>
      </div>
    </div>

    <div class="card-description">Purchase this place by paying the price of it.</div>

    <div class="card-content">
      <div class="input-wrapper">
        <label for="price">Building Price</label>
        <input
          type="number"
          min="0"
          placeholder="Enter price"
          :value="buildingPrice"
          id="price"
          disabled
        />
      </div>
    </div>

    <div class="buttons-wrapper">
      <div class="button primary" @click="purchaseBuilding()">Purchase</div>
      <div class="button" @click="menuData.closePurchaseBuilding()">Cancel</div>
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
