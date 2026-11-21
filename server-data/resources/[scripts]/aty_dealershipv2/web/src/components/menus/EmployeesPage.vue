<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { ref, watch } from 'vue'

const menuData = useMenuData()
const { employees, ranks, locales } = storeToRefs(menuData)

const selectedEmployee = ref(null)

const openEditPopup = (employee) => {
  const rankOptions = Object.keys(ranks.value).map((key) => ({
    label: ranks.value[key].label,
    value: key
  }))

  menuData.setPopupData({
    active: true,
    title: locales.value['edit'] + ' ' + employee.name,
    description: locales.value['employee_updated'] || 'Update employee rank and commission.',
    inputs: [
      {
        id: 'rank',
        title: locales.value['rank'] || 'Rank',
        type: 'dropdown',
        options: rankOptions,
        value: { label: ranks.value[employee.rank]?.label, value: employee.rank }
      },
      {
        id: 'commission',
        title: locales.value['commission_rate'] || 'Commission Rate (%)',
        type: 'number',
        placeholder: '0',
        value: employee.commission
      }
    ],
    button: {
      label: locales.value['save'] || 'Save',
      action: async (response) => {
        const rank = response.find((i) => i.id === 'rank').value
        const commission = response.find((i) => i.id === 'commission').value

        let resp = await menuData.updateEmployee(employee.license, rank, commission)
        if (resp) {
          menuData.closePopup()
        }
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

const fireEmployee = (employee) => {
  menuData.setPopupData({
    active: true,
    title: locales.value['confirmation_title'],
    description:
      (locales.value['delete_confirmation'] || 'Are you sure?') + ' (' + employee.name + ')',
    button: {
      label: locales.value['fire'] || 'Fire',
      action: async () => {
        let resp = await menuData.fireEmployee(employee.license)
        if (resp) {
          menuData.closePopup()
        }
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

const showHistory = (employee) => {
  menuData.setViewingEmployee(employee)
}

watch(
  () => menuData.viewingEmployee,
  (newVal) => {
    selectedEmployee.value = newVal
  }
)
</script>

<template>
  <div class="employees-page">
    <div v-if="!selectedEmployee" class="employees-list scroll">
      <div v-for="employee in employees" :key="employee.license" class="employee-card">
        <div class="emp-header">
          <div class="emp-info">
            <div class="name-row">
              <span class="name">{{ employee.name }}</span>
              <span class="rank-tag">{{ ranks[employee.rank]?.label || employee.rank }}</span>
            </div>
          </div>
          <div class="actions">
            <button
              class="icon-btn"
              @click="showHistory(employee)"
              :title="locales['sales_history']"
            >
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <circle cx="12" cy="12" r="10" />
                <polyline points="12 6 12 12 16 14" />
              </svg>
            </button>
            <button class="icon-btn" @click="openEditPopup(employee)" :title="locales['edit']">
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
                <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
              </svg>
            </button>
            <button
              class="icon-btn delete"
              @click="fireEmployee(employee)"
              :title="locales['fire']"
            >
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <polyline points="3 6 5 6 21 6" />
                <path
                  d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"
                />
                <line x1="10" y1="11" x2="10" y2="17" />
                <line x1="14" y1="11" x2="14" y2="17" />
              </svg>
            </button>
          </div>
        </div>

        <div class="emp-stats">
          <div class="stat">
            <span class="label">{{ locales['commission'] }}:</span>
            <span class="value">{{ employee.commission }}%</span>
          </div>
          <div class="stat">
            <span class="label">{{ locales['sales_count'] }}:</span>
            <span class="value">{{ employee.salesCount || 0 }}</span>
          </div>
          <div class="stat highlight">
            <span class="label">{{ locales['total_earned'] }}:</span>
            <span class="value">${{ (employee.totalEarned || 0).toLocaleString() }}</span>
          </div>
        </div>
      </div>

      <div v-if="employees.length === 0" class="empty-state">
        {{ locales['no_employees'] || 'No employees hired yet.' }}
      </div>
    </div>

    <div v-else class="sales-history">
      <div class="history-list scroll">
        <table class="history-table">
          <thead>
            <tr>
              <th>{{ locales['vehicle'] }}</th>
              <th>{{ locales['price'] }}</th>
              <th>{{ locales['commission'] }}</th>
              <th>{{ locales['buyer'] }}</th>
              <th>{{ locales['date'] }}</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="(sale, index) in selectedEmployee.sales" :key="index">
              <td>{{ sale.vehicle }}</td>
              <td>${{ (sale.price || 0).toLocaleString() }}</td>
              <td>${{ (sale.commission || 0).toLocaleString() }}</td>
              <td>{{ sale.buyer }}</td>
              <td>{{ sale.date }}</td>
            </tr>
          </tbody>
        </table>
        <div
          v-if="!selectedEmployee.sales || selectedEmployee.sales.length === 0"
          class="empty-history"
        >
          {{ locales['no_sales_yet'] || 'No sales recorded yet.' }}
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.employees-page {
  height: 100%;
}

.employees-list {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 1rem;
  padding-right: 0.5rem;
}

.employee-card {
  background: #ffffff05;
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0 0 26.4px #ffffff0a;
  border-radius: 6px;
  padding: 1.2rem;
  display: flex;
  flex-direction: column;
  gap: 1.2rem;
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
}

.employee-card::after {
  content: '';
  position: absolute;
  top: 0;
  right: 0;
  width: 100px;
  height: 100px;
  background: radial-gradient(circle at top right, var(--primary-color-01), transparent 70%);
  opacity: 0.5;
  pointer-events: none;
}

.emp-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.name-row {
  display: flex;
  align-items: center;
  gap: 0.8rem;
}

.name {
  font-family: 'Poppins', sans-serif;
  font-weight: 600;
  font-size: 1rem;
  color: #fff;
  letter-spacing: 0.2px;
}

.rank-tag {
  font-size: 0.65rem;
  padding: 0.2rem 0.5rem;
  background: var(--primary-color-01);
  color: var(--primary-color);
  border-radius: 4px;
  text-transform: uppercase;
  font-weight: 500;
  line-height: 100%;
}

.actions {
  display: flex;
  gap: 0.2rem;
}

.icon-btn {
  background: transparent;
  border: none;
  border-radius: 6px;
  padding: 0.5rem;
  cursor: pointer;
  color: rgba(255, 255, 255, 0.25);
  transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
  display: flex;
  align-items: center;
  justify-content: center;
}

.icon-btn:hover {
  background: rgba(255, 255, 255, 0.05);
  color: #fff;
  transform: scale(1.1);
}

.icon-btn.delete:hover {
  background: rgba(244, 67, 54, 0.1);
  color: #f44336;
}

.emp-stats {
  display: flex;
  justify-content: space-between;
  padding-top: 0.8rem;
  border-top: 1px dashed rgba(255, 255, 255, 0.06);
}

.stat {
  display: flex;
  flex-direction: column;
  gap: 0.2rem;
}

.stat.highlight .value {
  color: var(--primary-color);
  text-shadow: 0 0 10px var(--primary-color-03);
}

.stat .label {
  font-size: 0.6rem;
  color: rgba(255, 255, 255, 0.25);
  font-weight: 500;
}

.stat .value {
  font-size: 0.85rem;
  font-weight: 600;
  color: rgba(255, 255, 255, 0.9);
}

/* History Styles */
.sales-history {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  height: 100%;
}

.history-list {
  flex: 1;
}

.history-table {
  width: 100%;
  border-collapse: collapse;
}

.history-table th {
  text-align: left;
  padding: 0.8rem;
  color: rgba(255, 255, 255, 0.4);
  font-size: 0.8rem;
  text-transform: uppercase;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.history-table td {
  padding: 0.8rem;
  color: #fff;
  font-size: 0.9rem;
  border-bottom: 1px solid rgba(255, 255, 255, 0.05);
}

.empty-state,
.empty-history {
  text-align: center;
  color: rgba(255, 255, 255, 0.3);
  margin-top: 2rem;
  font-style: italic;
  font-family: 'Poppins', sans-serif;
  grid-column: span 2;
  width: 100%;
}

.scroll {
  overflow-y: auto;
}

.scroll::-webkit-scrollbar {
  width: 4px;
}

.scroll::-webkit-scrollbar-thumb {
  background: var(--primary-color);
  border-radius: 10px;
}
</style>
