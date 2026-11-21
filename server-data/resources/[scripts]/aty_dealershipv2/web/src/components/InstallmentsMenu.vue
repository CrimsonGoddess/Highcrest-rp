<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { computed, ref } from 'vue'
import { fetchNui } from '@/utils'

const menuData = useMenuData()
const { installments, locales } = storeToRefs(menuData)

const expandedId = ref(null)

const toggleExpand = (id) => {
  expandedId.value = expandedId.value === id ? null : id
}

// Accordion animation hooks (handles height:auto smoothly)
const onEnter = (el) => {
  el.style.maxHeight = '0'
  el.style.opacity = '0'
  el.style.overflow = 'hidden'
  requestAnimationFrame(() => {
    el.style.transition = 'max-height 0.3s cubic-bezier(0.4,0,0.2,1), opacity 0.25s ease'
    el.style.maxHeight = el.scrollHeight + 'px'
    el.style.opacity = '1'
  })
}

const onAfterEnter = (el) => {
  el.style.maxHeight = 'none'
  el.style.overflow = ''
}

const onLeave = (el) => {
  el.style.overflow = 'hidden'
  el.style.maxHeight = el.scrollHeight + 'px'
  requestAnimationFrame(() => {
    el.style.transition = 'max-height 0.25s cubic-bezier(0.4,0,0.2,1), opacity 0.2s ease'
    el.style.maxHeight = '0'
    el.style.opacity = '0'
  })
}

const getItemDetails = (item) => {
  const totalMonths = Math.ceil(item.total_amount / item.monthly_payment)
  const paidMonths = totalMonths - Math.ceil(item.remaining_amount / item.monthly_payment)
  return { totalMonths, paidMonths, remainingMonths: totalMonths - paidMonths }
}

const totalDebt = computed(() => {
  if (!Array.isArray(installments.value)) return 0
  return installments.value.reduce((acc, curr) => acc + curr.remaining_amount, 0)
})

const payInstallment = async (installment) => {
  const resp = await fetchNui('payInstallment', {
    id: installment.id,
    amount: installment.monthly_payment,
    type: 'monthly'
  })
  if (resp) menuData.updateInstallment(installment.id, resp)
}

const payFull = async (installment) => {
  const resp = await fetchNui('payInstallment', {
    id: installment.id,
    amount: installment.remaining_amount,
    type: 'full'
  })
  if (resp) menuData.removeInstallment(installment.id)
}

const isOverdue = (dateString) => {
  if (!dateString) return false
  return new Date(dateString) < new Date()
}

const formatDate = (dateString) => {
  if (!dateString) return 'N/A'
  const targetDate = new Date(dateString)
  if (isNaN(targetDate.getTime())) return 'N/A'
  const now = new Date()
  const diffMs = targetDate - now
  if (diffMs < 0) return locales.value.overdue || 'Overdue'
  const diffMinutes = Math.floor(diffMs / (1000 * 60))
  const diffHours = Math.floor(diffMs / (1000 * 60 * 60))
  const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24))
  const diffMonths = Math.floor(diffDays / 30)
  if (diffMonths > 0)
    return `${diffMonths} ${diffMonths === 1 ? locales.value.month || 'month' : locales.value.months || 'months'}`
  if (diffDays > 0)
    return `${diffDays} ${diffDays === 1 ? locales.value.day || 'day' : locales.value.days || 'days'}`
  if (diffHours > 0)
    return `${diffHours} ${diffHours === 1 ? locales.value.hour || 'hour' : locales.value.hours || 'hours'}`
  if (diffMinutes > 0)
    return `${diffMinutes} ${diffMinutes === 1 ? locales.value.minute || 'minute' : locales.value.minutes || 'minutes'}`
  return locales.value.less_than_minute || 'Less than a minute'
}

const formatCurrency = (amount) => {
  return (
    amount?.toLocaleString('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0
    }) ?? '$0'
  )
}
</script>

<template>
  <div class="installments-menu">
    <div class="main-container">
      <!-- Header -->
      <div class="header">
        <div class="header-left">
          <div class="main-title">{{ locales.my_installments }}</div>
          <div class="sub-title">
            <span class="debt-count"
              >{{ installments.length }} {{ locales.active_installments || 'active' }}</span
            >
            <span class="separator">·</span>
            <span class="total-debt"
              >{{ formatCurrency(totalDebt) }} {{ locales.remaining || 'remaining' }}</span
            >
          </div>
        </div>
        <div class="close-btn" @click="menuData.closeMenu()">
          <svg width="12" height="12" viewBox="0 0 14 14" fill="none">
            <path
              d="M1 13L13 1M1 1L13 13"
              stroke="white"
              stroke-opacity="0.4"
              stroke-width="1.5"
              stroke-linecap="round"
            />
          </svg>
        </div>
      </div>

      <!-- List -->
      <div class="installments-list">
        <div class="list-body">
          <div
            class="installment-card"
            v-for="item in installments"
            :key="item.id"
            :class="{
              expanded: expandedId === item.id,
              overdue: isOverdue(item.next_payment_date)
            }"
          >
            <!-- Card Header -->
            <div class="card-header" @click="toggleExpand(item.id)">
              <div class="vehicle-info">
                <div class="vehicle-name">{{ item.vehicle_label }}</div>
                <div class="plate-badge">{{ item.plate }}</div>
                <div class="overdue-badge" v-if="isOverdue(item.next_payment_date)">
                  {{ locales.overdue || 'Overdue' }}
                </div>
                <div class="active-badge" v-else>
                  {{ locales.active || 'Active' }}
                </div>
              </div>
              <div class="header-right">
                <div class="price-preview" v-if="expandedId !== item.id">
                  {{ formatCurrency(item.remaining_amount) }}
                </div>
                <div class="expand-icon" :class="{ rotated: expandedId === item.id }">
                  <svg width="10" height="6" viewBox="0 0 12 8" fill="none">
                    <path
                      d="M1 1.5L6 6.5L11 1.5"
                      stroke="white"
                      stroke-opacity="0.5"
                      stroke-width="1.5"
                      stroke-linecap="round"
                      stroke-linejoin="round"
                    />
                  </svg>
                </div>
              </div>
            </div>

            <!-- Expanded Content -->
            <Transition
              @enter="onEnter"
              @after-enter="onAfterEnter"
              @leave="onLeave"
            >
              <div class="card-content" v-show="expandedId === item.id">
              <!-- Stats -->
              <div class="stats-grid">
                <div class="stat-item">
                  <div class="stat-label">{{ locales.recurring_payment }}</div>
                  <div class="stat-value">{{ formatCurrency(item.monthly_payment) }}</div>
                </div>
                <div class="stat-item">
                  <div class="stat-label">{{ locales.remaining_balance }}</div>
                  <div class="stat-value">{{ formatCurrency(item.remaining_amount) }}</div>
                </div>
                <div class="stat-item">
                  <div class="stat-label">{{ locales.remaining_payments }}</div>
                  <div class="stat-value">
                    {{ getItemDetails(item).paidMonths }}
                    <span class="stat-total">/ {{ getItemDetails(item).totalMonths }}</span>
                  </div>
                </div>
              </div>

              <!-- Timeline Progress Bar -->
              <div class="progress-section">
                <div class="progress-bar">
                  <div
                    class="progress-fill"
                    :style="{
                      width:
                        (getItemDetails(item).paidMonths / getItemDetails(item).totalMonths) * 100 +
                        '%'
                    }"
                  ></div>
                </div>
                <div class="progress-label">
                  <span
                    class="next-payment"
                    :class="{ overdue: isOverdue(item.next_payment_date) }"
                  >
                    <svg width="12" height="12" viewBox="0 0 14 14" fill="none">
                      <circle cx="7" cy="7" r="6" stroke="currentColor" stroke-width="1.5" />
                      <path
                        d="M7 4V7L9.5 8.5"
                        stroke="currentColor"
                        stroke-width="1.5"
                        stroke-linecap="round"
                      />
                    </svg>
                    {{
                      (locales.payment_interval_info || 'Next Payment: %s').replace(
                        '%s',
                        formatDate(item.next_payment_date)
                      )
                    }}
                  </span>
                  <span class="paid-count"
                    >{{ getItemDetails(item).paidMonths }}/{{
                      getItemDetails(item).totalMonths
                    }}
                    paid</span
                  >
                </div>
              </div>

              <!-- Actions -->
              <div class="actions-row">
                <button class="btn btn-secondary" @click.stop="payInstallment(item)">
                  {{ locales.make_payment }}
                </button>
                <button class="btn btn-primary" @click.stop="payFull(item)">
                  {{ locales.pay_in_full }}
                </button>
              </div>
              </div>
            </Transition>
          </div>

          <div v-if="installments.length === 0" class="no-data">
            <svg width="40" height="40" viewBox="0 0 24 24" fill="none" opacity="0.3">
              <path
                d="M9 12l2 2 4-4M7.835 4.697a3.42 3.42 0 001.946-.806 3.42 3.42 0 014.438 0 3.42 3.42 0 001.946.806 3.42 3.42 0 013.138 3.138 3.42 3.42 0 00.806 1.946 3.42 3.42 0 010 4.438 3.42 3.42 0 00-.806 1.946 3.42 3.42 0 01-3.138 3.138 3.42 3.42 0 00-1.946.806 3.42 3.42 0 01-4.438 0 3.42 3.42 0 00-1.946-.806 3.42 3.42 0 01-3.138-3.138 3.42 3.42 0 00-.806-1.946 3.42 3.42 0 010-4.438 3.42 3.42 0 00.806-1.946 3.42 3.42 0 013.138-3.138z"
                stroke="white"
                stroke-width="1.5"
                stroke-linecap="round"
                stroke-linejoin="round"
              />
            </svg>
            <div>{{ locales.no_active_installments }}</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.installments-menu {
  position: absolute;
  left: 50%;
  top: 50%;
  transform: translate(-50%, -50%);
  display: flex;
  justify-content: center;
  align-items: center;
}

* {
  font-family: 'Poppins';
}

.main-container {
  width: 56vw;
  max-height: 65vh;
  background: var(--background-primary);
  border-radius: 12px;
  padding: 1.8rem;
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  border: 1px solid rgba(255, 255, 255, 0.07);
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.6);
}

/* Header */
.header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
}

.main-title {
  font-family: 'Christopher' !important;
  font-size: 2.2rem;
  background: linear-gradient(
    94deg,
    var(--button-primary-start) 4%,
    var(--button-primary-end) 130%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  line-height: 1;
  margin-bottom: 0.3rem;
}

.sub-title {
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.4);
  display: flex;
  gap: 0.5rem;
  align-items: center;
}

.separator {
  opacity: 0.3;
}

.total-debt {
  color: rgba(255, 255, 255, 0.6);
}

.close-btn {
  width: 2rem;
  height: 2rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 6px;
  cursor: pointer;
  transition: background 0.15s;
  flex-shrink: 0;
}

.close-btn:hover {
  background: rgba(255, 255, 255, 0.1);
}
.close-btn:active {
  transform: scale(0.92);
}

/* Scrollable list */
.installments-list {
  flex: 1;
  overflow-y: auto;
  padding-right: 0.4rem;
}

.installments-list::-webkit-scrollbar {
  width: 3px;
}
.installments-list::-webkit-scrollbar-track {
  background: transparent;
}
.installments-list::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.08);
  border-radius: 2px;
}

.list-body {
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
}

/* Card */
.installment-card {
  background: rgba(255, 255, 255, 0.02);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 10px;
  overflow: hidden;
  transition: border-color 0.2s;
}

.installment-card:hover {
  border-color: rgba(255, 255, 255, 0.1);
}

.installment-card.overdue {
  border-color: rgba(235, 51, 51, 0.2);
}

.card-header {
  padding: 1rem 1.2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
  cursor: pointer;
}

.vehicle-info {
  display: flex;
  align-items: center;
  gap: 0.7rem;
}

.vehicle-name {
  font-family: 'Poppins';
  font-weight: 600;
  font-size: 1rem;
  color: white;
}

.plate-badge {
  font-family: 'Courier New', monospace;
  background: rgba(255, 255, 255, 0.08);
  padding: 0.15rem 0.5rem;
  border-radius: 4px;
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.7);
  letter-spacing: 1px;
}

.active-badge {
  background: rgba(40, 167, 69, 0.15);
  color: #28a745;
  padding: 0.15rem 0.6rem;
  border-radius: 20px;
  font-family: 'Poppins';
  font-size: 0.72rem;
  font-weight: 600;
}

.overdue-badge {
  background: rgba(235, 51, 51, 0.15);
  color: #eb3333;
  padding: 0.15rem 0.6rem;
  border-radius: 20px;
  font-family: 'Poppins';
  font-size: 0.72rem;
  font-weight: 600;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 0.8rem;
}

.price-preview {
  font-family: 'Poppins';
  font-weight: 600;
  font-size: 0.95rem;
  color: rgba(255, 255, 255, 0.7);
}

.expand-icon {
  transition: transform 0.2s ease;
  display: flex;
  align-items: center;
}

.expand-icon.rotated {
  transform: rotate(180deg);
}

/* Expanded */
.card-content {
  border-top: 1px solid rgba(255, 255, 255, 0.05);
  padding: 1.2rem;
  display: flex;
  flex-direction: column;
  gap: 1.2rem;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 1px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  overflow: hidden;
}

.stat-item {
  background: rgba(255, 255, 255, 0.02);
  padding: 1rem 1.2rem;
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}

.stat-label {
  font-family: 'Poppins';
  font-size: 0.7rem;
  color: rgba(255, 255, 255, 0.4);
  text-transform: uppercase;
  letter-spacing: 0.8px;
  font-weight: 500;
}

.stat-value {
  font-family: 'Outfit', sans-serif;
  font-weight: 700;
  font-size: 1.4rem;
  color: white;
}

.stat-total {
  font-size: 1rem;
  font-weight: 400;
  opacity: 0.4;
}

/* Progress */
.progress-section {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.progress-bar {
  width: 100%;
  height: 3px;
  background: rgba(255, 255, 255, 0.06);
  border-radius: 10px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: var(--primary-color);
  border-radius: 10px;
  transition: width 0.4s ease;
}

.progress-label {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.next-payment {
  display: flex;
  align-items: center;
  gap: 0.35rem;
  font-family: 'Poppins';
  font-size: 0.78rem;
  color: rgba(255, 255, 255, 0.5);
}

.next-payment.overdue {
  color: #eb3333;
}

.paid-count {
  font-family: 'Poppins';
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.3);
}

/* Buttons */
.actions-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 0.7rem;
}

.btn {
  padding: 0.7rem 1.2rem;
  border-radius: 8px;
  font-family: 'Poppins';
  font-size: 0.85rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.15s ease;
  display: flex;
  align-items: center;
  justify-content: center;
}

.btn-secondary {
  background: transparent;
  border: 1px solid rgba(255, 255, 255, 0.1);
  color: rgba(255, 255, 255, 0.8);
}

.btn-secondary:hover {
  border-color: rgba(255, 255, 255, 0.25);
  background: rgba(255, 255, 255, 0.04);
}

.btn-primary {
  background: linear-gradient(135deg, var(--button-primary-start), var(--button-primary-end));
  border: none;
  color: #000;
  font-weight: 600;
}

.btn-primary:hover {
  filter: brightness(1.1);
}

.btn-primary:active,
.btn-secondary:active {
  transform: scale(0.97);
}

/* Empty state */
.no-data {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 3rem;
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.25);
}
</style>
