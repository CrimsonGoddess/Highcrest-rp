<script setup>
import ArrowIcon from '@/assets/arrow.svg'
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { ref, watch, onMounted, computed } from 'vue'
import { fetchNui } from '@/utils'

import SpeedIcon from '@/assets/speed-icon.svg'
import AccelerationIcon from '@/assets/acceleration-icon.svg'
import HandlingIcon from '@/assets/handling-icon.svg'
import BrakeIcon from '@/assets/braking-icon.svg'
import TractionIcon from '@/assets/traction-icon.svg'
import SpecsIcon from '@/assets/specs-icon.svg'

const iconMapping = {
  speed: SpeedIcon,
  acceleration: AccelerationIcon,
  handling: HandlingIcon,
  braking: BrakeIcon,
  traction: TractionIcon,
  specs: SpecsIcon
}

const menuData = useMenuData()
const { popupData, locales } = storeToRefs(menuData)

const searchQueries = ref({})

// New refs for purchase/finance logic
const paymentMethod = ref('cash')
const isInstallment = ref(false)
const installmentCount = ref(1)
const totalAmount = ref(0)
const monthlyPayment = ref(0)
const couponCode = ref('')
const appliedCoupon = ref(null)
const couponError = ref('')

// formatCurrency placeholder
const formatCurrency = (value) => {
  if (typeof value !== 'number') value = 0
  return value.toLocaleString('en-US', {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0
  })
}

const isPlacing = ref(false)
const { cart, maxCartItems, orders } = storeToRefs(menuData)
const cartTotal = computed(() => menuData.cartTotal)
const cartItemCount = computed(() => menuData.cartItemCount)

const hasActiveOrder = computed(() => {
  return orders.value.some((o) => o.status === 0 || o.status === 3)
})

const decrement = (item) => {
  if (item.quantity <= 1) {
    menuData.removeFromCart(item.model)
    if (cart.value.length === 0) menuData.closePopup()
  } else {
    menuData.updateCartQuantity(item.model, item.quantity - 1)
  }
}

const increment = (item) => {
  menuData.updateCartQuantity(item.model, item.quantity + 1)
}

const handleCartOrder = async () => {
  if (isPlacing.value || cart.value.length === 0 || hasActiveOrder.value) return
  isPlacing.value = true
  await menuData.placeCartOrder()
  isPlacing.value = false
  menuData.closePopup()
}

const filterOptions = (options, query) => {
  if (!query) return options
  const search = query.toLowerCase()
  return options.filter(
    (o) =>
      (o.label && o.label.toLowerCase().includes(search)) ||
      (o.value && o.value.toString().toLowerCase().includes(search))
  )
}

/* --- Optional inline validation / live preview helpers ---------------------
   All of this is opt-in: a popup without `validate`, `hint` or `preview`
   behaves exactly like before. */

const touched = ref({})
const submitted = ref(false)

// The popup component stays mounted while the content is swapped,
// so clear the validation state whenever a different popup is shown.
watch(
  () => popupData.value.formId ?? popupData.value.title,
  () => {
    touched.value = {}
    submitted.value = false
    searchQueries.value = {}
  }
)

const valueOf = (input) => {
  if (!input) return null
  if (input.type === 'dropdown') return input.value?.value ?? input.value
  if (input.type === 'multi-select') {
    return (input.options || []).filter((o) => o.checked).map((o) => o.value)
  }
  return input.value
}

const inputValues = computed(() => {
  const values = {}
  ;(popupData.value.inputs || []).forEach((input) => {
    values[input.id] = valueOf(input)
  })
  return values
})

const errors = computed(() => {
  const found = {}
  ;(popupData.value.inputs || []).forEach((input) => {
    if (typeof input.validate !== 'function') return
    const message = input.validate(inputValues.value[input.id], inputValues.value)
    if (message) found[input.id] = message
  })
  return found
})

const hasErrors = computed(() => Object.keys(errors.value).length > 0)

const errorFor = (input) => {
  if (!(submitted.value || touched.value[input.id])) return null
  return errors.value[input.id] || null
}

const previewModel = computed(() => {
  const preview = popupData.value.preview
  if (!preview) return null
  if (preview.model) return preview.model
  const input = (popupData.value.inputs || []).find((i) => i.id === preview.inputId)
  const value = valueOf(input)
  return value ? String(value).toLowerCase().trim() : null
})

const canCreateOption = (input, query) => {
  if (!input.creatable || !query) return false
  const search = query.trim().toLowerCase()
  if (!search) return false
  return !(input.options || []).some(
    (o) => String(o.value).toLowerCase() === search || String(o.label || '').toLowerCase() === search
  )
}

const createOption = (input, query, event) => {
  const value = query.trim().toLowerCase().replace(/\s+/g, '')
  if (!value) return
  const option = { value, label: query.trim() }
  input.options = [option, ...(input.options || [])]
  input.value = option
  searchQueries.value[input.id] = ''
  event?.currentTarget?.closest('.categories-box')?.classList.remove('active')
}

function handleSubmit() {
  if (popupData.value.type === 'cart') {
    return handleCartOrder()
  }

  if (popupData.value.type === 'purchase' || popupData.value.type === 'finance') {
    return onConfirm()
  }

  if (!popupData.value.inputs) return popupData.value.button.action()

  submitted.value = true
  if (hasErrors.value) return

  let inputs = popupData.value.inputs
    .map((input) => {
      if (input.type === 'multi-select') {
        return {
          id: input.id,
          value: input.options.filter((option) => option.checked).map((option) => option.value)
        }
      }
      if (input.type === 'dropdown') {
        return {
          id: input.id,
          value: input.value?.value || input.value
        }
      }
      if (input.type === 'buttons') {
        return null
      }
      return {
        id: input.id,
        value: input.value
      }
    })
    .filter(Boolean)

  popupData.value.button.action(inputs)
}

function toggleDropdown(event) {
  event.currentTarget.classList.toggle('active')
}

const verifyCoupon = async () => {
  if (!couponCode.value) return
  couponError.value = ''

  try {
    const result = await fetchNui('verifyCoupon', {
      code: couponCode.value
    })

    if (result) {
      appliedCoupon.value = result
      calculateUnified()
    } else {
      appliedCoupon.value = null
      couponError.value = locales.value['invalid_coupon_code'] || 'Invalid Coupon Code'
      calculateUnified()
    }
  } catch (e) {
    console.error(e)
  }
}

const onConfirm = () => {
  if (!popupData.value.button?.action) return

  if (popupData.value.type === 'purchase') {
    const payload = {
      paymentMethod: paymentMethod.value,
      isInstallment: paymentMethod.value === 'bank' && isInstallment.value,
      installmentDuration: Math.min(
        Math.max(parseInt(installmentCount.value) || 1, 1),
        menuData.maxInstallmentMonths
      ),
      coupon: appliedCoupon.value ? appliedCoupon.value.code : null
    }
    popupData.value.button.action(payload)
  } else if (popupData.value.type === 'finance') {
    popupData.value.button.action(
      Math.min(Math.max(installmentCount.value) || 1, 1),
      menuData.maxInstallmentMonths
    )
  }
}

const calculateUnified = () => {
  if (!popupData.value?.price) return

  let price = popupData.value.price

  if (appliedCoupon.value) {
    price = Math.floor(price * (1 - appliedCoupon.value.percentage / 100))
  }

  if (paymentMethod.value === 'bank' && isInstallment.value) {
    const count = Math.min(Math.max(installmentCount.value, 1), menuData.maxInstallmentMonths)
    const interestRate = 0.05
    const interestAmount = price * interestRate
    const finalAmount = price + interestAmount

    totalAmount.value = finalAmount
    monthlyPayment.value = Math.ceil(finalAmount / count)
  } else {
    totalAmount.value = price
    monthlyPayment.value = 0
  }
}

const calculateFinance = () => {
  if (!popupData.value?.price) return

  const price = popupData.value.price
  const count = Math.min(Math.max(installmentCount.value, 1), menuData.maxInstallmentMonths)

  const interestRate = 0.05
  const interestAmount = price * interestRate
  const finalAmount = price + interestAmount

  totalAmount.value = finalAmount
  monthlyPayment.value = Math.ceil(finalAmount / count)
}

watch([paymentMethod, isInstallment, installmentCount, appliedCoupon], () => {
  if (popupData.value.type === 'purchase') {
    calculateUnified()
  }
})

watch(installmentCount, (newVal) => {
  if (newVal > menuData.maxInstallmentMonths) {
    installmentCount.value = menuData.maxInstallmentMonths
  }
  if (newVal < 1 && isInstallment.value) {
    installmentCount.value = 1
  }
})

onMounted(() => {
  if (popupData.value.type === 'finance' || popupData.value.type === 'purchase') {
    calculateFinance()
    calculateUnified()
  }
})
</script>

<template>
  <div class="popup-wrapper" @click.self="menuData.closePopup()">
    <div
      class="popup"
      :class="{ 'cart-layout': popupData.type === 'cart', 'wide-layout': popupData.wide }"
    >
      <div class="title-wrapper">
        <div class="title">{{ popupData.title }}</div>
        <div class="description">{{ popupData.description }}</div>
      </div>

      <div class="current-value" v-if="popupData.currentValue">
        <div class="title">{{ popupData.currentValueTitle }}</div>
        <div class="value">{{ popupData.currentValue }}</div>
      </div>

      <!-- Optional read-only detail rows (delete confirmations, summaries...) -->
      <div class="current-value" v-for="row in popupData.infoRows || []" :key="row.title">
        <div class="title">{{ row.title }}</div>
        <div class="value">{{ row.value }}</div>
      </div>

      <!-- Optional live vehicle preview -->
      <div class="vehicle-preview" v-if="popupData.preview">
        <img
          v-if="previewModel"
          :src="`https://docs.fivem.net/vehicles/${previewModel}.webp`"
          alt="Vehicle Preview"
          @error="(e) => (e.target.src = 'https://docs.fivem.net/vehicles/placeholder.webp')"
        />
        <div class="preview-empty" v-else>{{ popupData.preview.emptyText || '—' }}</div>
        <div
          class="preview-status"
          v-if="popupData.preview.text"
          :class="popupData.preview.state || 'idle'"
        >
          {{ popupData.preview.text }}
        </div>
      </div>

      <div class="current-value" v-if="popupData.type === 'cart'">
        <div class="title">{{ locales['cart_capacity'] || 'Capacity' }}</div>
        <div class="value">{{ cartItemCount }} / {{ maxCartItems }}</div>
      </div>

      <!-- Custom Content for Purchase/Finance/Cart -->
      <div
        class="popup-description"
        v-if="
          popupData.type === 'purchase' || popupData.type === 'finance' || popupData.type === 'cart'
        "
      >
        <!-- Cart Items List -->
        <div class="cart-content" v-if="popupData.type === 'cart'">
          <div class="items-container" v-if="cart.length > 0">
            <div class="items-list">
              <div class="cart-item" v-for="item in cart" :key="item.model">
                <div class="item-img">
                  <img
                    :src="`https://docs.fivem.net/vehicles/${item.model}.webp`"
                    @error="
                      (e) => (e.target.src = 'https://docs.fivem.net/vehicles/placeholder.webp')
                    "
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
          <div class="cart-empty" v-else>
            {{ locales['cart_empty'] || 'Your cart is currently empty.' }}
          </div>

          <div class="summary-box" v-if="cart.length > 0">
            <div class="row total">
              <span>{{ locales['total_price'] || 'Total Price' }}</span>
              <span class="value">{{ formatCurrency(cartTotal) }}</span>
            </div>
          </div>

          <div class="msg error" v-if="hasActiveOrder" style="margin-top: 0.5rem">
            {{ locales['active_order_warning'] || 'You already have an active order.' }}
          </div>
        </div>

        <div class="purchase-wizard" v-if="popupData.type === 'purchase'">
          <div class="payment-tabs">
            <div
              class="tab"
              :class="{ active: paymentMethod === 'cash' }"
              @click="paymentMethod = 'cash'"
            >
              {{ locales['cash'] || 'Cash' }}
            </div>
            <div
              class="tab"
              :class="{ active: paymentMethod === 'bank' }"
              @click="paymentMethod = 'bank'"
            >
              {{ locales['bank'] || 'Bank' }}
            </div>
          </div>

          <div class="bank-options" v-if="paymentMethod === 'bank'">
            <div class="toggle-wrapper">
              <label class="switch">
                <input type="checkbox" v-model="isInstallment" />
                <span class="slider round"></span>
              </label>
              <span class="label-text">{{
                locales['pay_with_installments'] || 'Installments'
              }}</span>
            </div>
          </div>

          <div class="clean-input-group" v-if="paymentMethod === 'bank' && isInstallment">
            <label>{{ locales['installment_duration'] || 'Duration (Months)' }}</label>
            <input
              type="number"
              v-model="installmentCount"
              min="1"
              :max="menuData.maxInstallmentMonths"
              :placeholder="locales['quantity_placeholder'] || '12'"
            />
          </div>

          <div class="clean-input-group">
            <label>{{ locales['coupon_code'] || 'Coupon Code' }}</label>
            <div class="coupon-row">
              <input
                type="text"
                v-model="couponCode"
                :placeholder="locales['search_placeholder'] || 'Enter code...'"
                :disabled="!!appliedCoupon"
              />
              <div class="action-btn" v-if="!appliedCoupon" @click="verifyCoupon">
                {{ locales['apply'] || 'Apply' }}
              </div>
              <div
                class="action-btn remove"
                v-else
                @click="(appliedCoupon = null), (couponCode = ''), calculateUnified()"
              >
                {{ locales['remove'] || 'Remove' }}
              </div>
            </div>
            <div class="msg error" v-if="couponError">{{ couponError }}</div>
            <div class="msg success" v-if="appliedCoupon">
              {{
                (locales['discount_applied'] || '%s% Discount Applied').replace(
                  '%s',
                  appliedCoupon.percentage
                )
              }}
            </div>
          </div>

          <div class="summary-box">
            <div class="row total">
              <span>{{ locales['total'] || 'Total' }}</span>
              <span class="value">{{ formatCurrency(totalAmount) }}</span>
            </div>
            <div class="row sub" v-if="monthlyPayment > 0">
              <span>{{ locales['monthly'] || 'Monthly' }}</span>
              <span class="value">{{ formatCurrency(monthlyPayment) }}</span>
            </div>
          </div>
        </div>

        <!-- Direct Sale Result Screen -->
        <div class="result-screen" v-if="popupData.type === 'directSaleResult'">
          <div class="result-icon" :class="popupData.resultData.success ? 'success' : 'rejected'">
            <svg
              v-if="popupData.resultData.success"
              width="80"
              height="80"
              viewBox="0 0 24 24"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M9 12L11 14L15 10M21 12C21 16.9706 16.9706 21 12 21C7.02944 21 3 16.9706 3 12C3 7.02944 7.02944 3 12 3C16.9706 3 21 7.02944 21 12Z"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              />
            </svg>
            <svg
              v-else
              width="80"
              height="80"
              viewBox="0 0 24 24"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M10 14L12 12M12 12L14 10M12 12L10 10M12 12L14 14M21 12C21 16.9706 16.9706 21 12 21C7.02944 21 3 16.9706 3 12C3 7.02944 7.02944 3 12 3C16.9706 3 21 7.02944 21 12Z"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              />
            </svg>
          </div>
          <div class="result-message">{{ popupData.description }}</div>
        </div>

        <!-- Legacy Calculator -->
        <div class="finance-calculator" v-if="popupData.type === 'finance'">
          <div class="input-group">
            <label
              >{{ locales['installment_count'] || 'Installment Count' }} (Max
              {{ menuData.maxInstallmentMonths }})</label
            >
            <input
              type="number"
              v-model="installmentCount"
              min="1"
              :max="menuData.maxInstallmentMonths"
              @input="calculateFinance"
              :placeholder="locales['quantity_placeholder'] || 'Ex: 12'"
            />
          </div>

          <div class="calc-results" v-if="monthlyPayment > 0">
            <div class="calc-row">
              <span>{{ locales['total_amount'] || 'Total Amount' }}:</span>
              <span class="highlight">{{ formatCurrency(totalAmount) }}</span>
            </div>
            <div class="calc-row">
              <span>{{ locales['payment_amount'] || 'Payment Amount' }}:</span>
              <span class="highlight">{{ formatCurrency(monthlyPayment) }}</span>
            </div>
          </div>
        </div>
      </div>

      <div class="form-inputs" :class="{ grid: popupData.gridInputs }" v-if="popupData.inputs">
      <template v-for="input in popupData.inputs" :key="input.id">
        <!-- Dropdown -->
        <template v-if="input.type === 'dropdown'">
          <div class="input-wrapper" :class="{ half: input.half, invalid: errorFor(input) }">
            <label>{{ input.title }}</label>
            <div class="field-hint" v-if="input.hint">{{ input.hint }}</div>
            <div
              class="categories-box"
              @click="toggleDropdown"
              :data-value="input.value?.value || (input.options && input.options[0]?.value)"
            >
              <div class="text">
                {{
                  input.value?.label || input.value || (input.options && input.options[0]?.label)
                }}
              </div>
              <div class="dropdown-box">
                <img :src="ArrowIcon" alt="Arrow Icon" />
              </div>

              <div class="items">
                <input
                  type="text"
                  class="dropdown-search"
                  :placeholder="locales['search_placeholder'] || 'Search...'"
                  v-model="searchQueries[input.id]"
                  @click.stop
                />
                <div
                  class="item create"
                  v-if="canCreateOption(input, searchQueries[input.id])"
                  @click.stop="createOption(input, searchQueries[input.id], $event)"
                >
                  + {{ (locales['create'] || 'Create') + ' "' + searchQueries[input.id] + '"' }}
                </div>
                <div
                  class="item"
                  v-for="value in filterOptions(input.options, searchQueries[input.id])"
                  :key="value.value"
                  :data-category="value.value"
                  @click.stop="
                    (input.value = value),
                      (touched[input.id] = true),
                      $event.currentTarget.closest('.categories-box').classList.remove('active')
                  "
                >
                  {{ value.label || value.value }}
                </div>
              </div>
            </div>
            <div class="msg error" v-if="errorFor(input)">{{ errorFor(input) }}</div>
          </div>
        </template>

        <!-- Multi Select -->
        <template v-else-if="input.type === 'multi-select'">
          <div class="input-wrapper">
            <label>{{ input.title }}</label>
            <div class="categories-box" @click="toggleDropdown">
              <div class="text">
                {{
                  input?.value?.length
                    ? input.value.join(', ')
                    : locales['select_placeholder'] || 'Select...'
                }}
              </div>
              <div class="dropdown-box">
                <img :src="ArrowIcon" alt="Arrow Icon" />
              </div>

              <div class="items">
                <div class="select-item" v-for="option in input.options" :key="option.value">
                  <input
                    type="checkbox"
                    :id="option.value"
                    :value="option.value"
                    :checked="option.checked"
                    v-model="option.checked"
                  />
                  <label :for="option.value"></label>
                  <label :for="option.value">{{ option.label || option.value }}</label>
                </div>
              </div>
            </div>
          </div>
        </template>

        <!-- Buttons -->
        <template v-else-if="input.type === 'buttons'">
          <div class="input-wrapper">
            <label>{{ input.title }}</label>

            <div class="categories-box" @click="toggleDropdown">
              <div class="text">
                {{
                  input?.value?.length
                    ? input.value.map((v) => v.value).join(', ')
                    : locales['select_placeholder'] || 'Select...'
                }}
              </div>
              <div class="dropdown-box">
                <img :src="ArrowIcon" alt="Arrow Icon" />
              </div>

              <div class="items">
                <div
                  :class="{ active: button.value?.x }"
                  class="btn"
                  v-for="button in input.buttons"
                  :key="button.title"
                  @click="button.action"
                >
                  <span>{{ button.title }}</span>
                  <div class="check-box" v-if="button.value?.x">
                    <svg
                      width="20"
                      height="20"
                      viewBox="0 0 20 20"
                      fill="none"
                      xmlns="http://www.w3.org/2000/svg"
                    >
                      <path
                        d="M10 0C8.02219 0 6.08879 0.58649 4.4443 1.6853C2.79981 2.78412 1.51809 4.3459 0.761209 6.17317C0.00433284 8.00043 -0.193701 10.0111 0.192152 11.9509C0.578004 13.8907 1.53041 15.6725 2.92894 17.0711C4.32746 18.4696 6.10929 19.422 8.0491 19.8079C9.98891 20.1937 11.9996 19.9957 13.8268 19.2388C15.6541 18.4819 17.2159 17.2002 18.3147 15.5557C19.4135 13.9112 20 11.9778 20 10C20 8.68678 19.7413 7.38642 19.2388 6.17317C18.7363 4.95991 17.9997 3.85752 17.0711 2.92893C16.1425 2.00035 15.0401 1.26375 13.8268 0.761205C12.6136 0.258658 11.3132 0 10 0ZM15.676 8.237L9.676 13.737C9.48604 13.9112 9.23616 14.0053 8.97848 13.9997C8.7208 13.9941 8.47524 13.8893 8.293 13.707L5.293 10.707C5.19749 10.6148 5.12131 10.5044 5.0689 10.3824C5.01649 10.2604 4.98891 10.1292 4.98775 9.9964C4.9866 9.86362 5.0119 9.73194 5.06218 9.60905C5.11246 9.48615 5.18672 9.3745 5.28061 9.28061C5.3745 9.18671 5.48615 9.11246 5.60905 9.06218C5.73195 9.0119 5.86363 8.9866 5.99641 8.98775C6.12918 8.9889 6.2604 9.01649 6.38241 9.0689C6.50441 9.12131 6.61476 9.19749 6.707 9.293L9.03 11.616L14.324 6.763C14.5195 6.58371 14.7781 6.48942 15.0431 6.50086C15.3081 6.5123 15.5577 6.62854 15.737 6.824C15.9163 7.01946 16.0106 7.27814 15.9991 7.54313C15.9877 7.80812 15.8715 8.05771 15.676 8.237Z"
                        fill="white"
                        fill-opacity="0.5"
                      />
                    </svg>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </template>

        <!-- Normal Inputs -->
        <div
          class="input-wrapper"
          v-else
          :class="{ half: input.half, invalid: errorFor(input) }"
        >
          <label :for="input.id">{{ input.title }}</label>
          <div class="field-hint" v-if="input.hint">{{ input.hint }}</div>
          <input
            v-model="input.value"
            :id="input.id"
            :placeholder="input.placeholder"
            :type="input.type"
            :maxlength="input.maxlength"
            @blur="touched[input.id] = true"
            @input="
              (event) => {
                if (input.id === 'months' && input.value > menuData.maxInstallmentMonths) {
                  input.value = menuData.maxInstallmentMonths
                }
                input.onChange && input.onChange(event.target.value)
              }
            "
          />
          <div class="msg error" v-if="errorFor(input)">{{ errorFor(input) }}</div>
        </div>
      </template>
      </div>

      <div class="optional-section" v-if="popupData.optionalSection">
        <div class="section-title" v-if="popupData.optionalSection.title">
          {{ popupData.optionalSection.title }}
        </div>
        <div class="stats-grid" v-if="Array.isArray(popupData.optionalSection.value)">
          <div
            class="stat-item"
            v-for="(item, index) in popupData.optionalSection.value"
            :key="index"
          >
            <div class="stat-icon" v-if="item.icon">
              <img v-if="iconMapping[item.icon]" :src="iconMapping[item.icon]" class="svg-icon" />
              <i v-else :class="item.icon"></i>
            </div>
            <div class="stat-details">
              <div class="stat-label">{{ item.label }}</div>
              <div class="stat-value">{{ item.text }}</div>
            </div>
          </div>
        </div>
        <div class="value" v-else>
          {{ popupData.optionalSection.value }}
        </div>
      </div>

      <div class="buttons-wrapper">
        <button
          :class="popupData.button?.danger ? 'delete' : 'confirm'"
          v-if="popupData.button"
          @click="handleSubmit"
          :disabled="
            popupData.type === 'cart' && (isPlacing || cart.length === 0 || hasActiveOrder)
          "
        >
          {{ popupData.button.label }}
        </button>
        <button
          class="delete"
          v-if="popupData.secondaryButton"
          @click="popupData.secondaryButton.action"
        >
          {{ popupData.secondaryButton.label }}
        </button>
        <button class="cancel" v-if="popupData.thirdButton" @click="popupData.thirdButton.action">
          {{ popupData.thirdButton.label }}
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.popup-wrapper {
  width: 100vw;
  height: 100vh;
  position: absolute;
  left: 50%;
  top: 50%;
  transform: translate(-50%, -50%);
  background: rgba(0, 0, 0, 0.6);
  border-radius: 10px;
  z-index: 999;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease-in-out;
}

.popup {
  padding: 1.5rem;
  background: #0c0e12;
  border-radius: 10px;
  width: 21vw;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.title-wrapper .title {
  font-family: 'Poppins';
  font-weight: 600;
  font-size: 1rem;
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
}

.optional-section {
  background: rgba(255, 255, 255, 0.01);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  padding: 1.2rem;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.optional-section .section-title {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.3);
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 1rem;
}

.stat-item {
  display: flex;
  align-items: center;
  gap: 0.8rem;
  background: rgba(255, 255, 255, 0.02);
  padding: 0.6rem;
  border-radius: 6px;
  transition: background 0.2s ease;
}

.stat-item:hover {
  background: rgba(255, 255, 255, 0.04);
}

.stat-icon {
  width: 32px;
  height: 32px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(105, 255, 236, 0.05);
  border-radius: 6px;
  color: var(--primary-color, #69ffec);
  font-size: 1rem;
}

.stat-icon .svg-icon {
  width: 18px;
  height: 18px;
  object-fit: contain;
  filter: brightness(0) saturate(100%) invert(75%) sepia(65%) saturate(1803%) hue-rotate(135deg)
    brightness(101%) contrast(101%) drop-shadow(0px 0px 5px var(--primary-color-04));
}

.stat-details {
  display: flex;
  flex-direction: column;
}

.stat-label {
  font-family: 'Poppins';
  font-size: 0.65rem;
  text-transform: uppercase;
  color: rgba(255, 255, 255, 0.4);
  margin-bottom: 1px;
}

.stat-value {
  font-family: 'Poppins';
  font-weight: 600;
  font-size: 0.85rem;
  color: #ffffff;
}

.input-wrapper {
  display: flex;
  flex-direction: column;
  gap: 0.2rem;
}

/* Inputs keep the exact same rhythm as before when `gridInputs` is off */
.form-inputs {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.form-inputs.grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 0.8rem 0.8rem;
  align-items: start;
}

.form-inputs.grid .input-wrapper {
  grid-column: span 2;
}

.form-inputs.grid .input-wrapper.half {
  grid-column: span 1;
}

.field-hint {
  font-family: 'Poppins';
  font-size: 0.7rem;
  color: rgba(255, 255, 255, 0.3);
  line-height: 1.3;
  margin-bottom: 0.1rem;
}

.input-wrapper.invalid input,
.input-wrapper.invalid .categories-box {
  border-color: rgba(255, 59, 48, 0.6);
}

/* Live vehicle preview */
.vehicle-preview {
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 0.6rem;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.4rem;
}

.vehicle-preview img {
  width: 100%;
  max-height: 6.5rem;
  object-fit: contain;
  filter: drop-shadow(0 0 12px rgba(255, 255, 255, 0.08));
}

.preview-empty {
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.2);
  padding: 1.8rem 0;
}

.preview-status {
  font-family: 'Poppins';
  font-size: 0.75rem;
  line-height: 1;
  padding: 0.25rem 0.6rem;
  border-radius: 5px;
  color: rgba(255, 255, 255, 0.5);
  background: rgba(255, 255, 255, 0.05);
}

.preview-status.valid {
  color: var(--primary-color);
  background: var(--primary-color-01);
}

.preview-status.invalid {
  color: #ff3b30;
  background: rgba(255, 59, 48, 0.1);
}

.preview-status.loading {
  color: rgba(255, 255, 255, 0.5);
}

label {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.9rem;
  color: #ffffff;
}

.input-wrapper input {
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  font-family: 'Poppins';
  font-size: 0.9rem;
  padding: 0.7rem;
  outline: none;
  color: #fff;
}

.buttons-wrapper {
  display: flex;
  gap: 0.5rem;
  flex-direction: column;
}

button {
  border-radius: 5px;
  font-family: 'Poppins';
  font-weight: 500;
  border: none;
  overflow: none;
  font-size: 0.9rem;
  cursor: pointer;
  padding: 0.7rem;
  transition: all 0.1s ease-in-out;
}

button:disabled {
  opacity: 0.5;
  cursor: not-allowed;
  filter: grayscale(1);
}

button.confirm {
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    var(--primary-color) 0%,
    var(--primary-dark-color-05) 100%
  );
  color: #ffffff;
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
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    rgba(255, 59, 48, 0.6) 0%,
    rgba(255, 59, 48, 0.2) 100%
  );
}

button.cancel {
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    rgba(255, 255, 255, 0.1) 0%,
    rgba(134, 134, 134, 0.05) 100%
  );
  color: rgba(255, 255, 255, 0.3);
}

button.confirm:hover {
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    rgb(88, 255, 233) 0%,
    var(--primary-dark-color-06) 100%
  );
}

.buttons-wrapper button.cancel:hover {
  background: radial-gradient(
    50% 146.69% at 50% 0%,
    rgba(255, 255, 255, 0.15) 0%,
    rgba(134, 134, 134, 0.1) 100%
  );
}

input[type='number']::-webkit-outer-spin-button,
input[type='number']::-webkit-inner-spin-button {
  -webkit-appearance: none;
  margin: 0;
}

.optional-section {
  width: 100%;
  padding-top: 1rem;
  display: flex;
  flex-direction: column;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.optional-section .title {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.9rem;
  color: #ffffff;
}

.optional-section .value {
  background: #0c0e12;
  border-radius: 5px;
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.9rem;
  color: var(--primary-color);
  background: var(--primary-color-01);
  padding: 0.3rem 0.6rem;
}

.optional-section .value.list-mode {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
  height: auto;
  background: transparent !important;
  box-shadow: none;
  border: none;
  padding: 0;
}

.list-item {
  display: flex;
  gap: 0.5rem;
  align-items: center;
}

.item-label {
  color: rgba(255, 255, 255, 0.5);
  font-size: 0.9rem;
  font-weight: 400;
}

.item-val {
  color: #ffffff;
  font-size: 0.95rem;
  font-weight: 500;
}

button:active {
  transform: scale(0.98);
}

.categories-box {
  background: #121418;
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0.6rem 0.8rem;
  padding-right: 0.6rem;
  position: relative;
}

.categories-box.active {
  border-radius: 5px 5px 0 0;
}

.categories-box.active .dropdown-box img {
  scale: -1;
}

.categories-box.active .items {
  display: flex;
  max-height: 20vh;
  overflow-y: scroll;
  z-index: 999;
}

.categories-box.active .items::-webkit-scrollbar {
  width: 0px;
}

.categories-box .items {
  position: absolute;
  left: -1px;
  top: 100%;
  background: #121418;
  border-radius: 0 0 5px 5px;
  padding: 0.7rem;
  width: calc(100% + 2px);
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  border-top: 0;
  display: none;
}

.select-item {
  display: flex;
  align-items: center;
}

.categories-box .items .item {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: #ffffff;
  border: 0.5px solid rgba(255, 255, 255, 0.2);
  border-radius: 5px;
  padding: 0.6rem 0.5rem;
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

.buttons {
  display: flex;
  gap: 0.4rem;
  flex-wrap: wrap;
}

.btn {
  border: 0.5px solid rgba(255, 255, 255, 0.2);
  border-radius: 5px;
  padding: 0.6rem 1rem;
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: #ffffff;
  background: none;
  outline: none;
  text-align: left;
  cursor: pointer;
  transition: all 0.1s ease-in-out;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.btn .check-box {
  display: flex;
}

.btn.active {
  background: rgba(255, 255, 255, 0.07);
}

.btn:hover {
  background: rgba(255, 255, 255, 0.05);
}

.btn:active {
  transform: scale(0.98);
}

/* Clean Tabs */
.payment-tabs {
  display: flex;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 5px;
  padding: 0.3rem;
  gap: 0.3rem;
}

.payment-tabs .tab {
  flex: 1;
  text-align: center;
  padding: 0.5rem;
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.5);
  border-radius: 3px;
  cursor: pointer;
  transition: all 0.2s;
}

.payment-tabs .tab.active {
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
  font-weight: 500;
}

/* Toggle Switch */
.toggle-wrapper {
  display: flex;
  align-items: center;
  gap: 0.8rem;
  margin: 0.5rem 0;
}
.toggle-wrapper .label-text {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: #fff;
}
.switch {
  position: relative;
  display: inline-block;
  width: 34px;
  height: 20px;
}
.switch input {
  opacity: 0;
  width: 0;
  height: 0;
}
.slider {
  position: absolute;
  cursor: pointer;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background-color: rgba(255, 255, 255, 0.1);
  transition: 0.4s;
  border-radius: 20px;
}
.slider:before {
  position: absolute;
  content: '';
  height: 14px;
  width: 14px;
  left: 3px;
  bottom: 3px;
  background-color: white;
  transition: 0.4s;
  border-radius: 50%;
}
input:checked + .slider {
  background-color: var(--primary-color);
}
input:checked + .slider:before {
  transform: translateX(14px);
}

/* Clean Inputs */
.clean-input-group {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}
.clean-input-group label {
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.6);
}
.clean-input-group input {
  background: rgba(0, 0, 0, 0.2);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 5px;
  padding: 0.6rem;
  color: #fff;
  font-family: 'Poppins';
  font-size: 0.9rem;
  outline: none;
  transition: border-color 0.2s;
}
.clean-input-group input:focus {
  border-color: var(--primary-color);
}

.coupon-row {
  display: flex;
  gap: 0.5rem;
}
.coupon-row input {
  flex: 1;
}
.action-btn {
  background: rgba(255, 255, 255, 0.1);
  padding: 0.75rem 1.3rem;
  display: flex;
  align-items: center;
  border-radius: 4px;
  font-size: 0.8rem;
  cursor: pointer;
  transition: all 0.2s;
  font-family: 'Poppins';
  height: 100%;
  color: #fff;
}
.action-btn:hover {
  background: rgba(255, 255, 255, 0.2);
}
.action-btn.remove {
  background: rgba(255, 59, 48, 0.2);
  color: #ff3b30;
}
.msg {
  font-size: 0.75rem;
  margin-top: 0.2rem;
  font-family: 'Poppins';
}
.msg.error {
  color: #ff3b30;
}
.msg.success {
  color: var(--primary-color);
}

/* Summary Box */
.summary-box {
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 5px;
  padding: 0.8rem;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  margin-top: 0.5rem;
}
.summary-box .row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-family: 'Poppins';
}
.summary-box .total {
  font-size: 1rem;
  font-weight: 600;
  color: #fff;
}
.summary-box .total .value {
  color: var(--primary-color);
}
.summary-box .sub {
  font-size: 0.85rem;
  color: rgba(255, 255, 255, 0.5);
}

/* RESTORED CHECKBOX STYLES for Multi-Select */
input[type='checkbox'] {
  display: none;
}

input[type='checkbox'] + label {
  position: relative;
  display: inline-block;
  width: 1.1rem;
  height: 1.1rem;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 3px;
  cursor: pointer;
  vertical-align: middle;
  transition: all 0.2s;
}

input[type='checkbox']:checked + label {
  background: var(--primary-color);
  border-color: var(--primary-color);
}

input[type='checkbox']:checked + label::after {
  content: '';
  position: absolute;
  left: 5px;
  top: 1px;
  width: 4px;
  height: 8px;
  border: solid white;
  border-width: 0 2px 2px 0;
  transform: rotate(45deg);
}

input[type='checkbox'] + label + label {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: #ffffff;
  font-weight: 400;
  cursor: pointer;
  vertical-align: middle;
  margin-left: 0.5rem;
}

.dropdown-search {
  width: 100%;
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.1);
  border-radius: 5px;
  padding: 0.5rem;
  color: white;
  font-family: 'Poppins';
  font-size: 0.8rem;
  margin-bottom: 0.5rem;
  outline: none;
}

.dropdown-search::placeholder {
  color: rgba(255, 255, 255, 0.3);
}

/* Unified Purchase UI Styles */
.purchase-wizard {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.payment-methods {
  display: flex;
  gap: 0.5rem;
}

.method-card {
  flex: 1;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 5px;
  padding: 1rem;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s ease;
}

.method-card:hover {
  background: rgba(255, 255, 255, 0.1);
}

.method-card.active {
  background: var(--primary-color-01);
  border-color: var(--primary-color);
  color: var(--primary-color);
}

.method-card span {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.9rem;
  color: inherit;
}

.bank-options {
  display: flex;
  align-items: center;
  padding: 0 0.5rem;
}

.checkbox-container {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  cursor: pointer;
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.8);
}

.checkbox-container input {
  display: none;
}

.checkmark {
  width: 1.2rem;
  height: 1.2rem;
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 3px;
  position: relative;
  transition: all 0.2s ease;
}

.checkbox-container input:checked + .checkmark {
  background: var(--primary-color);
  border-color: var(--primary-color);
}

.checkbox-container input:checked + .checkmark::after {
  content: '';
  position: absolute;
  left: 4px;
  top: 1px;
  width: 4px;
  height: 8px;
  border: solid white;
  border-width: 0 2px 2px 0;
  transform: rotate(45deg);
}

.coupon-section {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  padding: 0.5rem 0;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.coupon-row {
  display: flex;
  gap: 0.5rem;
  align-items: center;
}

.coupon-row input {
  flex: 1;
}

.coupon-row button {
  padding: 0.7rem 1rem;
  background: var(--primary-color);
  color: white;
  border: none;
  border-radius: 5px;
  cursor: pointer;
}

.coupon-row button.remove {
  background: rgba(255, 59, 48, 0.2);
  color: #ff3b30;
  border: 1px solid rgba(255, 59, 48, 0.2);
}

.error-msg {
  color: #ff3b30;
  font-size: 0.8rem;
  font-family: 'Poppins';
}

.success-msg {
  color: #4cd964;
  font-size: 0.8rem;
  font-family: 'Poppins';
}

.result-screen {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 2rem 1rem;
  gap: 1.5rem;
}

.result-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 120px;
  height: 120px;
  border-radius: 50%;
  animation: scaleIn 0.4s ease-out;
}

.result-icon.success {
  background: rgba(52, 211, 153, 0.1);
  color: #34d399;
}

.result-icon.rejected {
  background: rgba(239, 68, 68, 0.1);
  color: #ef4444;
}

.result-message {
  font-family: 'Poppins';
  font-size: 1.1rem;
  color: rgba(255, 255, 255, 0.9);
  text-align: center;
  line-height: 1.6;
  max-width: 400px;
}

@keyframes scaleIn {
  from {
    transform: scale(0);
    opacity: 0;
  }
  to {
    transform: scale(1);
    opacity: 1;
  }
}

.finance-calculator {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.input-group {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}

.input-group label {
  font-size: 0.85rem;
  color: rgba(255, 255, 255, 0.6);
}

.input-group input {
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.1);
  border-radius: 5px;
  padding: 0.8rem;
  color: white;
  font-family: 'Poppins';
  font-size: 0.9rem;
  outline: none;
}

.calc-results {
  background: rgba(255, 255, 255, 0.03);
  border-radius: 5px;
  padding: 1rem;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.calc-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.7);
}

.calc-row .highlight {
  color: var(--primary-color);
  font-weight: 600;
  font-size: 1rem;
}

/* Cart Specific Styles */
.cart-layout {
  width: 30vw !important;
  min-width: 500px !important;
}

/* Two column forms (vehicle manager) */
.wide-layout {
  width: 30vw !important;
  min-width: 460px !important;
  max-height: 88vh;
  overflow-y: auto;
}

.wide-layout::-webkit-scrollbar {
  width: 0;
}

.categories-box .items .item.create {
  border-style: dashed;
  border-color: var(--primary-color);
  color: var(--primary-color);
}

.items-container {
  overflow-y: auto;
  max-height: 45vh;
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
  gap: 0.6rem;
}

.cart-item {
  display: flex;
  align-items: center;
  gap: 1rem;
  background: rgba(255, 255, 255, 0.02);
  padding: 0.8rem;
  border-radius: 8px;
  border: 1px solid rgba(255, 255, 255, 0.03);
}

.item-img {
  width: 80px;
  height: 45px;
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
  font-size: 0.9rem;
  font-weight: 600;
  color: #fff;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.item-details .price {
  font-family: 'Poppins';
  font-size: 0.75rem;
  color: var(--primary-color, #69ffec);
}

.item-controls {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.qty-control {
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 4px;
  padding: 2px;
}

.qty-btn {
  width: 24px;
  height: 24px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: transparent;
  color: #fff;
  border: none;
  cursor: pointer;
  padding: 0;
  font-size: 1.1rem;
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
  font-size: 0.9rem;
  min-width: 20px;
  text-align: center;
  color: #fff;
  font-weight: 500;
}

.subtotal {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: #fff;
  min-width: 90px;
  text-align: right;
}

.remove-btn {
  cursor: pointer;
  opacity: 0.6;
  transition: opacity 0.2s;
  padding: 0.2rem;
}
.remove-btn:hover {
  opacity: 1;
}

.cart-empty {
  padding: 3rem;
  text-align: center;
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.3);
}

.cart-content .summary-box {
  background: rgba(255, 255, 255, 0.015);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  padding: 1rem;
  margin-top: 1rem;
}

.cart-content .summary-box .row.total span {
  color: rgba(255, 255, 255, 0.5);
  font-size: 1rem;
  font-weight: 500;
}

.cart-content .summary-box .row.total .value {
  color: var(--primary-color, #69ffec);
}
</style>
