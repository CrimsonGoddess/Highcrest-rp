<script setup>
import SearchIcon from '@/assets/search.svg'
import PenIcon from '@/assets/pen-icon.svg'
import BuyIcon from '@/assets/buy-icon.svg'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { computed, ref, watch } from 'vue'
import { fetchNui } from '@/utils'

const menuData = useMenuData()
const { locales } = storeToRefs(menuData)

let searchQuery = ref('')
let currentPage = ref(1)
const itemsPerPage = 20

const isInCart = (model) => menuData.cart.some((item) => item.model === model)
const cartQuantity = (model) => {
  const item = menuData.cart.find((i) => i.model === model)
  return item ? item.quantity : 0
}

const addToCartPopup = (vehicle) => {
  menuData.setPopupData({
    active: true,
    title: locales.value['add_to_cart'] || 'Add to Cart',
    description: `${vehicle.label} — ${locales.value['current_stock'] || 'Current Stock'}: ${vehicle.stock}`,
    currentValue:
      menuData.cart.length > 0 ? `${menuData.cartItemCount} / ${menuData.maxCartItems}` : null,
    currentValueTitle: menuData.cart.length > 0 ? locales.value['cart_capacity'] || 'Cart' : null,
    inputs: [
      {
        id: 'quantity',
        title: locales.value['quantity'] || 'Quantity',
        type: 'number',
        placeholder: '1'
      }
    ],
    button: {
      label: locales.value['add_to_cart'] || 'Add to Cart',
      action: (response) => {
        const quantity = response.find((i) => i.id === 'quantity')?.value
        if (!quantity || quantity <= 0) {
          fetchNui('notify', {
            message: locales.value['invalid_quantity'] || 'Invalid quantity',
            type: 'error'
          })
          return
        }
        const success = menuData.addToCart(vehicle, quantity)
        if (!success) {
          fetchNui('notify', {
            message: (
              locales.value['cart_limit_reached'] || 'Cart limit reached. Max %s vehicles.'
            ).replace('%s', menuData.maxCartItems),
            type: 'error'
          })
          return
        }
        menuData.closePopup()
        fetchNui('notify', {
          message: `${vehicle.label} ${locales.value['added_to_cart'] || 'added to cart'}`,
          type: 'success'
        })
      }
    },
    secondaryButton: {
      label: locales.value['cancel'],
      action: () => menuData.closePopup()
    }
  })
}

let vehicles = computed(() => menuData.getVehicleList)

let filteredVehicles = computed(() => {
  if (!searchQuery.value) {
    return vehicles.value
  }
  return vehicles.value.filter(
    (vehicle) =>
      vehicle.label.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      vehicle.model.toLowerCase().includes(searchQuery.value.toLowerCase())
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

const getDiscountData = (vehicle) => {
  return menuData.getIsVehicleDiscountedAndPrice(vehicle)
}

const isActiveDiscount = (discount) => {
  return getDiscountData({ discount }).hasDiscount
}

const formatCurrency = (amount) => {
  return amount.toLocaleString('en-US', { style: 'currency', currency: 'USD' })
}

const setPopup = (type, value) => {
  if (type === 'edit') {
    menuData.setPopupData({
      active: true,
      title: locales.value['edit_price'],
      description: locales.value['edit_description'],
      currentValue: formatCurrency(value.sellingPrice),
      currentValueTitle: locales.value['edit_current'],
      inputs: [
        {
          id: 'new-price',
          title: locales.value['edit_new'],
          type: 'number',
          placeholder: locales.value['edit_placeholder']
        }
      ],
      button: {
        label: locales.value['edit_button'],
        action: (response) => {
          let newPrice = response.find((input) => input.id === 'new-price').value

          if (newPrice && newPrice > 0) {
            menuData.editVehiclePrice(value.model, newPrice)
            menuData.closePopup()
          } else {
            fetchNui('notify', { message: locales.value['edit_invalid'], type: 'error' })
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
  } else if (type === 'discount') {
    menuData.setPopupData({
      active: true,
      title: locales.value['set_discount'] || 'Set Discount',
      description: locales.value['set_discount_desc'] || 'Configure discount for this vehicle.',
      inputs: [
        {
          id: 'percentage',
          title: locales.value['discount_percentage'] || 'Percentage %',
          type: 'number',
          placeholder: '10'
        },
        {
          id: 'duration',
          title: locales.value['expiry'] || 'Duration (Hours)',
          type: 'number',
          placeholder: '24'
        },
        {
          id: 'limit',
          title: locales.value['usage_limit'] || 'Usage Limit',
          type: 'number',
          placeholder: '5'
        }
      ],
      button: {
        label: locales.value['set_discount'] || 'Set Discount',
        action: async (response) => {
          let percentage = response.find((input) => input.id === 'percentage').value
          let duration = response.find((input) => input.id === 'duration').value
          let limit = response.find((input) => input.id === 'limit').value

          if (percentage > 0 && duration > 0 && limit > 0) {
            let resp = await fetchNui('setDiscount', {
              shop: menuData.shop.name,
              model: value.model,
              percentage: percentage,
              duration: duration,
              limit: limit
            })
            if (resp) {
              menuData.setVehicles(resp)
              menuData.closePopup()
            }
          } else {
            fetchNui('notify', {
              message: locales.value['invalid_discount_data'] || 'Invalid discount data',
              type: 'error'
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
  } else if (type === 'removeDiscount') {
    menuData.setPopupData({
      active: true,
      title: locales.value['confirmation_title'],
      description: locales.value['remove_discount_confirm'],
      button: {
        label: locales.value['confirm'],
        action: async () => {
          let resp = await fetchNui('removeDiscount', {
            shop: menuData.shop.name,
            model: value.model
          })

          if (resp) {
            menuData.setVehicles(resp)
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
}

const getStatus = (stock) => {
  if (stock === 0) {
    return { class: 'cancelled' }
  } else if (stock < 5) {
    return { class: 'pending' }
  } else if (stock >= 5) {
    return { class: 'completed' }
  } else {
    return { class: 'unknown' }
  }
}
</script>

<template>
  <div class="search-box">
    <div class="icon"><img :src="SearchIcon" alt="Search Icon" /></div>
    <input type="text" :placeholder="locales['search_vehicle']" v-model="searchQuery" />
  </div>

  <div class="table">
    <div class="table-header">
      <div class="tab-item" style="width: 10%">{{ locales['image'] || 'Image' }}</div>
      <div class="tab-item" style="width: 20%">{{ locales['vehicle'] }}</div>
      <div class="tab-item" style="width: 15%">{{ locales['category'] }}</div>
      <div class="tab-item" style="width: 10%">{{ locales['stock'] }}</div>
      <div class="tab-item" style="width: 15%">{{ locales['purchase_price'] }}</div>
      <div class="tab-item" style="width: 15%">{{ locales['selling_price'] }}</div>
      <div class="tab-item" style="width: 15%"></div>
    </div>

    <div class="table-content">
      <div class="table-row" v-for="value in paginatedVehicles" :key="value.id">
        <div class="tab-item" style="width: 10%">
          <img
            :src="`https://docs.fivem.net/vehicles/${value.model}.webp`"
            alt="Vehicle Image"
            class="veh-image"
            @error="(e) => (e.target.src = 'https://docs.fivem.net/vehicles/placeholder.webp')"
          />
        </div>
        <div class="tab-item vehicle-cell" style="width: 20%">
          {{ value.label }}
          <div v-if="isActiveDiscount(value.discount)" class="discount-badge">
            -{{ value.discount.percentage }}%
          </div>
        </div>
        <div class="tab-item" style="width: 15%">{{ value.category }}</div>
        <div class="tab-item status" :class="getStatus(value.stock).class" style="width: 10%">
          <div class="box">{{ value.stock }}</div>
        </div>
        <div class="tab-item" style="width: 15%">
          {{ formatCurrency(value.price) }}
        </div>
        <div class="tab-item price-cell" style="width: 15%">
          <div v-if="isActiveDiscount(value.discount)" class="old-price">
            {{ formatCurrency(value.sellingPrice) }}
          </div>
          <div class="current-price" :class="{ discounted: isActiveDiscount(value.discount) }">
            {{ formatCurrency(getDiscountData(value).discountedPrice) }}
          </div>
        </div>
        <div class="tab-item" style="width: 15%">
          <div class="buttons-wrapper">
            <div
              v-if="isActiveDiscount(value.discount)"
              class="btn remove-discount"
              @click="setPopup('removeDiscount', value)"
            >
              <svg
                width="10"
                height="10"
                viewBox="0 0 10 10"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  d="M1 9L9 1M1 1L9 9"
                  stroke="currentColor"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                />
              </svg>
            </div>
            <div v-else class="btn discount" @click="setPopup('discount', value)">%</div>
            <div class="btn edit" @click="setPopup('edit', value)">
              <img :src="PenIcon" alt="Edit Icon" />
            </div>
            <div
              class="btn cart-add"
              :class="{ 'in-cart': isInCart(value.model) }"
              @click="addToCartPopup(value)"
              :title="
                isInCart(value.model)
                  ? `${locales['in_cart'] || 'In cart'}: ${cartQuantity(value.model)}`
                  : locales['add_to_cart'] || 'Add to Cart'
              "
            >
              <img :src="BuyIcon" alt="Buy Icon" />
              <span v-if="isInCart(value.model)" class="cart-qty-badge">{{
                cartQuantity(value.model)
              }}</span>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Pagination Controls -->
    <div class="pagination-wrapper">
      <div class="page-btn" :class="{ disabled: currentPage === 1 }" @click="prevPage">&lt;</div>
      <div class="page-info">
        {{ locales['page'] || 'Page' }} {{ currentPage }} / {{ totalPages }}
        <span class="total-results"
          >({{ filteredVehicles.length }} {{ locales['results'] || 'results' }})</span
        >
      </div>
      <div class="page-btn" :class="{ disabled: currentPage === totalPages }" @click="nextPage">
        &gt;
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
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  overflow: hidden;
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

.table-content {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
  width: 100%;
  overflow-y: scroll;
  flex: 1;
}

.table-content::-webkit-scrollbar {
  width: 0;
}

.table-row {
  display: flex;
  justify-content: space-between;
  padding: 0.6rem 0.9rem;
  align-items: center;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  width: 100%;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: #ffffff;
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
  color: #ffffff61;
  overflow: visible !important;
}

.btn.edit {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(103, 103, 103, 0.15) 0%,
    rgba(255, 255, 255, 0.3) 100%
  );
  border-radius: 5px;
}

.btn.purchase {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(31, 138, 67, 0.15) 0%,
    rgba(49, 255, 118, 0.3) 100%
  );
  border-radius: 5px;
}

.btn.discount {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(215, 128, 36, 0.15) 0%,
    rgba(255, 201, 31, 0.3) 100%
  );
  border-radius: 5px;
}

.btn.edit:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(103, 103, 103, 0.2) 0%,
    rgba(255, 255, 255, 0.4) 100%
  );
}

.btn.purchase:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(31, 138, 67, 0.2) 0%,
    rgba(49, 255, 118, 0.4) 100%
  );
}

.btn.discount:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(215, 128, 36, 0.2) 0%,
    rgba(255, 201, 31, 0.4) 100%
  );
}

.btn {
  transition: all 0.1s ease-in-out;
}

.btn:active {
  transform: scale(0.93);
}

.vehicle-cell {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.discount-badge {
  background: #ffc107;
  color: #000;
  font-size: 0.65rem;
  font-weight: 700;
  padding: 0.1rem 0.3rem;
  border-radius: 3px;
  line-height: normal;
}

.price-cell {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  line-height: 1.1;
}

.old-price {
  font-size: 0.7rem;
  color: rgba(255, 255, 255, 0.3);
  text-decoration: line-through;
}

.current-price.discounted {
  color: #31ff76;
  font-weight: 600;
}

.btn.remove-discount {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(235, 51, 51, 0.15) 0%,
    rgba(235, 51, 51, 0.3) 100%
  );
  border-radius: 5px;
  color: #eb3333;
}

.btn.remove-discount:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(235, 51, 51, 0.2) 0%,
    rgba(235, 51, 51, 0.4) 100%
  );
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

.veh-image {
  width: 3rem;
  height: 1.8rem;
  object-fit: contain;
  filter: drop-shadow(0 0 5px rgba(255, 255, 255, 0.1));
}

.pagination-wrapper {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 1rem;
  padding-top: 0.8rem;
  font-family: 'Poppins';
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.6);
  border-top: 1px solid rgba(255, 255, 255, 0.05);
}

.page-btn {
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.1);
  border-radius: 4px;
  width: 1.6rem;
  height: 1.6rem;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s ease;
  user-select: none;
  font-size: 0.7rem;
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
  font-size: 0.75rem;
  margin-left: 0.5rem;
  color: rgba(255, 255, 255, 0.3);
}

.btn.cart-add {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(105, 255, 236, 0.1) 0%,
    rgba(105, 255, 236, 0.2) 100%
  );
  border-radius: 5px;
  color: var(--primary-color);
  position: relative;
  width: 1.4rem;
}

.btn.cart-add:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(105, 255, 236, 0.2) 0%,
    rgba(105, 255, 236, 0.4) 100%
  );
}

.btn.cart-add.in-cart {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(31, 138, 67, 0.2) 0%,
    rgba(49, 255, 118, 0.35) 100%
  );
  color: #31ff76;
}

.cart-qty-badge {
  position: absolute;
  top: -4px;
  right: -5px;
  background: var(--primary-color);
  color: #000;
  font-size: 0.5rem;
  font-weight: 700;
  border-radius: 50%;
  width: 12px;
  height: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  line-height: 1;
}
</style>
