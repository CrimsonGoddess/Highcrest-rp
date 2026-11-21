<script setup>
import { computed, ref } from 'vue'
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { cart, locales, maxCartItems, orders } = storeToRefs(menuData)

const emit = defineEmits(['close'])
const isPlacing = ref(false)

const cartTotal = computed(() => menuData.cartTotal)
const cartItemCount = computed(() => menuData.cartItemCount)

const hasActiveOrder = computed(() => {
  return orders.value.some((o) => o.status === 0 || o.status === 3)
})

const formatCurrency = (amount) => {
  return amount.toLocaleString('en-US', {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0
  })
}

const decrement = (item) => {
  if (item.quantity <= 1) {
    menuData.removeFromCart(item.model)
  } else {
    menuData.updateCartQuantity(item.model, item.quantity - 1)
  }
}

const increment = (item) => {
  menuData.updateCartQuantity(item.model, item.quantity + 1)
}

const placeOrder = async () => {
  if (isPlacing.value || cart.value.length === 0 || hasActiveOrder.value) return
  isPlacing.value = true
  await menuData.placeCartOrder()
  isPlacing.value = false
}
</script>

<template>
  <div class="popup-wrapper" @click.self="emit('close')">
    <div class="popup cart-popup">
      <!-- Header -->
      <div class="title-wrapper">
        <div class="title">{{ locales['cart'] || 'Order Cart' }}</div>
        <div class="description">
          {{ locales['cart_description'] || 'Manage your vehicle order' }}
        </div>
      </div>

      <!-- Capacity Summary (Consistency with current-value in PopUp.vue) -->
      <div class="current-value">
        <div class="title">{{ locales['cart_capacity'] || 'Capacity' }}</div>
        <div class="value" :class="{ warning: cartItemCount >= maxCartItems }">
          {{ cartItemCount }} / {{ maxCartItems }}
        </div>
      </div>

      <!-- Cart Items List -->
      <div class="items-container" v-if="cart.length > 0">
        <div class="items-list">
          <div class="cart-item" v-for="item in cart" :key="item.model">
            <div class="item-img">
              <img
                :src="`https://docs.fivem.net/vehicles/${item.model}.webp`"
                @error="(e) => (e.target.src = 'https://docs.fivem.net/vehicles/placeholder.webp')"
              />
            </div>
            <div class="item-details">
              <div class="name">{{ item.label }}</div>
              <div class="price">{{ formatCurrency(item.unitPrice) }}</div>
            </div>
            <div class="item-controls">
              <div class="qty-control">
                <button class="qty-btn" @click="decrement(item)">-</button>
                <span class="qty">{{ item.quantity }}</span>
                <button
                  class="qty-btn"
                  @click="increment(item)"
                  :disabled="cartItemCount >= maxCartItems"
                >
                  +
                </button>
              </div>
              <div class="subtotal">{{ formatCurrency(item.unitPrice * item.quantity) }}</div>
              <div class="remove-btn" @click="menuData.removeFromCart(item.model)">
                <svg width="12" height="12" viewBox="0 0 10 10" fill="none">
                  <path
                    d="M1 9L9 1M1 1L9 9"
                    stroke="#ff3b30"
                    stroke-width="1.5"
                    stroke-linecap="round"
                  />
                </svg>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Empty State -->
      <div class="cart-empty" v-else>
        {{ locales['cart_empty'] || 'Your cart is currently empty.' }}
      </div>

      <!-- Total Box (Consistent with summary-box in PopUp.vue) -->
      <div class="summary-box" v-if="cart.length > 0">
        <div class="row total">
          <span>{{ locales['total_price'] || 'Total Price' }}</span>
          <span class="value">{{ formatCurrency(cartTotal) }}</span>
        </div>
      </div>

      <!-- Active Order Warning -->
      <div class="msg error" v-if="hasActiveOrder" style="margin-top: 0.5rem">
        {{ locales['active_order_warning'] || 'You already have an active order.' }}
      </div>

      <!-- Buttons -->
      <div class="buttons-wrapper">
        <button
          class="confirm"
          :disabled="cart.length === 0 || hasActiveOrder || isPlacing"
          @click="placeOrder"
        >
          {{ isPlacing ? '...' : locales['place_order'] || 'Place Order' }}
        </button>

        <button class="delete" v-if="cart.length > 0" @click="menuData.clearCart()">
          {{ locales['clear_cart'] || 'Clear Cart' }}
        </button>

        <button class="cancel" @click="emit('close')">
          {{ locales['cancel'] || 'Close' }}
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.popup-wrapper {
  width: 100vw;
  height: 100vh;
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.7);
  z-index: 2000;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease;
}

.popup {
  padding: 1.5rem;
  background: #0c0e12;
  border-radius: 10px;
  width: 25vw;
  min-width: 400px;
  display: flex;
  flex-direction: column;
  gap: 1rem;
  box-shadow: 0 20px 50px rgba(0, 0, 0, 0.5);
  max-height: 85vh;
}

.title-wrapper .title {
  font-family: 'Poppins';
  font-weight: 600;
  font-size: 1.1rem;
  color: #ffffff;
}

.title-wrapper .description {
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.5);
}

.current-value {
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  font-family: 'Poppins';
  font-size: 0.9rem;
  padding: 0.7rem;
  display: flex;
  justify-content: space-between;
}

.current-value .title {
  color: rgba(255, 255, 255, 0.5);
}
.current-value .value {
  color: #ffffff;
  font-weight: 600;
}
.current-value .value.warning {
  color: #ff3b30;
}

/* Items List */
.items-container {
  overflow-y: auto;
  max-height: 40vh;
  padding-right: 0.5rem;
}

.items-container::-webkit-scrollbar {
  width: 4px;
}
.items-container::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
}

.items-list {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.cart-item {
  display: flex;
  align-items: center;
  gap: 0.8rem;
  background: rgba(255, 255, 255, 0.02);
  padding: 0.6rem;
  border-radius: 6px;
  border: 1px solid rgba(255, 255, 255, 0.03);
}

.item-img {
  width: 60px;
  height: 35px;
  flex-shrink: 0;
}
.item-img img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.item-details {
  flex: 1;
  min-width: 0;
}
.item-details .name {
  font-family: 'Poppins';
  font-size: 0.85rem;
  font-weight: 600;
  color: #fff;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.item-details .price {
  font-family: 'Poppins';
  font-size: 0.7rem;
  color: var(--primary-color, #69ffec);
}

.item-controls {
  display: flex;
  align-items: center;
  gap: 0.8rem;
}

.qty-control {
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 4px;
  padding: 2px;
}

.qty-btn {
  width: 20px;
  height: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: transparent;
  color: #fff;
  border: none;
  cursor: pointer;
  padding: 0;
  font-size: 1rem;
}
.qty-btn:disabled {
  opacity: 0.3;
  cursor: not-allowed;
}
.qty-btn:hover:not(:disabled) {
  background: rgba(255, 255, 255, 0.1);
}

.qty {
  font-family: 'Poppins';
  font-size: 0.8rem;
  min-width: 20px;
  text-align: center;
}

.subtotal {
  font-family: 'Poppins';
  font-size: 0.85rem;
  font-weight: 600;
  color: #fff;
  min-width: 70px;
  text-align: right;
}

.remove-btn {
  cursor: pointer;
  opacity: 0.5;
  transition: opacity 0.2s;
}
.remove-btn:hover {
  opacity: 1;
}

.cart-empty {
  padding: 2rem;
  text-align: center;
  font-family: 'Poppins';
  font-size: 0.85rem;
  color: rgba(255, 255, 255, 0.3);
}

/* Summary Box */
.summary-box {
  background: rgba(255, 255, 255, 0.01);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  padding: 1rem;
  margin-top: 0.5rem;
}

.summary-box .row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-family: 'Poppins';
}
.summary-box .row.total span {
  color: rgba(255, 255, 255, 0.5);
  font-size: 0.85rem;
}
.summary-box .row.total .value {
  color: var(--primary-color, #69ffec);
  font-weight: 700;
  font-size: 1.2rem;
}

/* Messages */
.msg {
  padding: 0.6rem;
  border-radius: 4px;
  font-family: 'Poppins';
  font-size: 0.75rem;
}
.msg.error {
  background: rgba(255, 59, 48, 0.1);
  color: #ff3b30;
  border: 1px solid rgba(255, 59, 48, 0.2);
}

/* Buttons */
.buttons-wrapper {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  margin-top: 0.5rem;
}

button {
  border-radius: 5px;
  font-family: 'Poppins';
  font-weight: 600;
  border: none;
  font-size: 0.9rem;
  cursor: pointer;
  padding: 0.8rem;
  transition: all 0.2s ease;
}

button:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

button.confirm {
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    var(--primary-color, #69ffec) 0%,
    #1a4a44 100%
  );
  color: #000;
}
button.confirm:hover:not(:disabled) {
  filter: brightness(1.1);
}

button.delete {
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    rgba(255, 59, 48, 0.4) 0%,
    rgba(255, 59, 48, 0.1) 100%
  );
  color: #ffffff;
}
button.delete:hover {
  background: rgba(255, 59, 48, 0.3);
}

button.cancel {
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    rgba(255, 255, 255, 0.1) 0%,
    rgba(134, 134, 134, 0.05) 100%
  );
  color: rgba(255, 255, 255, 0.3);
}
button.cancel:hover {
  color: #fff;
  background: rgba(255, 255, 255, 0.1);
}

/* Transitions */
.popup-fade-enter-active,
.popup-fade-leave-active {
  transition: opacity 0.3s ease;
}
.popup-fade-enter-from,
.popup-fade-leave-to {
  opacity: 0;
}
.popup-fade-enter-active .popup {
  animation: pop-in 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

@keyframes pop-in {
  from {
    transform: scale(0.9);
    opacity: 0;
  }
  to {
    transform: scale(1);
    opacity: 1;
  }
}
</style>
