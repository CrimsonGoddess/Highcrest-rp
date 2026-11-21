import { fetchNui } from '@/utils'
import { defineStore } from 'pinia'

export const useMenuData = defineStore('menuData', {
  state: () => {
    return {
      menu: 'none',
      selectedVehicle: null,
      selectedPeriod: 'daily',
      popupData: {},
      hide: false,
      dealerships: [],
      listedVehicles: [],
      sales: [],
      vehicles: [],
      directSaleVehicles: [],
      installments: [],
      tab: 'dashboard',
      balance: 50000,
      locales: {},
      coupons: [],
      orders: [
        {
          label: 'Trufader Adder',
          price: 1000000,
          quantity: 1,
          status: 0,
          date: '2024-10-01'
        }
      ],
      shop: null,
      maxInstallmentMonths: 24,
      loaderDelay: 100,
      testDriveActive: false,
      viewingEmployee: null,
      myLicense: null,
      isAdmin: false,
      employees: [],
      ranks: {},
      cart: [],
      maxCartItems: 5
    }
  },
  getters: {
    hasPermission: (state) => (permission) => {
      if (state.isAdmin) return true

      if (!state.myLicense || !state.shop) return false

      const myLicense = state.myLicense.toLowerCase()
      const ownerLicense = state.shop.owner ? state.shop.owner.toLowerCase() : null

      if (myLicense === ownerLicense) return true

      const employee = state.employees.find(
        (emp) => emp.license && emp.license.toLowerCase() === myLicense
      )
      if (!employee || !employee.rank) return false

      const rankName = Object.keys(state.ranks).find(
        (r) => r.toLowerCase() === employee.rank.toLowerCase()
      )
      const rank = rankName ? state.ranks[rankName] : null

      if (!rank) return false

      const permissions = rank.permissions || rank
      return !!permissions[permission]
    },

    getDriveTime() {
      return this.testDriveTime
    },

    getVehicleList() {
      return this.vehicles
    },

    cartTotal(state) {
      return state.cart.reduce((sum, item) => sum + item.unitPrice * item.quantity, 0)
    },

    cartItemCount(state) {
      return state.cart.reduce((sum, item) => sum + item.quantity, 0)
    },

    getIsVehicleDiscountedAndPrice: () => (vehicle) => {
      if (!vehicle) return { hasDiscount: false, discountedPrice: 0, originalPrice: 0 }

      const now = Math.floor(Date.now() / 1000)
      const hasDiscount =
        vehicle.discount &&
        typeof vehicle.discount === 'object' &&
        vehicle.discount.percentage > 0 &&
        (vehicle.discount.limit === undefined || vehicle.discount.limit > 0) &&
        (vehicle.discount.endTime === undefined || vehicle.discount.endTime > now)

      const sellingPrice = vehicle.sellingPrice || vehicle.price || 0
      const discountedPrice = hasDiscount
        ? Math.floor(sellingPrice * (1 - vehicle.discount.percentage / 100))
        : sellingPrice

      return {
        hasDiscount: !!hasDiscount,
        discountedPrice,
        originalPrice: sellingPrice
      }
    }
  },

  actions: {
    async selectVehicle(vehicle) {
      if (this.loading) return

      let loadingTimeout = setTimeout(() => {
        this.loading = true
      }, this.loaderDelay || 100)

      const safetyTimeout = setTimeout(() => {
        if (this.loading) {
          this.loading = false
          fetchNui('notify', {
            message: this.locales.vehicle_loading_timeout || 'Vehicle loading timeout',
            type: 'error'
          })
        }
      }, 2500)

      let vehicleData = await fetchNui('selectVehicle', vehicle)

      clearTimeout(loadingTimeout)
      clearTimeout(safetyTimeout)
      this.loading = false

      if (vehicleData) {
        this.selectedVehicle = vehicleData
      }
    },

    addDealership(dealership) {
      this.dealerships.push(dealership)
    },

    setLocales(data) {
      if (data && data.locales) {
        this.locales = data.locales
      }
      if (data && data.loaderDelay) {
        this.loaderDelay = data.loaderDelay
      }
    },

    setHide(value) {
      this.hide = value
    },

    closeMenu() {
      this.menu = 'none'
      this.popupData = {}
      this.vehicles = []
      this.selectedVehicle = null
      this.orders = []
      this.sales = []
      this.balance = 0

      fetchNui('closeMenu', {})
      this.cart = []
    },

    addListing(vehicle) {
      this.listedVehicles.push(vehicle)
    },

    removeListing(vehicle) {
      this.listedVehicles = this.listedVehicles.filter((v) => v.vehicle !== vehicle)
    },

    setDealerships(dealerships) {
      this.dealerships = dealerships
    },

    deleteDealership(name) {
      for (let i = 0; i < this.dealerships.length; i++) {
        if (this.dealerships[i].name === name) {
          this.dealerships.splice(i, 1)
          break
        }
      }
    },

    updateDealership(name, data) {
      const index = this.dealerships.findIndex((dealership) => dealership.name === name)

      if (index !== -1) {
        this.dealerships[index] = { ...this.dealerships[index], ...data }
      }
    },

    setSelectedVehicle(vehicle) {
      this.selectedVehicle = vehicle
    },

    setMenu(menu) {
      this.menu = menu
    },

    setVehicles(vehicles) {
      this.vehicles = vehicles
    },

    setOrders(orders) {
      this.orders = orders
    },

    setListedVehicles(vehicles) {
      this.listedVehicles = vehicles
    },

    setCoupons(coupons) {
      this.coupons = coupons
    },

    setDirectSaleVehicles(vehicles) {
      this.directSaleVehicles = vehicles
    },

    setSales(sales) {
      this.sales = sales
    },

    setInstallments(data) {
      this.installments = Array.isArray(data) ? data : []
    },

    updateInstallment(id, data) {
      const index = this.installments.findIndex((i) => i.id === id)
      if (index !== -1) {
        this.installments[index] = data
      }
    },

    removeInstallment(id) {
      this.installments = this.installments.filter((i) => i.id !== id)
    },

    setBalance(balance) {
      this.balance = balance
    },

    setTab(tab) {
      this.tab = tab
    },

    setShop(shop) {
      this.shop = shop
      if (shop?.myLicense) {
        this.myLicense = shop.myLicense
      }
      if (shop?.isAdmin !== undefined) {
        this.isAdmin = !!shop.isAdmin
      }
    },

    setMaxInstallmentMonths(months) {
      this.maxInstallmentMonths = months
    },

    setMaxCartItems(value) {
      this.maxCartItems = value
    },

    addToCart(vehicle, quantity) {
      const qty = Number(quantity)
      if (!qty || qty <= 0) return false

      const existing = this.cart.find((item) => item.model === vehicle.model)
      const currentTotal = this.cart.reduce((sum, item) => sum + item.quantity, 0)

      if (existing) {
        const newQty = existing.quantity + qty
        if (currentTotal - existing.quantity + newQty > this.maxCartItems) return false
        existing.quantity = newQty
      } else {
        if (currentTotal + qty > this.maxCartItems) return false
        this.cart.push({
          model: vehicle.model,
          label: vehicle.label,
          quantity: qty,
          unitPrice: vehicle.price
        })
      }
      return true
    },

    removeFromCart(model) {
      this.cart = this.cart.filter((item) => item.model !== model)
    },

    updateCartQuantity(model, quantity) {
      const qty = Number(quantity)
      if (!qty || qty <= 0) {
        this.removeFromCart(model)
        return
      }
      const item = this.cart.find((i) => i.model === model)
      if (!item) return
      const otherTotal = this.cart.reduce(
        (sum, i) => (i.model !== model ? sum + i.quantity : sum),
        0
      )
      if (otherTotal + qty > this.maxCartItems) return
      item.quantity = qty
    },

    clearCart() {
      this.cart = []
    },

    async placeCartOrder() {
      if (this.cart.length === 0) return false
      const items = this.cart.map((item) => ({ model: item.model, quantity: item.quantity }))
      const resp = await fetchNui('orderCart', { items })
      if (resp) {
        this.orders = resp
        this.cart = []
      }
      return resp
    },

    closePopup() {
      this.popupData = {}
    },

    setPopupData(data) {
      this.popupData = data
    },

    openCartPopup() {
      this.setPopupData({
        active: true,
        type: 'cart',
        title: this.locales['cart'] || 'Order Cart',
        description: this.locales['cart_description'] || 'Manage your vehicle order',
        button: {
          label: this.locales['confirm_order'] || 'Confirm Order',
          action: () => this.placeCartOrder()
        },
        secondaryButton: {
          label: this.locales['cancel'] || 'Cancel',
          action: () => this.closePopup()
        }
      })
    },

    setPopup(data) {
      this.popupData = data
    },

    setSelectedPeriod(period) {
      this.selectedPeriod = period
    },

    async depositMoney(amount) {
      let amountNum = Number(amount)

      if (amountNum <= 0 || isNaN(amountNum) || amountNum === 0) {
        fetchNui('notify', { message: 'Invalid amount', type: 'error' })
        return
      }

      let resp = await fetchNui('depositMoney', amountNum)

      if (resp) {
        this.balance += amountNum
      }

      return resp
    },

    async withdrawMoney(amount) {
      let amountNum = Number(amount)
      if (amountNum <= 0 || isNaN(amountNum) || amountNum === 0) {
        fetchNui('notify', { message: 'Invalid amount', type: 'error' })
        return
      }

      if (this.balance >= amountNum) {
        let resp = await fetchNui('withdrawMoney', amountNum)
        if (resp) {
          this.balance -= amountNum
        }
        return resp
      }

      return false
    },

    async editVehiclePrice(model, newPrice) {
      const vehicle = this.vehicles.find((v) => v.model === model)

      if (vehicle) {
        let price = Number(newPrice)
        let resp = await fetchNui('editVehiclePrice', { model: model, price: price })

        if (resp) {
          vehicle.sellingPrice = price
        }
      }
    },

    async orderVehicle(model, amount) {
      const vehicle = this.vehicles.find((v) => v.model === model)

      if (vehicle) {
        let quantity = Number(amount)
        let resp = await fetchNui('orderVehicle', { model: model, quantity: quantity })

        if (resp) {
          this.orders = resp
        }

        return resp
      }
    },

    async cancelOrder(orderId) {
      let resp = await fetchNui('cancelOrder', { id: orderId })

      if (resp) {
        this.orders = this.orders.filter((order) => order.id !== orderId)
      }
    },

    setOrderStatus(order) {
      const existingOrder = this.orders.find((o) => o.id === order.id)

      if (existingOrder) {
        Object.assign(existingOrder, order)

        const vehicle = this.vehicles.find((v) => v.model === existingOrder.label)

        if (vehicle) {
          vehicle.stock += existingOrder.quantity
        }
      }
    },

    setTestDriveActive(value) {
      this.testDriveActive = value
    },

    setTestDriveTime(value) {
      this.testDriveTime = value
    },

    setEmployees(employees) {
      this.employees = Array.isArray(employees) ? employees : []
    },

    setRanks(ranks) {
      this.ranks = ranks || {}
    },

    async sendHireRequest(targetId) {
      if (!this.shop?.name || !targetId) {
        return false
      }

      try {
        const res = await fetchNui('sendHireRequest', {
          shopName: this.shop.name,
          targetId: targetId
        })
        return res
      } catch (err) {
        return false
      }
    },

    async respondToHireRequest(shopName, bossId, accepted) {
      const res = await fetchNui('respondToHireRequest', {
        shopName,
        bossId,
        accepted
      })
      return res
    },

    async fireEmployee(targetLicense) {
      const resp = await fetchNui('fireEmployee', {
        shopName: this.shop?.name,
        targetLicense: targetLicense
      })
      if (resp) {
        this.employees = resp
      }
      return resp
    },

    async updateEmployee(targetLicense, rank, commission) {
      const resp = await fetchNui('updateEmployee', {
        shopName: this.shop?.name,
        targetLicense: targetLicense,
        rank: rank,
        commission: commission
      })
      if (resp) {
        this.employees = resp
      }
      return resp
    },

    async updateRanks(ranks) {
      const resp = await fetchNui('updateRanks', {
        shopName: this.shop?.name,
        ranks: ranks
      })
      if (resp) {
        this.ranks = ranks
      }
      return resp
    },

    setViewingEmployee(employee) {
      this.viewingEmployee = employee
    },

    clearViewingEmployee() {
      this.viewingEmployee = null
    },

    async sellDealership(shopName) {
      let resp = await fetchNui('sellDealership', { shopName })
      if (resp) {
        this.closeMenu()
      }
      return resp
    },

    async sendTransferOffer(data) {
      let resp = await fetchNui('sendTransferOffer', data)
      return resp
    }
  }
})
