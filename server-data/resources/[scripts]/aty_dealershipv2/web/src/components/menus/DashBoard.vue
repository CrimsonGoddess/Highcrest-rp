<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

import CardMoneyIcon from '@/assets/card-balance-icon.svg'
import CardStockIcon from '@/assets/card-stock-icon.svg'
import CardListedIcon from '@/assets/card-listed-icon.svg'
import ArrowIcon from '@/assets/arrow.svg'
import CategoryIcon from '@/assets/category-icon.svg'
import Chart from './ChartJS.vue'

import { ref, onMounted } from 'vue'

let selectedCategory = ref('daily')
let selectedCategoryLabel = ref('Daily')
let dropdown = ref(false)

const menuData = useMenuData()
const { balance, vehicles, listedVehicles, locales } = storeToRefs(menuData)

onMounted(() => {
  const items = document.querySelectorAll('.item')
  items.forEach((item) => {
    item.addEventListener('click', () => {
      selectedCategory.value = item.dataset.category
      selectedCategoryLabel.value = item.innerText

      dropdown.value = false

      menuData.setSelectedPeriod(selectedCategory.value)
    })
  })
})

const calculateStock = () => {
  return vehicles.value.filter((vehicle) => vehicle.stock > 0).length
}
const setPopup = (type) => {
  if (type === 'deposit') {
    menuData.setPopupData({
      active: true,
      title: locales.value['deposit'],
      description: locales.value['deposit_description'],
      inputs: [
        {
          id: 'amount',
          title: locales.value['amount_deposit'],
          type: 'number',
          placeholder: locales.value['deposit_placeholder']
        }
      ],
      button: {
        label: locales.value['deposit_button'],
        action: async (response) => {
          await menuData.depositMoney(response[0].value)
          menuData.closePopup()
        }
      },
      secondaryButton: {
        label: locales.value['cancel'],
        action: () => {
          menuData.closePopup()
        }
      }
    })
  } else if (type === 'withdraw') {
    menuData.setPopupData({
      active: true,
      title: locales.value['withdraw'],
      description: locales.value['withdraw_description'],
      inputs: [
        {
          id: 'amount',
          title: locales.value['amount_withdraw'],
          type: 'number',
          placeholder: locales.value['withdraw_placeholder']
        }
      ],
      button: {
        label: locales.value['withdraw_button'],
        action: async (response) => {
          await menuData.withdrawMoney(response[0].value)
          menuData.closePopup()
        }
      },
      secondaryButton: {
        label: locales.value['cancel'],
        action: () => {
          menuData.closePopup()
        }
      }
    })
  }
}

const format = (num) => {
  return num.toLocaleString('en-US', { style: 'currency', currency: 'USD' })
}
</script>

<template>
  <div class="cards-wrapper">
    <div class="card">
      <div class="title">{{ locales['account_balance'] }}</div>
      <div class="card-value blue">
        {{ format(balance) }}
      </div>

      <div class="buttons-wrapper">
        <div class="btn" @click="setPopup('deposit')">
          <svg
            width="16"
            height="14"
            viewBox="0 0 16 14"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              fill-rule="evenodd"
              clip-rule="evenodd"
              d="M12.8 0H3.2C1.44 0 0 1.4 0 3.11111C0 4.43333 0.8 5.52222 2 5.98889V3.11111C2 2.8 2.16 2.48889 2.32 2.25556C2.48 2.02222 2.88 1.94444 3.2 1.94444H12.8C13.12 1.94444 13.44 2.1 13.68 2.25556C13.92 2.41111 14 2.8 14 3.11111V5.98889C15.2 5.52222 16 4.43333 16 3.11111C16 1.4 14.56 0 12.8 0ZM12.8 12.4444V3.11111H3.2V12.4444C3.2 13.3 3.92 14 4.8 14H11.2C12.08 14 12.8 13.3 12.8 12.4444ZM7.36 7.31111L6.8 7.85556C6.56 8.08889 6.16 8.08889 5.92 7.85556C5.68 7.62222 5.68 7.23333 5.92 7L6.96 5.98889C7.52 5.44444 8.4 5.44444 8.96 5.98889L10 7C10.24 7.23333 10.24 7.62222 10 7.85556C9.76 8.08889 9.36 8.08889 9.12 7.85556L8.56 7.31111V10.5778C8.56 10.8889 8.32 11.2 7.92 11.2C7.52 11.2 7.28 10.9667 7.28 10.5778V7.31111H7.36Z"
              fill="#31FF76"
            />
          </svg>
        </div>
        <div class="btn" @click="setPopup('withdraw')">
          <svg
            width="16"
            height="14"
            viewBox="0 0 16 14"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              d="M12.7998 12.4443C12.7998 13.2999 12.0792 14 11.1992 14H4.7998C3.91981 14 3.2002 13.2999 3.2002 12.4443V3.11133H12.7998V12.4443ZM8 5.59961C7.6 5.59961 7.35938 5.91155 7.35938 6.22266V9.48926L6.7998 8.94434C6.55987 8.71107 6.23998 8.7112 6 8.94434C5.76 9.17767 5.76 9.56647 6 9.7998L7.04004 10.8115C7.60005 11.3556 8.48016 11.3558 9.04004 10.8115L10.0801 9.7998C10.3197 9.56648 10.3198 9.17759 10.0801 8.94434C9.84008 8.711 9.43922 8.711 9.19922 8.94434L8.63965 9.48926V6.22266C8.63965 5.83386 8.39982 5.59972 8 5.59961ZM12.7998 0C14.5597 6.32154e-05 16 1.40026 16 3.11133C15.9999 4.4334 15.1999 5.52258 14 5.98926V3.11133C14 2.80031 13.8396 2.48917 13.6797 2.25586C13.5197 2.02256 13.1198 1.94436 12.7998 1.94434H3.19922C2.87938 1.94449 2.55922 2.10038 2.31934 2.25586C2.07964 2.41158 2 2.80039 2 3.11133V5.98926C0.800067 5.52262 8.75167e-05 4.43345 0 3.11133C0 1.40037 1.43944 0.000251198 3.19922 0H12.7998Z"
              fill="#D03737"
            />
          </svg>
        </div>
      </div>

      <div class="icon"><img :src="CardMoneyIcon" alt="" /></div>
    </div>
    <div class="card">
      <div class="title">{{ locales['vehicle_in_stock'] }}</div>
      <div class="card-value">{{ calculateStock() }}</div>

      <div class="icon"><img :src="CardStockIcon" alt="" /></div>
    </div>
    <div class="card">
      <div class="title">{{ locales['listed_vehicles'] }}</div>
      <div class="card-value">{{ listedVehicles.length }}</div>

      <div class="icon"><img :src="CardListedIcon" alt="" /></div>
    </div>
  </div>

  <div class="total-sales-wrapper">
    <div class="title-wrapper">
      <div class="title">{{ locales['total_sales'] }}</div>
      <div class="divider"></div>

      <div class="categories-box" :class="{ active: dropdown }" @click="dropdown = !dropdown">
        <div class="icon"><img :src="CategoryIcon" alt="Category Icon" /></div>
        <div class="text">{{ selectedCategoryLabel }}</div>
        <div class="dropdown-box">
          <img :src="ArrowIcon" alt="Arrow Icon" />
        </div>

        <div class="items" v-show="dropdown">
          <div class="item" data-category="daily">{{ locales['day'] }}</div>
          <div class="item" data-category="weekly">{{ locales['week'] }}</div>
          <div class="item" data-category="monthly">{{ locales['month'] }}</div>
          <div class="item" data-category="yearly">{{ locales['year'] }}</div>
        </div>
      </div>
    </div>

    <div class="chart"><Chart /></div>
  </div>
</template>

<style scoped>
.cards-wrapper {
  width: 100%;
  display: flex;
  gap: 0.8rem;
}

.cards-wrapper .card {
  flex: 1;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 1rem;
  display: flex;
  gap: 0.3rem;
  flex-direction: column;
}

.title {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.5);
}

.card-value {
  width: fit-content;
  background: rgba(255, 255, 255, 0.06);
  border-radius: 5px;
  padding: 0.25rem 0.95rem;
  font-family: 'Poppins';
  font-size: 1rem;
  color: #ffffff;
}

.card-value.blue {
  background: var(--primary-color-01);
  color: var(--primary-color);
}

.card {
  position: relative;
  z-index: 1;
}

.card .icon {
  position: absolute;
  right: 0;
  bottom: 0;
  z-index: -1;
  display: flex;
  height: 90%;
}

.card .icon img {
  height: 100%;
}

.categories-box {
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;

  width: 26%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0.6rem 0.8rem;
  padding-right: 0.6rem;
  position: relative;
  cursor: pointer;
}

.categories-box:hover {
  background: rgba(255, 255, 255, 0.05);
}

.categories-box.active {
  background: var(--background-secondary);
  border-radius: 5px 5px 0 0;
}

.categories-box.active .dropdown-box img {
  scale: -1;
}

.categories-box .items {
  position: absolute;
  left: 0;
  top: 100%;
  background: var(--background-secondary);
  border-radius: 0 0 5px 5px;
  padding: 0.7rem;
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.categories-box .items .item {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: var(--text-primary);
  border: 0.5px solid rgba(255, 255, 255, 0.2);
  border-radius: 5px;
  padding: 0.4rem 0.5rem;
  text-align: center;
  cursor: pointer;
}

.categories-box .items .item:hover {
  background: rgba(255, 255, 255, 0.05);
}

.categories-box .text {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.3);
}

.categories-box .icon {
  display: flex;
}

.categories-box .icon img {
  width: 1rem;
  height: 1rem;
}

.categories-box .dropdown-box {
  display: flex;
  width: 1.2rem;
  height: 1.2rem;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  cursor: pointer;
}

.categories-box .dropdown-box:hover {
  background: rgba(255, 255, 255, 0.2);
}

.categories-box .dropdown-box img {
  width: 0.5vw;
  height: auto;
}

.title-wrapper {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.divider {
  width: 58%;
  height: 1px;
  background: rgba(255, 255, 255, 0.1);
}

.total-sales-wrapper {
  height: 100%;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.chart {
  width: 100%;
  height: 100%;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 0.5rem;
}

.buttons-wrapper {
  position: absolute;
  right: 0.9rem;
  top: 50%;
  transform: translateY(-50%);
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.btn:active {
  transform: scale(0.9);
}

.buttons-wrapper .btn:first-child {
  background: radial-gradient(
    92.86% 92.86% at 50% 50%,
    rgba(30, 153, 71, 0.096) 0%,
    rgba(49, 255, 118, 0.16) 100%
  );
  border-radius: 5px;
  width: 1.8rem;
  height: 1.8rem;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.buttons-wrapper .btn:last-child {
  background: radial-gradient(
    92.86% 92.86% at 50% 50%,
    rgba(148, 37, 37, 0.096) 0%,
    rgba(208, 55, 55, 0.16) 100%
  );
  border-radius: 5px;
  width: 1.8rem;
  height: 1.8rem;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.buttons-wrapper .btn:first-child:hover {
  background: radial-gradient(
    92.86% 92.86% at 50% 50%,
    rgba(30, 153, 71, 0.12) 0%,
    rgba(49, 255, 118, 0.2) 100%
  );
}

.buttons-wrapper .btn:last-child:hover {
  background: radial-gradient(
    92.86% 92.86% at 50% 50%,
    rgba(148, 37, 37, 0.12) 0%,
    rgba(208, 55, 55, 0.2) 100%
  );
}
</style>
