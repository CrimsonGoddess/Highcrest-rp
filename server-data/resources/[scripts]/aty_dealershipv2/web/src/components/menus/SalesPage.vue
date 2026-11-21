<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { sales, locales } = storeToRefs(menuData)
</script>

<template>
  <div class="table">
    <div class="table-header">
      <div class="tab-item">{{ locales.vehicle }}</div>
      <div class="tab-item">{{ locales.payment_type }}</div>
      <div class="tab-item">{{ locales.amount_paid }}</div>
      <div class="tab-item">{{ locales.date }}</div>
    </div>

    <div class="table-content">
      <div class="table-row" v-for="value in sales" :key="value.id">
        <div class="tab-item">{{ value.label }}</div>
        <div class="tab-item">{{ value.paymentType }}</div>
        <div class="tab-item">
          {{ value.price.toLocaleString('en-US', { style: 'currency', currency: 'USD' }) }}
        </div>
        <div class="tab-item">{{ value.date }}</div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.table {
  width: 100%;
  height: 100%;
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
  width: 25%;
  text-align: center;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.tab-item:first-child {
  text-align: left;
}

.tab-item:last-child {
  text-align: right;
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
  padding: 0.7rem 0.9rem;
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
