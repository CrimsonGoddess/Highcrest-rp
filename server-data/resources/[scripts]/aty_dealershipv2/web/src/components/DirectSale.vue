<script setup>
import SearchIcon from '@/assets/search.svg'
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { computed, ref, watch } from 'vue'
import { fetchNui } from '@/utils'

const menuData = useMenuData()
const { directSaleVehicles, locales } = storeToRefs(menuData)

let searchQuery = ref('')
let currentPage = ref(1)
const itemsPerPage = 8

let filteredVehicles = computed(() => {
  if (!searchQuery.value) return directSaleVehicles.value
  const query = searchQuery.value.toLowerCase()
  return directSaleVehicles.value.filter(
    (v) =>
      v.label.toLowerCase().includes(query) ||
      (v.name && v.name.toLowerCase().includes(query)) ||
      v.model.toLowerCase().includes(query)
  )
})

const paginatedVehicles = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage
  const end = start + itemsPerPage
  return filteredVehicles.value.slice(start, end)
})

const totalPages = computed(() => {
  return Math.ceil(filteredVehicles.value.length / itemsPerPage)
})

const nextPage = () => {
  if (currentPage.value < totalPages.value) {
    currentPage.value++
  }
}

const prevPage = () => {
  if (currentPage.value > 1) {
    currentPage.value--
  }
}

watch(searchQuery, () => {
  currentPage.value = 1
})

const openAction = async (type, vehicle) => {
  // Fetch nearby players first
  let nearbyPlayers = (await fetchNui('getNearbyPlayers')) || []

  // Format players for dropdown
  let playerOptions = nearbyPlayers.map((p) => ({
    value: p.id,
    label: `[${p.id}] ${p.name}`
  }))

  if (playerOptions.length === 0) {
    // For testing, maybe allow manual entry or show empty
    playerOptions = [{ value: 0, label: 'No players nearby' }]
  }

  // Colors mapping (simplified)
  let colors = [
    { value: 'black', label: 'Black' },
    { value: 'white', label: 'White' },
    { value: 'red', label: 'Red' },
    { value: 'blue', label: 'Blue' },
    { value: 'green', label: 'Green' }
  ]

  let inputs = [
    {
      id: 'targetId',
      title: 'Select Player',
      type: 'dropdown',
      placeholder: 'Select Player',
      value: playerOptions[0],
      options: playerOptions
    },
    {
      id: 'color',
      title: 'Color',
      type: 'dropdown',
      placeholder: 'Select Color',
      value: colors[0],
      options: colors
    }
  ]

  if (type === 'sell') {
    inputs.push({
      id: 'paymentMethod',
      title: 'Payment Method',
      type: 'dropdown',
      placeholder: 'Select Method',
      value: { value: 'cash', label: 'Cash' },
      options: [
        { value: 'cash', label: 'Cash' },
        { value: 'bank', label: 'Bank' },
        { value: 'installments', label: 'Installments' }
      ]
    })
    inputs.push({
      id: 'months',
      title: `Installment Months (Max ${menuData.maxInstallmentMonths})`,
      type: 'number',
      placeholder: '12',
      value: 12
    })
  }

  menuData.setPopupData({
    active: true,
    title: type === 'sell' ? 'Direct Sale' : 'Test Drive',
    description: `Offer ${vehicle.label} to player`,
    inputs: inputs,
    button: {
      label: 'Send Offer',
      action: async (response) => {
        let data = {}
        response.forEach((r) => (data[r.id] = r.value))

        const success = await fetchNui('sendDirectOffer', {
          targetId: data.targetId,
          vehicleModel: vehicle.model,
          type: type,
          price: vehicle.price,
          shopName: menuData.shop?.name || '',
          color: data.color,
          paymentMethod: data.paymentMethod,
          months: Math.min(Math.max(parseInt(data.months) || 0, 0), menuData.maxInstallmentMonths)
        })

        menuData.closePopup()

        if (success) {
          // Show waiting popup
          menuData.setPopupData({
            active: true,
            title: 'Direct Sale',
            description: 'Waiting for buyer response...',
            inputs: [],
            button: null,
            secondaryButton: null
          })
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
</script>

<template>
  <div class="direct-sale-menu">
    <div class="header">
      <div class="title-wrapper">
        <div class="text-wrapper">
          <div class="title"><span>Direct</span> <span>Sale</span></div>
          <div class="subtitle">Manage Direct Sales & Test Drives</div>
        </div>
      </div>

      <div class="buttons-wrapper">
        <div class="close-btn" @click="menuData.closeMenu()">
          <svg
            width="14"
            height="14"
            viewBox="0 0 14 14"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              d="M1 13L13 1M1 1L13 13"
              stroke="white"
              stroke-opacity="0.3"
              stroke-width="1.5"
              stroke-linecap="round"
              stroke-linejoin="round"
            />
          </svg>
        </div>
      </div>
    </div>

    <div class="content-wrapper">
      <div class="content">
        <div class="search-box">
          <div class="icon"><img :src="SearchIcon" alt="Search Icon" /></div>
          <input type="text" placeholder="Search vehicle..." v-model="searchQuery" />
        </div>

        <div class="table">
          <div class="table-header">
            <div class="tab-item" style="width: 12%">{{ locales['image'] || 'Image' }}</div>
            <div class="tab-item" style="width: 15%">Model</div>
            <div class="tab-item" style="width: 25%">Label</div>
            <div class="tab-item" style="width: 10%">Stock</div>
            <div class="tab-item" style="width: 13%">Price</div>
            <div class="tab-item" style="width: 25%">Actions</div>
          </div>

          <div class="table-content">
            <div class="table-row" v-for="vehicle in paginatedVehicles" :key="vehicle.model">
              <div class="tab-item" style="width: 12%">
                <img
                  :src="`https://docs.fivem.net/vehicles/${vehicle.model}.webp`"
                  alt="Vehicle Image"
                  class="veh-image"
                  @error="(e) => (e.target.src = 'https://docs.fivem.net/vehicles/placeholder.webp')"
                />
              </div>
              <div class="tab-item" style="width: 15%">{{ vehicle.model }}</div>
              <div class="tab-item" style="width: 25%">{{ vehicle.label }} {{ vehicle.name || '' }}</div>
              <div class="tab-item" style="width: 10%">{{ vehicle.stock }}</div>
              <div class="tab-item" style="width: 13%">${{ vehicle.price.toLocaleString() }}</div>
              <div class="tab-item actions" style="width: 25%">
                <div class="btn sell" @click="openAction('sell', vehicle)">Sell</div>
                <div class="btn test" @click="openAction('test_drive', vehicle)">Test Drive</div>
              </div>
            </div>
          </div>

          <!-- Pagination Controls -->
          <div class="pagination-wrapper" v-if="totalPages > 1">
            <div class="page-btn" :class="{ disabled: currentPage === 1 }" @click="prevPage">
              &lt;
            </div>
            <div class="page-info">
              {{ locales['page'] || 'Page' }} {{ currentPage }} / {{ totalPages }}
              <span class="total-results">({{ filteredVehicles.length }} {{ locales['results'] || 'results' }})</span>
            </div>
            <div class="page-btn" :class="{ disabled: currentPage === totalPages }" @click="nextPage">
              &gt;
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.direct-sale-menu {
  position: absolute;
  left: 50%;
  top: 50%;
  transform: translate(-50%, -50%);
  background: var(--background-primary);
  border-radius: 10px;
  height: 56vh;
  width: 50vw;
  display: flex;
  flex-direction: column;
}

.header {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 1.5rem;
  padding-bottom: 1rem;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.title span:first-child {
  font-family: 'Poppins';
  font-weight: 700;
  font-size: 1.1rem;
  color: #fff;
}

.title span:last-child {
  font-family: 'Christopher';
  font-weight: 500;
  font-size: 2rem;
  color: var(--primary-color);
}

.subtitle {
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.5);
}

.content-wrapper {
  padding: 1.5rem;
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.content {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-height: 0;
}

.search-box {
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  border-radius: 5px;
  padding: 0 0.8rem;
  margin-bottom: 1rem;
  height: 2.6rem;
}

.search-box input {
  background: transparent;
  border: none;
  outline: none;
  color: white;
  width: 100%;
  margin-left: 0.5rem;
}

.table {
  width: 100%;
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-height: 0;
}

.table-header {
  display: flex;
  background: rgba(255, 255, 255, 0.02);
  padding: 0.8rem;
  border-radius: 5px;
  margin-bottom: 0.5rem;
}

.tab-item {
  width: 20%;
  text-align: center;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.7);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.table-content {
  overflow-y: auto;
  flex: 1;
}

.table-content::-webkit-scrollbar {
  width: 0;
  height: 0;
}

.table-row {
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.02);
  padding: 0.6rem 0.8rem;
  border-radius: 5px;
  margin-bottom: 0.4rem;
  transition: all 0.2s ease;
}

.table-row:hover {
  background: rgba(255, 255, 255, 0.04);
}

.table-row .tab-item {
  color: #fff;
}

.veh-image {
  width: 3.5rem;
  height: 2.2rem;
  object-fit: contain;
  filter: drop-shadow(0 0 5px rgba(255, 255, 255, 0.1));
}

.actions {
  display: flex;
  gap: 0.3rem;
  justify-content: center;
}

.btn {
  padding: 0.4rem 0.6rem;
  border-radius: 5px;
  cursor: pointer;
  font-size: 0.75rem;
  transition: all 0.2s;
  font-weight: 500;
  min-width: 4rem;
}

.btn.sell {
  background: var(--primary-color-01);
  color: var(--primary-color);
  border: 1px solid var(--primary-color);
}

.btn.sell:hover {
  background: var(--primary-color-02);
}

.btn.test {
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.btn.test:hover {
  background: rgba(255, 255, 255, 0.2);
}

.pagination-wrapper {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 1.5rem;
  padding-top: 1rem;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.6);
  border-top: 1px solid rgba(255, 255, 255, 0.05);
}

.page-btn {
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.1);
  border-radius: 4px;
  width: 1.8rem;
  height: 1.8rem;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s ease;
  user-select: none;
}

.page-btn:hover:not(.disabled) {
  background: var(--primary-color-01);
  color: var(--primary-color);
  border-color: var(--primary-color);
}

.page-btn.disabled {
  opacity: 0.3;
  cursor: not-allowed;
}

.total-results {
  font-size: 0.8rem;
  margin-left: 0.5rem;
  color: rgba(255, 255, 255, 0.3);
}

.close-btn {
  cursor: pointer;
  padding: 0.5rem;
  transition: opacity 0.2s;
}

.close-btn:hover {
  opacity: 0.7;
}
</style>
