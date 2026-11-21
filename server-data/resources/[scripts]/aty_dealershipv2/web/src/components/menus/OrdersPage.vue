<script setup>
import SearchIcon from '@/assets/search.svg'
import { ref, computed } from 'vue'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { orders, locales } = storeToRefs(menuData)

const getStatus = (status) => {
  switch (status) {
    case 0:
      return { label: locales.value['pending'], class: 'pending' }
    case 1:
      return { label: locales.value['completed'], class: 'completed' }
    case 2:
      return { label: locales.value['cancelled'], class: 'cancelled' }
    case 3:
      return { label: locales.value['arrived'], class: 'pending' }
    default:
      return { label: locales.value['unknown'], class: 'unknown' }
  }
}

const setPopup = (orderId) => {
  menuData.setPopupData({
    active: true,
    title: locales.value['confirmation_title'],
    description: locales.value['cancel_order'],
    button: {
      label: locales.value['confirm'],
      action: () => {
        menuData.cancelOrder(orderId)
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

let searchQuery = ref('')
let filteredOrders = computed(() => {
  if (!searchQuery.value) {
    return orders.value
  }
  return orders.value.filter((order) =>
    order.label.toLowerCase().includes(searchQuery.value.toLowerCase())
  )
})
</script>

<template>
  <div class="search-box">
    <div class="icon"><img :src="SearchIcon" alt="Search Icon" /></div>
    <input type="text" :placeholder="locales['search_vehicle']" v-model="searchQuery" />
  </div>

  <div class="table">
    <div class="table-header">
      <div class="tab-item">{{ locales['vehicle'] }}</div>
      <div class="tab-item">{{ locales['quantity'] }}</div>
      <div class="tab-item">{{ locales['date'] }}</div>
      <div class="tab-item">{{ locales['price'] }}</div>
      <div class="tab-item">{{ locales['status'] }}</div>
      <div class="tab-item"></div>
    </div>

    <div class="table-content">
      <div class="table-row" v-for="value in filteredOrders" :key="value.id">
        <div class="tab-item">{{ value.label }}</div>
        <div class="tab-item">{{ value.quantity }}</div>
        <div class="tab-item">{{ value.date }}</div>
        <div class="tab-item">
          {{ value.price.toLocaleString('en-US', { style: 'currency', currency: 'USD' }) }}
        </div>
        <div class="tab-item status" :class="getStatus(value.status).class">
          <div class="box">{{ getStatus(value.status).label }}</div>
        </div>
        <div class="tab-item">
          <div class="buttons-wrapper" v-if="getStatus(value.status).class === 'pending'">
            <div class="btn close" @click="setPopup(value.id)">
              <svg
                width="10"
                height="10"
                viewBox="0 0 10 10"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  d="M1 9L9 1M1 1L9 9"
                  stroke="#D03737"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                />
              </svg>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.search-box {
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 0 0.6rem;
  gap: 0.4vw;
  width: 100%;
  height: 2.5rem;
}

.search-box .icon {
  display: flex;
}

.search-box .icon img {
  width: 1rem;
  height: 1rem;
}

.search-box input {
  background: transparent;
  border: none;
  outline: none;
  color: white;
  font-size: 0.9rem;
  font-family: 'Poppins';
  line-height: 100%;
  width: 100%;
}

.table {
  width: 100%;
  height: calc(100% - 3.5rem);
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.table-header {
  width: 100%;
  display: flex;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.3);
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 0 0.9rem;
  height: 3.4rem;
  align-items: center;
}

.tab-item {
  width: 15%;
  text-align: center;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.tab-item:first-child {
  width: 25%;
  text-align: left;
}

.table-content {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
  width: 100%;
  overflow-y: scroll;
  height: 100%;
}

.table-content::-webkit-scrollbar {
  width: 0;
}

.table-row {
  display: flex;
  justify-content: space-between;
  padding: 0.6rem 0.9rem;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  width: 100%;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: #ffffff;
  align-items: center;
}

.buttons-wrapper {
  display: flex;
  align-items: center;
  justify-content: end;
  gap: 0.3rem;
}

.btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 1.2rem;
  height: 1.2rem;
  cursor: pointer;
}

.btn.close {
  background: radial-gradient(217.5% 217.5% at 50% 50%, rgba(106, 28, 28, 0.5) 0%, #d03737 100%);
  border-radius: 5px;
}

.btn.close:hover {
  background: radial-gradient(217.5% 217.5% at 50% 50%, rgba(106, 28, 28, 0.7) 0%, #d03737 100%);
}

.btn {
  transition: all 0.1s ease-in-out;
}

.btn:active {
  transform: scale(0.93);
}

.status {
  display: flex;
  align-items: center;
  justify-content: center;
}

.status.pending .box {
  color: #d78024;
  background: rgba(215, 128, 36, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}

.status.completed .box {
  color: #1f8a43;
  background: rgba(31, 138, 67, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}

.status.cancelled .box {
  color: #eb3333;
  background: rgba(235, 51, 51, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}

.status.unknown .box {
  color: #888888;
  background: rgba(136, 136, 136, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}
</style>
