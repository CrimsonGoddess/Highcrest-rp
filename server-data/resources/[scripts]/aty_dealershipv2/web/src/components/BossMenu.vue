<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { computed, ref } from 'vue'

import Dashboard from './menus/DashBoard.vue'
import Sales from './menus/SalesPage.vue'
import VehicleListing from './menus/VehicleListing.vue'
import Coupons from './menus/CouponsPage.vue'
import StockList from './menus/StockList.vue'
import Orders from './menus/OrdersPage.vue'
import Employees from './menus/EmployeesPage.vue'
import Ranks from './menus/RanksPage.vue'
import { fetchNui } from '@/utils'

const menuData = useMenuData()
const { tab, vehicles, listedVehicles, locales, viewingEmployee, ranks } = storeToRefs(menuData)

const cartItemCount = computed(() => menuData.cartItemCount)

let tabLabel = ref('Dashboard')

const openVehicleListingCreator = () => {
  let location = {}
  let vehicle = ''
  let color = ''
  let vehiclesData = []
  let colorsData = []
  let colors = [
    {
      label: locales.value['red'] || 'Red',
      value: { r: 255, g: 0, b: 0 }
    },
    {
      label: locales.value['blue'] || 'Blue',
      value: { r: 0, g: 0, b: 255 }
    },
    {
      label: locales.value['green'] || 'Green',
      value: { r: 0, g: 255, b: 0 }
    },
    {
      label: locales.value['yellow'] || 'Yellow',
      value: { r: 255, g: 255, b: 0 }
    },
    {
      label: locales.value['purple'] || 'Purple',
      value: { r: 128, g: 0, b: 128 }
    },
    {
      label: locales.value['black'] || 'Black',
      value: { r: 0, g: 0, b: 0 }
    },
    {
      label: locales.value['white'] || 'White',
      value: { r: 255, g: 255, b: 255 }
    }
  ]

  for (const col of colors) {
    colorsData.push({
      value: col.value,
      title: col.label,
      action: async () => {
        color = col.value
      }
    })
  }

  for (const value of Object.values(vehicles.value)) {
    if (!listedVehicles.value.some((listed) => listed.vehicle === value.vehicle)) {
      vehiclesData.push({
        value: value.model,
        title: value.label,
        action: async () => {
          vehicle = value.model
        }
      })
    }
  }

  menuData.setPopupData({
    active: true,
    title: locales.value['create_listing'],
    description: locales.value['create_vehicle'],
    inputs: [
      {
        id: 'locations',
        title: locales.value['select_vehicle'],
        type: 'buttons',
        buttons: vehiclesData
      },
      {
        id: 'color',
        title: locales.value['select_color'],
        type: 'buttons',
        buttons: colorsData
      }
    ],
    button: {
      label: locales.value['create'] || 'Create',
      action: async () => {
        if (color === '' || vehicle === '') {
          return
        }

        menuData.setHide(true)

        let resp = await fetchNui('openLocationSelector', {
          type: 'vehicle',
          model: vehicle
        })

        if (resp) {
          location = resp

          let resp2 = await fetchNui('createListing', {
            location,
            vehicle,
            color
          })

          if (resp2) {
            menuData.addListing({
              vehicle: vehicle,
              location: location,
              color: color
            })
          }
        }

        menuData.setHide(false)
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

const openCouponCreator = () => {
  menuData.setPopupData({
    active: true,
    type: 'coupon',
    title: locales.value?.create_coupon || 'Create Coupon',
    description: locales.value?.create_coupon_desc || 'Create a new discount coupon.',
    inputs: [
      {
        id: 'code',
        title: locales.value['coupon_code'] || 'Coupon Code',
        type: 'text',
        placeholder: 'SUMMER2024'
      },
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
        placeholder: '50'
      }
    ],
    button: {
      label: locales.value['create'] || 'Create',
      action: async (response) => {
        const getValue = (id) => {
          const item = response.find((i) => i.id === id)
          return item ? item.value : null
        }

        let code = getValue('code')
        let percentage = getValue('percentage')
        let duration = getValue('duration')
        let limit = getValue('limit')

        if (code && percentage > 0 && duration > 0 && limit > 0) {
          let resp = await fetchNui('createCoupon', {
            code,
            percentage,
            duration,
            limit
          })
          if (resp) {
            menuData.setCoupons(resp)
            menuData.closePopup()
          }
        } else {
          fetchNui('notify', {
            message: locales.value['invalid_coupon_data'] || 'Invalid coupon data',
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
}

const handleCreate = () => {
  if (viewingEmployee.value) {
    menuData.clearViewingEmployee()
    return
  }

  if (tab.value === 'vehicle-listing') {
    openVehicleListingCreator()
  } else if (tab.value === 'coupons') {
    openCouponCreator()
  } else if (tab.value === 'employees') {
    openEmployeeHirePopup()
  } else if (tab.value === 'edit-ranks') {
    openRankCreator()
  }
}

const openEmployeeHirePopup = () => {
  menuData.setPopupData({
    active: true,
    title: locales.value['hire_employee'] || 'Hire Employee',
    description:
      locales.value['hire_description'] || 'Enter the Player ID of the person you want to hire.',
    inputs: [
      {
        id: 'targetId',
        title: locales.value['player_id'] || 'Player ID',
        type: 'number',
        placeholder: '1',
        value: ''
      }
    ],
    button: {
      label: locales.value['hire'] || 'Hire',
      action: async (response) => {
        const item = response.find((i) => i.id === 'targetId')
        const targetId = item ? item.value : null
        if (targetId) {
          let resp = await menuData.sendHireRequest(targetId)
          if (resp) {
            menuData.closePopup()
          }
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
const openRankCreator = () => {
  menuData.setPopupData({
    active: true,
    title: locales.value['create_rank'] || 'Create Rank',
    description: locales.value['create_rank_desc'] || 'Enter a label for the new rank.',
    inputs: [
      {
        id: 'label',
        title: locales.value['rank_label'] || 'Rank Label',
        type: 'text',
        placeholder: 'e.g. Senior Manager'
      }
    ],
    button: {
      label: locales.value['create'] || 'Create',
      action: async (response) => {
        const item = response.find((i) => i.id === 'label')
        const label = item ? item.value : null
        if (label) {
          const key = label.toLowerCase().replace(/\s+/g, '_')
          const newRanks = { ...ranks.value }
          newRanks[key] = {
            label: label,
            canWithdraw: false,
            canDeposit: false,
            canOrder: false,
            canDirectSale: false,
            canManageEmployees: false,
            canEditRanks: false,
            canEditPrices: false,
            canManageStock: false,
            canCreateCoupons: false,
            canCreateListing: false
          }

          let resp = await menuData.updateRanks(newRanks)
          if (resp) {
            menuData.closePopup()
          }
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

const openTransferPopup = () => {
  let transferType = 'free'
  let targetId = ''
  let customPrice = 0

  const updatePopup = () => {
    menuData.setPopupData({
      active: true,
      title: locales.value['transfer_dealership_title'] || 'Transfer Dealership',
      description:
        locales.value['transfer_dealership_desc'] || 'Offer this dealership to another player.',
      inputs: [
        {
          id: 'targetId',
          title: locales.value['target_player'] || 'Target Player ID',
          type: 'number',
          placeholder: 'ID',
          value: targetId
        },
        {
          id: 'type',
          title: locales.value['transfer_type'] || 'Transfer Type',
          type: 'buttons',
          buttons: [
            {
              title: locales.value['free'] || 'Free',
              value: 'free',
              action: () => {
                transferType = 'free'
                updatePopup()
              }
            },
            {
              title: locales.value['original_price'] || 'Original Price',
              value: 'original',
              action: () => {
                transferType = 'original'
                updatePopup()
              }
            },
            {
              title: locales.value['custom_price'] || 'Custom Price',
              value: 'custom',
              action: () => {
                transferType = 'custom'
                updatePopup()
              }
            }
          ]
        },
        ...(transferType === 'custom'
          ? [
              {
                id: 'price',
                title: locales.value['transfer_price'] || 'Transfer Price',
                type: 'number',
                placeholder: '$0',
                value: customPrice
              }
            ]
          : [])
      ],
      button: {
        label: locales.value['confirm'] || 'Confirm',
        action: async (response) => {
          const tid = response.find((i) => i.id === 'targetId')?.value
          const priceInput = response.find((i) => i.id === 'price')?.value

          let finalPrice = 0
          if (transferType === 'original') finalPrice = menuData.shop.price
          else if (transferType === 'custom') finalPrice = Number(priceInput)

          if (tid) {
            let resp = await menuData.sendTransferOffer({
              shopName: menuData.shop.name,
              targetId: Number(tid),
              price: finalPrice
            })
            if (resp) {
              menuData.closeMenu()
            }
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

  updatePopup()
}

const openSellPopup = () => {
  const price = menuData.shop.price || 0
  menuData.setPopupData({
    active: true,
    title: locales.value['confirm_sell_title'] || 'Confirm Sale',
    description: (
      locales.value['sell_dealership_confirm'] ||
      'Are you sure you want to sell this dealership back for $%s?'
    ).replace('$%s', `$${price.toLocaleString()}`),
    button: {
      label: locales.value['sell_dealership'] || 'Sell Dealership',
      action: () => {
        menuData.sellDealership(menuData.shop.name)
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
  <div class="boss-menu">
    <div class="header">
      <div class="title-wrapper">
        <div class="logo-wrapper">
          <svg
            width="32"
            height="32"
            viewBox="0 0 32 32"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              fill-rule="evenodd"
              clip-rule="evenodd"
              d="M8.82053 5.23078C8.82053 2.58737 10.9634 0.444458 13.6069 0.444458H18.3932C21.0366 0.444458 23.1795 2.58737 23.1795 5.23078V5.55781C24.6672 5.694 26.1429 5.87209 27.6053 6.09091C29.9252 6.43802 31.5556 8.45618 31.5556 10.7441V15.5834C31.5556 17.5157 30.3851 19.3365 28.4664 19.9744C24.5461 21.2777 20.3543 21.9829 16.0001 21.9829C11.6458 21.9829 7.4539 21.2777 3.53366 19.9743C1.61494 19.3364 0.444458 17.5157 0.444458 15.5834V10.7441C0.444458 8.45618 2.07485 6.43802 4.3947 6.09091C5.85716 5.87209 7.33283 5.694 8.82053 5.55781V5.23078ZM20.7863 5.23078V5.37568C19.2031 5.27955 17.6072 5.23078 16 5.23078C14.3928 5.23078 12.7969 5.27955 11.2137 5.37569V5.23078C11.2137 3.90908 12.2851 2.83762 13.6069 2.83762H18.3932C19.7149 2.83762 20.7863 3.90908 20.7863 5.23078ZM16 18.3932C16.6609 18.3932 17.1966 17.8574 17.1966 17.1966C17.1966 16.5357 16.6609 16 16 16C15.3392 16 14.8034 16.5357 14.8034 17.1966C14.8034 17.8574 15.3392 18.3932 16 18.3932Z"
              fill="var(--primary-color)"
            />
            <path
              d="M1.64104 26.2108V21.7499C1.99688 21.945 2.37649 22.1116 2.77864 22.2453C6.93929 23.6286 11.386 24.3761 16.0001 24.3761C20.6141 24.3761 25.0607 23.6286 29.2214 22.2453C29.6235 22.1116 30.0031 21.9451 30.359 21.7499V26.2108C30.359 28.5272 28.6882 30.5624 26.3335 30.875C22.9522 31.3239 19.5029 31.5556 16 31.5556C12.4972 31.5556 9.04782 31.3239 5.66655 30.875C3.31185 30.5624 1.64104 28.5272 1.64104 26.2108Z"
              fill="var(--primary-color)"
            />
          </svg>
        </div>

        <div class="title">
          <span>{{ locales['boss'] }}</span> <span>{{ locales['menu'] }}</span>
        </div>

        <div class="subtitle">{{ locales['manage_dealership'] }}</div>
      </div>

      <nav>
        <div
          class="nav-item"
          :class="{ active: tab === 'dashboard' }"
          @click="menuData.setTab('dashboard'), (tabLabel = locales['dashboard'])"
        >
          <div class="icon">
            <svg
              width="12"
              height="10"
              viewBox="0 0 12 10"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                fill-rule="evenodd"
                clip-rule="evenodd"
                d="M0 1.13636C0 0.508767 0.479695 0 1.07143 0H10.9286C11.5203 0 12 0.508767 12 1.13636V8.86364C12 9.49123 11.5203 10 10.9286 10H1.07143C0.479695 10 0 9.49123 0 8.86364V1.13636ZM11.1429 3.40909C11.1429 3.28357 11.0469 3.18182 10.9286 3.18182H6.64286C6.52451 3.18182 6.42857 3.28357 6.42857 3.40909V4.31818C6.42857 4.4437 6.52451 4.54545 6.64286 4.54545H10.9286C11.0469 4.54545 11.1429 4.4437 11.1429 4.31818V3.40909ZM11.1429 5.68182C11.1429 5.5563 11.0469 5.45455 10.9286 5.45455H6.64286C6.52451 5.45455 6.42857 5.5563 6.42857 5.68182V6.59091C6.42857 6.71643 6.52451 6.81818 6.64286 6.81818H10.9286C11.0469 6.81818 11.1429 6.71643 11.1429 6.59091V5.68182ZM11.1429 7.95455C11.1429 7.82903 11.0469 7.72727 10.9286 7.72727H6.64286C6.52451 7.72727 6.42857 7.82903 6.42857 7.95455V8.86364C6.42857 8.98916 6.52451 9.09091 6.64286 9.09091H10.9286C11.0469 9.09091 11.1429 8.98916 11.1429 8.86364V7.95455ZM5.35714 9.09091C5.47549 9.09091 5.57143 8.98916 5.57143 8.86364V7.95455C5.57143 7.82903 5.47549 7.72727 5.35714 7.72727H1.07143C0.953082 7.72727 0.857143 7.82903 0.857143 7.95455V8.86364C0.857143 8.98916 0.953082 9.09091 1.07143 9.09091H5.35714ZM1.07143 6.81818H5.35714C5.47549 6.81818 5.57143 6.71643 5.57143 6.59091V5.68182C5.57143 5.5563 5.47549 5.45455 5.35714 5.45455H1.07143C0.953082 5.45455 0.857143 5.5563 0.857143 5.68182V6.59091C0.857143 6.71643 0.953082 6.81818 1.07143 6.81818ZM1.07143 4.54545H5.35714C5.47549 4.54545 5.57143 4.4437 5.57143 4.31818V3.40909C5.57143 3.28357 5.47549 3.18182 5.35714 3.18182H1.07143C0.953082 3.18182 0.857143 3.28357 0.857143 3.40909V4.31818C0.857143 4.4437 0.953082 4.54545 1.07143 4.54545Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['dashboard'] }}</div>
        </div>
        <div
          v-if="menuData.hasPermission('canManageStock') || menuData.hasPermission('canEditPrices')"
          class="nav-item"
          :class="{ active: tab === 'stock' }"
          @click="menuData.setTab('stock'), (tabLabel = locales['stock'])"
        >
          <div class="icon">
            <svg
              width="12"
              height="12"
              viewBox="0 0 12 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M6 0.000488281C6.07632 0.000488281 6.15085 0.0233458 6.21484 0.0649414L11.8398 3.93994C11.9398 4.00993 12 4.12457 12 4.24951V11.4995C12 11.7745 11.775 11.9995 11.5 11.9995H9.5V6.37451C9.49995 6.16806 9.33147 5.99951 9.125 5.99951H2.875C2.66903 5.99951 2.50005 6.16806 2.5 6.37451V11.9995H0.5C0.225 11.9995 0 11.7745 0 11.4995V4.24951C3.11138e-05 4.12457 0.060213 4.00993 0.160156 3.93994L5.78516 0.0649414C5.84915 0.0233458 5.92368 0.000488281 6 0.000488281ZM8.75 11.9995H3.25V10.7495H8.75V11.9995ZM8.75 9.99951H3.25V8.74951H8.75V9.99951ZM8.75 7.99951H3.25V6.74951H8.75V7.99951Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['stock'] }}</div>
        </div>
        <div
          v-if="menuData.hasPermission('canOrder')"
          class="nav-item"
          :class="{ active: tab === 'orders' }"
          @click="menuData.setTab('orders'), (tabLabel = locales['orders'])"
        >
          <div class="icon">
            <svg
              width="12"
              height="14"
              viewBox="0 0 12 14"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                fill-rule="evenodd"
                clip-rule="evenodd"
                d="M12 1.13953V13.5116C12 13.6004 11.9744 13.6875 11.9261 13.7636C11.8777 13.8397 11.8085 13.9018 11.7257 13.9433C11.643 13.9847 11.5499 14.004 11.4565 13.9989C11.3631 13.9939 11.2729 13.9647 11.1957 13.9146L9.4848 12.8057L7.8672 13.9081C7.773 13.9726 7.65857 14.0048 7.54261 13.9994C7.42664 13.9941 7.31601 13.9516 7.2288 13.8788L6 12.8584L4.7712 13.8788C4.68399 13.9516 4.57336 13.9941 4.45739 13.9994C4.34143 14.0048 4.227 13.9726 4.1328 13.9081L2.5152 12.8057L0.804343 13.9146C0.727087 13.9647 0.636901 13.9939 0.543496 13.9989C0.450091 14.004 0.357006 13.9847 0.274264 13.9433C0.191522 13.9018 0.122258 13.8397 0.0739298 13.7636C0.025602 13.6875 4.12945e-05 13.6004 0 13.5116V1.13953C0 0.510509 0.536914 0 1.2 0H10.8C11.4631 0 12 0.510509 12 1.13953ZM3.25714 6.18601H8.74286C8.87925 6.18601 9.01007 6.13456 9.10651 6.04297C9.20296 5.95139 9.25714 5.82717 9.25714 5.69764C9.25714 5.56812 9.20296 5.4439 9.10651 5.35232C9.01007 5.26073 8.87925 5.20928 8.74286 5.20928H3.25714C3.12075 5.20928 2.98994 5.26073 2.89349 5.35232C2.79704 5.4439 2.74286 5.56812 2.74286 5.69764C2.74286 5.82717 2.79704 5.95139 2.89349 6.04297C2.98994 6.13456 3.12075 6.18601 3.25714 6.18601ZM3.25714 3.58138H8.74286C8.87925 3.58138 9.01007 3.52992 9.10651 3.43834C9.20296 3.34675 9.25714 3.22253 9.25714 3.09301C9.25714 2.96348 9.20296 2.83926 9.10651 2.74768C9.01007 2.65609 8.87925 2.60464 8.74286 2.60464H3.25714C3.12075 2.60464 2.98994 2.65609 2.89349 2.74768C2.79704 2.83926 2.74286 2.96348 2.74286 3.09301C2.74286 3.22253 2.79704 3.34675 2.89349 3.43834C2.98994 3.52992 3.12075 3.58138 3.25714 3.58138ZM3.25714 8.79065H6C6.1364 8.79065 6.26721 8.7392 6.36365 8.64761C6.4601 8.55602 6.51429 8.43181 6.51429 8.30228C6.51429 8.17276 6.4601 8.04854 6.36365 7.95695C6.26721 7.86537 6.1364 7.81391 6 7.81391H3.25714C3.12075 7.81391 2.98994 7.86537 2.89349 7.95695C2.79704 8.04854 2.74286 8.17276 2.74286 8.30228C2.74286 8.43181 2.79704 8.55602 2.89349 8.64761C2.98994 8.7392 3.12075 8.79065 3.25714 8.79065Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['orders'] }}</div>
        </div>
        <div
          class="nav-item"
          :class="{ active: tab === 'sales' }"
          @click="menuData.setTab('sales'), (tabLabel = locales['sales'])"
        >
          <div class="icon">
            <svg
              width="12"
              height="12"
              viewBox="0 0 12 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M11.5 5.74316C11.6327 5.74318 11.7597 5.79859 11.8535 5.89648C11.9474 5.99439 12 6.12717 12 6.26562V8.35352C12 8.45675 11.971 8.55772 11.916 8.64355C11.861 8.72939 11.7829 8.79643 11.6914 8.83594C11.6 8.87541 11.4994 8.88536 11.4023 8.86523C11.3054 8.84511 11.2164 8.79555 11.1465 8.72266L10.499 8.04785L8.09961 10.5498C8.05328 10.5982 7.99805 10.6368 7.9375 10.6631C7.87678 10.6894 7.81085 10.7031 7.74512 10.7031C7.67953 10.7031 7.6143 10.6893 7.55371 10.6631C7.49312 10.6368 7.43796 10.5982 7.39160 10.5498L5.66992 8.75391L0.751953 11.9297C0.639266 11.9978 0.505255 12.0174 0.378906 11.9844C0.252642 11.9513 0.143703 11.8684 0.0751953 11.7529C0.0067171 11.6375 -0.0162047 11.4988 0.0117188 11.3662C0.0397505 11.2335 0.116834 11.1168 0.225586 11.042L5.48047 7.64844C5.57636 7.58655 5.68975 7.56067 5.80176 7.57422C5.91375 7.58778 6.0179 7.6405 6.09766 7.72363L7.74609 9.44238L9.79102 7.30957L9.14355 6.63477C9.0736 6.56177 9.02615 6.46842 9.00684 6.36719C8.98754 6.26596 8.99731 6.16079 9.03516 6.06543C9.07303 5.97005 9.13745 5.88842 9.21973 5.83105C9.30202 5.77369 9.39907 5.74319 9.49805 5.74316H11.5ZM4.74316 0C7.08886 0.000124511 8.99685 1.99073 8.99707 4.4375C8.99707 5.86686 8.32631 7.18446 7.25586 8.00781L6.54102 7.2627C6.36019 7.07557 6.12418 6.95772 5.87109 6.92773C5.61786 6.89781 5.36198 6.95738 5.14551 7.09766L3.02148 8.48926C2.61518 8.30532 2.23933 8.05489 1.90820 7.74805C1.46176 7.33141 1.10395 6.82139 0.859375 6.25098C0.614855 5.68059 0.488379 5.06232 0.488281 4.4375C0.488500 1.99066 2.39736 0 4.74316 0ZM4.74316 1.82715C4.64360 1.82715 4.54794 1.86895 4.47754 1.94238C4.40726 2.01574 4.36726 2.11505 4.36719 2.21875V2.63086C4.10561 2.67890 3.87076 2.82714 3.70898 3.04688C3.54716 3.26679 3.46996 3.54219 3.49316 3.81836C3.51642 4.09449 3.63797 4.35191 3.83398 4.53906C4.03014 4.72623 4.28689 4.82948 4.55273 4.8291H4.93359C4.97456 4.82937 5.01498 4.83886 5.05273 4.85547C5.09059 4.87213 5.12548 4.89621 5.15430 4.92676C5.18301 4.95726 5.20538 4.99355 5.22070 5.0332C5.23605 5.07292 5.24360 5.11538 5.24316 5.1582C5.24316 5.24405 5.21054 5.32699 5.15234 5.3877C5.09428 5.44809 5.01559 5.48230 4.93359 5.48242H3.86719C3.76765 5.48242 3.67196 5.52327 3.60156 5.59668C3.53116 5.67011 3.49121 5.77017 3.49121 5.87402C3.49130 5.97770 3.53130 6.07705 3.60156 6.15039C3.67196 6.22382 3.76763 6.26562 3.86719 6.26562H4.36719V6.65625C4.36719 6.76010 4.40714 6.86016 4.47754 6.93359C4.54792 7.00688 4.64371 7.04785 4.74316 7.04785C4.84263 7.04779 4.93844 7.00696 5.00879 6.93359C5.07919 6.86016 5.11816 6.76010 5.11816 6.65625V6.24512C5.37997 6.19715 5.61548 6.04903 5.77734 5.82910C5.93915 5.60921 6.01537 5.33376 5.99219 5.05762C5.96892 4.78139 5.84751 4.52408 5.65137 4.33691C5.45532 4.14985 5.19928 4.04564 4.93359 4.0459H4.55273C4.38167 4.04589 4.24236 3.90139 4.24219 3.71777C4.24219 3.63193 4.27482 3.54898 4.33301 3.48828C4.39120 3.42758 4.47044 3.39356 4.55273 3.39355H5.61914C5.71860 3.39348 5.81443 3.35266 5.88477 3.27930C5.95510 3.20587 5.99414 3.10575 5.99414 3.00195C5.99409 2.89837 5.95488 2.79893 5.88477 2.72559C5.81443 2.65222 5.71860 2.61043 5.61914 2.61035H5.11816V2.21875C5.11809 2.11515 5.07893 2.01572 5.00879 1.94238C4.93844 1.86900 4.84264 1.82721 4.74316 1.82715Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['sales'] }}</div>
        </div>
        <div
          v-if="menuData.hasPermission('canCreateCoupons')"
          class="nav-item"
          :class="{ active: tab === 'coupons' }"
          @click="menuData.setTab('coupons'), (tabLabel = locales['coupons'] || 'Coupons')"
        >
          <div class="icon">
            <!-- Coupon Icon (Tag Style) -->
            <svg
              width="12"
              height="12"
              viewBox="0 0 12 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M6 0C2.68629 0 0 2.68629 0 6C0 9.31371 2.68629 12 6 12C9.31371 12 12 9.31371 12 6C12 2.68629 9.31371 0 6 0ZM6 2C8.20914 2 10 3.79086 10 6C10 8.20914 8.20914 10 6 10C3.79086 10 2 8.20914 2 6C2 3.79086 3.79086 2 6 2ZM6 3.5C5.17157 3.5 4.5 4.17157 4.5 5C4.5 5.82843 5.17157 6.5 6 6.5C6.82843 6.5 7.5 5.82843 7.5 5C7.5 4.17157 6.82843 3.5 6 3.5Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['coupons'] || 'Coupons' }}</div>
        </div>
        <div
          v-if="menuData.hasPermission('canCreateListing')"
          class="nav-item"
          :class="{ active: tab === 'vehicle-listing' }"
          @click="menuData.setTab('vehicle-listing'), (tabLabel = locales['vehicle_listing'])"
        >
          <div class="icon">
            <svg
              width="12"
              height="8"
              viewBox="0 0 12 8"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M11.9565 4.5055C11.8665 3.49525 11.7183 3.2985 11.6623 3.2245C11.5335 3.0535 11.3275 2.94175 11.1094 2.8245C11.0971 2.81798 11.0864 2.80869 11.0783 2.79735C11.0702 2.78601 11.0648 2.77295 11.0626 2.75918C11.0604 2.74541 11.0614 2.73131 11.0656 2.718C11.0698 2.7047 11.077 2.69254 11.0867 2.6825C11.127 2.64156 11.1581 2.59236 11.1776 2.53828C11.1972 2.48421 11.2048 2.42654 11.1999 2.36925C11.1905 2.26765 11.1433 2.1733 11.0676 2.1049C10.9918 2.03651 10.8932 1.99906 10.7911 2H10.4011C10.3844 2.0001 10.3677 2.00118 10.3511 2.00325C10.3397 1.99831 10.3279 1.99438 10.3158 1.9915C10.0848 1.50325 9.76848 0.83475 9.11288 0.5085C8.14049 0.0249999 6.34922 0 5.99917 0C5.64912 0 3.85786 0.025 2.88671 0.50775C2.23112 0.834 1.91482 1.5025 1.68379 1.99075L1.68179 1.99475C1.67026 1.99637 1.65895 1.99922 1.64803 2.00325C1.63144 2.00118 1.61474 2.0001 1.59802 2H1.20722C1.10517 1.99906 1.00651 2.03651 0.930783 2.1049C0.855059 2.1733 0.80781 2.26765 0.798406 2.36925C0.793965 2.42641 0.80192 2.48386 0.821727 2.53766C0.841534 2.59147 0.872727 2.64036 0.913173 2.681C0.922849 2.69104 0.930059 2.7032 0.934232 2.7165C0.938406 2.72981 0.93943 2.74391 0.937224 2.75768C0.935018 2.77145 0.929641 2.78451 0.921518 2.79585C0.913396 2.80719 0.90275 2.81648 0.89042 2.823C0.672388 2.941 0.465357 3.05275 0.337588 3.223C0.28158 3.298 0.133558 3.49375 0.043295 4.504C-0.00671234 5.0725 -0.0142134 5.661 0.0250423 6.04C0.107304 6.8275 0.261577 7.3035 0.268078 7.32325C0.291751 7.39512 0.335328 7.45881 0.393749 7.50691C0.45217 7.55501 0.523039 7.58556 0.598127 7.595V7.6C0.598127 7.70609 0.640276 7.80783 0.715301 7.88284C0.790327 7.95786 0.892083 8 0.998186 8H2.39839C2.50449 8 2.60625 7.95786 2.68128 7.88284C2.7563 7.80783 2.79845 7.70609 2.79845 7.6C3.01373 7.6 3.1635 7.5615 3.32228 7.5205C3.55151 7.45874 3.78581 7.41766 4.02238 7.39775C4.78524 7.325 5.54385 7.3 5.99917 7.3C6.44524 7.3 7.23735 7.325 8.00147 7.39775C8.23897 7.41771 8.4742 7.45896 8.70432 7.521C8.85634 7.56 9.00061 7.596 9.20039 7.59975C9.20039 7.70584 9.24254 7.80758 9.31757 7.88259C9.39259 7.95761 9.49435 7.99975 9.60045 7.99975H11.0007C11.1068 7.99975 11.2085 7.95761 11.2835 7.88259C11.3586 7.80758 11.4007 7.70584 11.4007 7.59975V7.59675C11.476 7.58748 11.5471 7.55702 11.6057 7.5089C11.6643 7.46079 11.708 7.39701 11.7318 7.325C11.7383 7.30525 11.8925 6.82925 11.9748 6.04175C12.0141 5.6625 12.0071 5.075 11.9565 4.5055ZM2.40689 2.33275C2.60692 1.90775 2.83571 1.42675 3.24302 1.224C3.8316 0.931 5.05153 0.799 5.99917 0.799C6.94681 0.799 8.16674 0.93 8.75533 1.224C9.16264 1.42675 9.39042 1.908 9.59145 2.33275L9.61645 2.387C9.63108 2.41788 9.63754 2.452 9.63523 2.48609C9.63292 2.52018 9.62191 2.55311 9.60326 2.58174C9.5846 2.61037 9.55892 2.63374 9.52867 2.64963C9.49841 2.66552 9.46459 2.67339 9.43043 2.6725C8.59955 2.65 6.8493 2.578 5.99917 2.578C5.14905 2.578 3.39879 2.65175 2.56667 2.67425C2.5325 2.67514 2.49868 2.66727 2.46843 2.65138C2.43817 2.63549 2.41249 2.61212 2.39384 2.58349C2.37518 2.55486 2.36417 2.52193 2.36186 2.48784C2.35955 2.45375 2.36602 2.41963 2.38064 2.38875C2.38939 2.37025 2.39864 2.3515 2.40689 2.33275ZM2.70519 4.3235C2.27507 4.37526 1.84221 4.40081 1.409 4.4C1.14396 4.4 0.870667 4.325 0.819909 4.089C0.785154 3.93025 0.788905 3.841 0.807657 3.75125C0.82341 3.675 0.848413 3.6195 0.973432 3.6C1.29848 3.55 1.48026 3.61275 2.01233 3.7695C2.36514 3.87325 2.61967 4.0115 2.7647 4.121C2.83746 4.175 2.7987 4.316 2.70519 4.3235ZM8.2405 6.3735C7.91145 6.411 7.25336 6.39725 6.00667 6.39725C4.75999 6.39725 4.10214 6.411 3.77309 6.3735C3.43354 6.33575 3.00073 6.01475 3.29627 5.72875C3.49305 5.54025 3.95212 5.39925 4.56346 5.32C5.1748 5.24075 5.43359 5.2 6.00417 5.2C6.57476 5.2 6.80729 5.225 7.44488 5.32025C8.08248 5.4155 8.5643 5.55825 8.71207 5.729C8.98161 6.035 8.5798 6.33375 8.2405 6.375V6.3735ZM11.1784 4.08875C11.1284 4.32575 10.8534 4.39975 10.5893 4.39975C10.1478 4.39985 9.7067 4.37431 9.26815 4.32325C9.19164 4.316 9.15614 4.18175 9.23365 4.12075C9.37642 4.0085 9.63371 3.873 9.98601 3.76925C10.5181 3.6125 10.8249 3.54975 11.0884 3.602C11.1527 3.61475 11.1867 3.68375 11.1907 3.727C11.2083 3.84743 11.2042 3.97004 11.1784 4.089V4.08875Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['vehicle_listing'] }}</div>
        </div>
        <div
          v-if="menuData.hasPermission('canManageEmployees')"
          class="nav-item"
          :class="{ active: tab === 'employees' }"
          @click="menuData.setTab('employees'), (tabLabel = locales['employees'] || 'Employees')"
        >
          <div class="icon">
            <svg
              width="12"
              height="12"
              viewBox="0 0 12 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M6 6C7.65685 6 9 4.65685 9 3C9 1.34315 7.65685 0 6 0C4.34315 0 3 1.34315 3 3C3 4.65685 4.34315 6 6 6ZM6 7.5C4.01142 7.5 0 8.49442 0 10.5V11.25C0 11.6642 0.335786 12 0.75 12H11.25C11.6642 12 12 11.6642 12 11.25V10.5C12 8.49442 7.98858 7.5 6 7.5Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['employees'] || 'Employees' }}</div>
        </div>
        <div
          v-if="menuData.hasPermission('canEditRanks')"
          class="nav-item"
          :class="{ active: tab === 'edit-ranks' }"
          @click="menuData.setTab('edit-ranks'), (tabLabel = locales['edit_ranks'] || 'Edit Ranks')"
        >
          <div class="icon">
            <svg
              width="12"
              height="12"
              viewBox="0 0 12 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M6 0L0 2.25V5.25C0 8.5875 2.5575 11.6925 6 12C9.4425 11.6925 12 8.5875 12 5.25V2.25L6 0ZM6 2.25L10.5 3.9375V5.25C10.5 7.7475 8.5875 10.0725 6 10.4625V2.25Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['edit_ranks'] || 'Edit Ranks' }}</div>
        </div>
        <div class="nav-item" @click="menuData.closeMenu()">
          <div class="icon">
            <svg
              width="12"
              height="12"
              viewBox="0 0 12 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M10 0C11.1046 1.28851e-07 12 0.895431 12 2V10C12 11.1046 11.1046 12 10 12H2C0.895431 12 3.22133e-08 11.1046 0 10V2C1.28853e-07 0.895431 0.895431 3.22128e-08 2 0H10ZM9.35352 2.64648C9.15825 2.45122 8.84175 2.45122 8.64648 2.64648L6 5.29297L3.35352 2.64648C3.15825 2.45122 2.84175 2.45122 2.64648 2.64648C2.45122 2.84175 2.45122 3.15825 2.64648 3.35352L5.29297 6L2.64648 8.64648C2.45122 8.84175 2.45122 9.15825 2.64648 9.35352C2.84175 9.54878 3.15825 9.54878 3.35352 9.35352L6 6.70703L8.64648 9.35352C8.84175 9.54878 9.15825 9.54878 9.35352 9.35352C9.54878 9.15825 9.54878 8.84175 9.35352 8.64648L6.70703 6L9.35352 3.35352C9.54878 3.15825 9.54878 2.84175 9.35352 2.64648Z"
                fill="white"
                fill-opacity="0.3"
              />
            </svg>
          </div>
          <div class="text">{{ locales['exit'] }}</div>
        </div>
      </nav>
    </div>

    <div class="content-wrapper">
      <div class="content-header">
        <div class="label">
          {{
            viewingEmployee
              ? viewingEmployee.name + ' - ' + (locales['sales_history'] || 'Sales History')
              : tabLabel
          }}
        </div>
        <div class="buttons-wrapper">
          <div
            v-if="
              viewingEmployee ||
              (tab === 'vehicle-listing' && menuData.hasPermission('canCreateListing')) ||
              (tab === 'coupons' && menuData.hasPermission('canCreateCoupons')) ||
              (tab === 'employees' && menuData.hasPermission('canManageEmployees')) ||
              (tab === 'edit-ranks' && menuData.hasPermission('canEditRanks'))
            "
            class="create-button"
            :class="{ secondary: viewingEmployee }"
            @click="handleCreate"
          >
            <div class="icon">
              <!-- Back Icon -->
              <svg
                v-if="viewingEmployee"
                width="12"
                height="12"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <line x1="19" y1="12" x2="5" y2="12" />
                <polyline points="12 19 5 12 12 5" />
              </svg>
              <!-- Create/Hire Icon -->
              <svg
                v-else
                width="11"
                height="10"
                viewBox="0 0 11 10"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  fill-rule="evenodd"
                  clip-rule="evenodd"
                  d="M5.5 0C2.73858 0 0.5 2.23858 0.5 5C0.5 7.76142 2.73858 10 5.5 10C8.26142 10 10.5 7.76142 10.5 5C10.5 2.23858 8.26142 0 5.5 0ZM5.88462 3.46154C5.88462 3.24912 5.71242 3.07692 5.5 3.07692C5.28758 3.07692 5.11538 3.24912 5.11538 3.46154V4.61538H3.96154C3.74912 4.61538 3.57692 4.78758 3.57692 5C3.57692 5.21242 3.74912 5.38462 3.96154 5.38462H5.11538V6.53846C5.11538 6.75088 5.28758 6.92308 5.5 6.92308C5.71242 6.92308 5.88462 6.75088 5.88462 6.53846V5.38462H7.03846C7.25088 5.38462 7.42308 5.21242 7.42308 5C7.42308 4.78758 7.25088 4.61538 7.03846 4.61538H5.88462V3.46154Z"
                  fill="currentColor"
                />
              </svg>
            </div>
            <span>
              {{
                viewingEmployee
                  ? locales['back'] || 'Back'
                  : tab === 'employees'
                    ? locales['hire'] || 'Hire'
                    : locales['create'] || 'Create'
              }}
            </span>
          </div>

          <template
            v-if="
              tab === 'dashboard' &&
              menuData.myLicense &&
              menuData.shop &&
              menuData.myLicense.toLowerCase() === menuData.shop.owner?.toLowerCase()
            "
          >
            <div class="header-action-btn transfer" @click="openTransferPopup">
              <span>{{ locales['transfer_dealership'] || 'Transfer' }}</span>
            </div>
            <div class="header-action-btn sell" @click="openSellPopup">
              <span>{{ locales['sell_dealership'] || 'Sell' }}</span>
            </div>
          </template>

          <!-- Cart Button -->
          <div class="cart-btn" @click="menuData.openCartPopup()">
            <svg
              width="14"
              height="14"
              viewBox="0 0 14 14"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M13.9627 6.25876C13.8983 5.981 13.7741 5.72064 13.5987 5.49583C13.4207 5.27273 13.1962 5.09118 12.9407 4.96389C12.7393 4.86479 12.5206 4.80539 12.2967 4.78891C12.1826 3.56411 11.6398 2.41891 10.7638 1.55523C9.76639 0.559353 8.41448 0 7.00497 0C5.59545 0 4.24355 0.559353 3.24613 1.55523C2.37018 2.41891 1.8273 3.56411 1.7132 4.78891C1.4893 4.80539 1.27067 4.86479 1.06923 4.96389C0.812515 5.0892 0.587554 5.27107 0.411254 5.49583C0.234559 5.72015 0.110187 5.98109 0.047215 6.2596C-0.0157567 6.53811 -0.0157381 6.82717 0.0472694 7.10567L1.14622 11.6062C1.33537 12.2958 1.74636 12.9039 2.31569 13.3366C2.88502 13.7692 3.581 14.0024 4.29609 14H9.69285C10.4104 14.0007 11.1082 13.7654 11.6787 13.3303C12.2492 12.8951 12.6607 12.2844 12.8497 11.5922L13.9417 7.10567C14.0117 6.8285 14.0187 6.53873 13.9627 6.25876ZM4.79306 10.7523C4.79306 10.8915 4.73775 11.0251 4.6393 11.1235C4.54085 11.2219 4.40732 11.2773 4.26809 11.2773C4.12885 11.2773 3.99532 11.2219 3.89687 11.1235C3.79842 11.0251 3.74311 10.8915 3.74311 10.7523V7.99458C3.74311 7.85536 3.79842 7.72184 3.89687 7.62339C3.99532 7.52494 4.12885 7.46964 4.26809 7.46964C4.40732 7.46964 4.54085 7.52494 4.6393 7.62339C4.73775 7.72184 4.79306 7.85536 4.79306 7.99458V10.7523ZM7.52995 10.7523C7.52995 10.8212 7.51637 10.8895 7.48998 10.9532C7.4636 11.0169 7.42493 11.0748 7.37618 11.1235C7.32743 11.1722 7.26956 11.2109 7.20587 11.2373C7.14218 11.2637 7.07391 11.2773 7.00497 11.2773C6.93603 11.2773 6.86776 11.2637 6.80407 11.2373C6.74038 11.2109 6.6825 11.1722 6.63375 11.1235C6.58501 11.0748 6.54634 11.0169 6.51995 10.9532C6.49357 10.8895 6.47999 10.8212 6.47999 10.7523V7.99458C6.47999 7.85536 6.5353 7.72184 6.63375 7.62339C6.73221 7.52494 6.86574 7.46964 7.00497 7.46964C7.1442 7.46964 7.27773 7.52494 7.37618 7.62339C7.47464 7.72184 7.52995 7.85536 7.52995 7.99458V10.7523ZM10.2668 10.7523C10.2668 10.8915 10.2115 11.0251 10.1131 11.1235C10.0146 11.2219 9.88108 11.2773 9.74185 11.2773C9.60262 11.2773 9.46909 11.2219 9.37064 11.1235C9.27218 11.0251 9.21687 10.8915 9.21687 10.7523V7.99458C9.21687 7.85536 9.27218 7.72184 9.37064 7.62339C9.46909 7.52494 9.60262 7.46964 9.74185 7.46964C9.88108 7.46964 10.0146 7.52494 10.1131 7.62339C10.2115 7.72184 10.2668 7.85536 10.2668 7.99458V10.7523ZM2.77015 4.77491C2.88527 3.83534 3.31446 2.96221 3.9881 2.29716C4.78956 1.4996 5.87426 1.05185 7.00497 1.05185C8.13568 1.05185 9.22038 1.4996 10.0218 2.29716C10.6955 2.96221 11.1247 3.83534 11.2398 4.77491H2.77015Z"
                fill="white"
              />
            </svg>

            <span v-if="cartItemCount > 0" class="cart-badge">{{ cartItemCount }}</span>
          </div>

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

      <div class="content">
        <Dashboard v-if="tab === 'dashboard'" />
        <StockList v-if="tab === 'stock'" />
        <Orders v-if="tab === 'orders'" />
        <Sales v-if="tab === 'sales'" />
        <VehicleListing v-if="tab === 'vehicle-listing'" />
        <Coupons v-if="tab === 'coupons'" />
        <Employees v-if="tab === 'employees'" />
        <Ranks v-if="tab === 'edit-ranks'" />
      </div>
    </div>
  </div>
</template>

<style scoped>
.boss-menu {
  position: absolute;
  left: 50%;
  top: 50%;
  transform: translate(-50%, -50%);
  background: var(--background-primary);
  border-radius: 10px;
  height: 65vh;
  display: flex;
}

.header {
  width: 12vw;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-direction: column;
  padding: 1.5rem;
  border-right: 1px solid rgba(255, 255, 255, 0.1);
  gap: 1.3rem;
  height: 100%;
}

.title-wrapper {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  width: 100%;
  gap: 0.5rem;
}

.logo-wrapper {
  background: radial-gradient(
    137.14% 137.14% at 50% 50%,
    var(--primary-color-01) 0%,
    rgba(105, 255, 236, 0) 100%
  );
  border-radius: 5px;
  width: 4.4rem;
  height: 4.4rem;
  display: flex;
  align-items: center;
  justify-content: center;
}

.title {
  display: flex;
  align-items: center;
  gap: 0.2vw;
}

.title span:first-child {
  font-family: 'Poppins';
  font-weight: 700;
  font-size: 1.1rem;
  background: linear-gradient(
    106.13deg,
    var(--button-secondary-start) 5.82%,
    var(--button-secondary-end) 117.57%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  text-fill-color: transparent;
  text-shadow: 0px 18px 80px rgba(255, 255, 255, 0.6);
}

.title span:last-child {
  font-family: 'Christopher';
  font-weight: 500;
  font-size: 2rem;
  background: linear-gradient(
    94.32deg,
    var(--button-primary-start) 4.17%,
    var(--button-primary-end) 129.78%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  text-fill-color: transparent;
  text-shadow: 0px 18px 80px var(--primary-color-06);
}

.subtitle {
  font-family: 'Poppins';
  font-size: 0.8rem;
  text-align: center;
  color: rgba(255, 255, 255, 0.5);
  line-height: 100%;
}

nav {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
  flex: 1;
  overflow-y: auto;
  padding-right: 0.3rem;
}

nav::-webkit-scrollbar {
  width: 2px;
}

nav::-webkit-scrollbar-thumb {
  background: #ffffff05;
  border-radius: 4px;
}

nav .nav-item {
  display: flex;
  align-items: center;
  gap: 0.4rem;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 0.5rem;
  cursor: pointer;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.5);
  transition: all 0.1s ease-in-out;
}

nav .nav-item:active {
  transform: scale(0.98);
}

nav .nav-item .icon {
  width: 1.5rem;
  height: 1.5rem;
  background: rgba(255, 255, 255, 0.06);
  border-radius: 5px;
  display: flex;
  align-items: center;
  justify-content: center;
}

nav .nav-item .icon svg {
  width: 12px;
  height: 12px;
  object-fit: contain;
}

nav .nav-item:last-child {
  margin-top: auto;
}

.nav-item.active {
  background: var(--primary-color-01);
  border: 0.5px solid var(--primary-color);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  color: var(--text-primary);
}

.nav-item.active .icon svg path {
  fill: var(--primary-color);
  fill-opacity: 1;
}

nav .nav-item:not(.active):hover {
  background: rgba(255, 255, 255, 0.05);
}

.content-wrapper {
  padding: 1.5rem;
  width: 50vw;
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  height: 100%;
}

.content-header {
  width: 100%;
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 1rem;
  color: var(--text-primary);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  display: flex;
  justify-content: space-between;
  align-items: center;
  height: 3.5rem;
}

.content-header .close-btn {
  width: 1.9rem;
  height: 1.9rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: radial-gradient(
    213.33% 213.33% at 50% 50%,
    rgba(153, 153, 153, 0.05) 0%,
    rgba(255, 255, 255, 0.1) 100%
  );
  border-radius: 5px;
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.content-header .close-btn:hover {
  background: radial-gradient(
    213.33% 213.33% at 50% 50%,
    rgba(153, 153, 153, 0.1) 0%,
    rgba(255, 255, 255, 0.2) 100%
  );
}

.close-btn:active {
  transform: scale(0.9);
}

.content {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  height: calc(100% - 5rem);
}

.buttons-wrapper {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.buttons-wrapper .create-button {
  background: var(--primary-color-01);
  border: 0.5px dashed var(--primary-color);
  border-radius: 5px;
  display: flex;
  height: 1.9rem;
  align-items: center;
  gap: 0.3rem;
  padding: 0 1.4rem;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: var(--primary-color);
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.buttons-wrapper .create-button.secondary {
  border-style: solid;
  background: rgba(255, 255, 255, 0.05);
  color: #fff;
  border-color: rgba(255, 255, 255, 0.1);
}

.create-button .icon {
  display: flex;
  align-items: center;
  justify-content: center;
}

.create-button:hover {
  background: var(--primary-color-02);
}

.create-button:active {
  transform: scale(0.95);
}

.header-action-btn {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.5rem 0.8rem;
  border-radius: 5px;
  cursor: pointer;
  transition: all 0.2s ease-in-out;
  border: 1px solid rgba(255, 255, 255, 0.05);
  font-family: 'Poppins';
  font-size: 0.75rem;
  font-weight: 500;
}

.header-action-btn.transfer {
  background: var(--primary-color-01);
  color: var(--primary-color);
  border-color: var(--primary-color-02);
}

.header-action-btn.transfer:hover {
  background: var(--primary-color-02);
}

.header-action-btn.sell {
  background: rgba(224, 57, 57, 0.08);
  color: #ff4d4d;
  border-color: rgba(224, 57, 57, 0.15);
}

.header-action-btn.sell:hover {
  background: rgba(224, 57, 57, 0.15);
}

.header-action-btn .icon {
  display: flex;
}

.header-action-btn:active {
  transform: scale(0.95);
}

.cart-btn {
  position: relative;
  width: 2rem;
  height: 2rem;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 6px;
  cursor: pointer;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.08);
  color: rgba(255, 255, 255, 0.6);
  transition: all 0.15s ease;
  flex-shrink: 0;
}

.cart-btn:hover {
  background: var(--primary-color-01);
  border-color: var(--primary-color);
  color: var(--primary-color);
}

.cart-btn:active {
  transform: scale(0.92);
}

.cart-badge {
  position: absolute;
  top: -7px;
  right: -7px;
  background: var(--primary-color);
  color: #000;
  font-size: 0.65rem;
  font-weight: 700;
  border-radius: 50%;
  width: 16px;
  height: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.8);
  animation: badge-pop 0.2s ease;
}

@keyframes badge-pop {
  0% {
    transform: scale(0.5);
  }
  80% {
    transform: scale(1.2);
  }
  100% {
    transform: scale(1);
  }
}
</style>
