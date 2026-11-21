import { fetchNui } from '@/utils'
import { defineStore } from 'pinia'

export const useMenuData = defineStore('menuData', {
  state: () => {
    return {
      open: false,

      weedCard: false,
      playerCard: false,
      claimCard: false,
      inviteCard: false,
      shopPage: false,
      rollCard: false,
      lowPriceCard: false,
      showKey: false,
      bagCard: false,

      keyCoords: {
        x: 0,
        y: 0
      },

      buildingPrice: 0,
      buildingName: '',

      shopItems: [],
      basket: [],
      weedData: {},
      fingerprints: []
    }
  },

  actions: {
    toggleMenu(val) {
      this.open = val
    },

    setWeedData(data) {
      this.weedData = data
    },

    setWeedCard(val) {
      this.weedCard = val
    },

    toggleInviteMenu(val) {
      this.inviteCard = val
    },

    toggleIdentifyMenu(val) {
      this.playerCard = val

      if (!val) {
        this.fingerprints = []
        fetchNui('closeMenu')
      }
    },

    toggleShopMenu(val) {
      this.shopPage = val
    },

    toggleRollCard(val) {
      this.rollCard = val

      if (!val) {
        fetchNui('closeMenu')
      }
    },

    toggleBagCard(val) {
      this.bagCard = val

      if (!val) {
        fetchNui('closeMenu')
      }
    },

    toggleLowPriceMenu(val) {
      this.lowPriceCard = val
    },

    toggleKey(val) {
      this.showKey = val
    },

    setKeyCoords(x, y) {
      this.keyCoords.x = x
      this.keyCoords.y = y
    },

    setShopData(data) {
      this.shopItems = data
    },

    setIdentifyData(data) {
      this.fingerprints = data
    },

    setPurchaseBuilding(val) {
      this.claimCard = true
      this.buildingPrice = val.price
      this.buildingName = val.name
    },

    closePurchaseBuilding() {
      this.claimCard = false
      this.buildingPrice = 0
      this.buildingName = ''

      fetchNui('closeMenu')
    },

    addToBasket(item) {
      const itemIndex = this.basket.findIndex((i) => i.name === item.name)
      if (itemIndex !== -1) {
        this.basket[itemIndex].amount += 1
      } else {
        this.basket.push({ ...item, amount: 1 })
      }

      this.basket = this.basket.filter((i) => i.amount > 0)
    },

    removeFromBasket(item) {
      const itemIndex = this.basket.findIndex((i) => i.name === item.name)
      if (itemIndex !== -1) {
        this.basket[itemIndex].amount -= 1
        if (this.basket[itemIndex].amount <= 0) {
          this.basket.splice(itemIndex, 1)
        }
      }
    },

    clearBasket() {
      this.basket = []
    },

    isInBasket(item) {
      return this.basket.some((i) => i.name === item.name)
    },

    addAmount(item) {
      const itemIndex = this.basket.findIndex((i) => i.name === item.name)
      if (itemIndex !== -1) {
        this.basket[itemIndex].amount += 1
      }
    },

    removeAmount(item) {
      const itemIndex = this.basket.findIndex((i) => i.name === item.name)
      if (itemIndex !== -1) {
        this.basket[itemIndex].amount -= 1
        if (this.basket[itemIndex].amount <= 0) {
          this.basket.splice(itemIndex, 1)
        }
      }
    }
  }
})
