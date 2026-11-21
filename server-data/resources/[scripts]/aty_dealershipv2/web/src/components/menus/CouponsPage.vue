<script setup>
import { useMenuData } from '@/stores/data'
import { fetchNui } from '@/utils'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { coupons, locales } = storeToRefs(menuData)

const formatDuration = (endTime) => {
  const now = Math.floor(Date.now() / 1000)
  const diff = endTime - now
  if (diff <= 0) return 'Expired'
  const hours = Math.floor(diff / 3600)
  return `${hours}h`
}

const setDeletePopup = (code) => {
  menuData.setPopupData({
    active: true,
    title: locales.value['confirmation_title'],
    description: locales.value['delete_coupon_confirm'],
    button: {
      label: locales.value['confirm'],
      action: async () => {
        let resp = await fetchNui('deleteCoupon', {
          code
        })

        if (resp) {
          menuData.setCoupons(resp)
        }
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
</script>

<template>
  <div class="table">
    <div class="table-header">
      <div class="tab-item">{{ locales['coupon_code'] || 'Code' }}</div>
      <div class="tab-item">{{ locales['percentage'] || 'Percentage' }}</div>
      <div class="tab-item">{{ locales['limit'] || 'Limit' }}</div>
      <div class="tab-item">{{ locales['expiry'] || 'Expiry' }}</div>
      <div class="tab-item"></div>
    </div>

    <div class="table-content">
      <div v-for="coupon in Object.values(coupons)" :key="coupon.code" class="table-row">
        <div class="tab-item code-text">{{ coupon.code }}</div>
        <div class="tab-item">
          <div class="badge-box percentage">{{ coupon.percentage }}% OFF</div>
        </div>
        <div class="tab-item">
          <div class="badge-box limit">{{ coupon.limit }} Left</div>
        </div>
        <div
          class="tab-item status"
          :class="{ expired: formatDuration(coupon.endTime) === 'Expired' }"
        >
          <div class="box">{{ formatDuration(coupon.endTime) }}</div>
        </div>
        <div class="tab-item">
          <div class="buttons-wrapper">
            <div class="delete-btn" @click="setDeletePopup(coupon.code)">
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
      <div v-if="Object.keys(coupons).length === 0" class="empty-state">
        No active coupons found.
      </div>
    </div>
  </div>
</template>

<style scoped>
.table {
  width: 100%;
  height: 100%;
  padding-bottom: 2rem;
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

.tab-item {
  width: 18.75%;
  text-align: center;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.tab-item:first-child {
  width: 25%;
  text-align: left;
}

.code-text {
  font-weight: 600;
  letter-spacing: 0.5px;
}

.badge-box {
  padding: 0.2rem 0.5rem;
  border-radius: 5px;
  width: fit-content;
  margin: 0 auto;
  font-weight: 500;
}

.badge-box.percentage {
  color: #ffffff;
  background: rgba(255, 255, 255, 0.1);
}

.badge-box.limit {
  color: rgba(255, 255, 255, 0.7);
  background: rgba(255, 255, 255, 0.05);
}

.status {
  display: flex;
  align-items: center;
  justify-content: center;
}

.status .box {
  color: #1f8a43;
  background: rgba(31, 138, 67, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}

.status.expired .box {
  color: #eb3333;
  background: rgba(235, 51, 51, 0.1);
}

.buttons-wrapper {
  display: flex;
  align-items: center;
  justify-content: end;
}

.delete-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 1.2rem;
  height: 1.2rem;
  cursor: pointer;
  background: radial-gradient(217.5% 217.5% at 50% 50%, rgba(106, 28, 28, 0.5) 0%, #d03737 100%);
  border-radius: 5px;
  transition: all 0.1s ease-in-out;
}

.delete-btn:hover {
  background: radial-gradient(217.5% 217.5% at 50% 50%, rgba(106, 28, 28, 0.7) 0%, #d03737 100%);
}

.delete-btn:active {
  transform: scale(0.93);
}

.empty-state {
  text-align: center;
  padding: 2rem;
  color: rgba(255, 255, 255, 0.3);
  font-family: 'Poppins';
  font-style: italic;
}
</style>
