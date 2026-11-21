import { fetchNui } from '@/utils'
import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useMenuData = defineStore('menuData', {
  state: () => {
    return {
      open: false,
      loading: false,
      page: 'dashboard',
      money: 0,
      activeCategory: 'all',
      categories: [],
      craftings: [],
      craftItems: [],
      basket: [],
      shopItems: [],
      upgrades: [],
      workers: [],
      selectedItem: [],
      orders: [],
      playersWithAccess: [
        {
          name: 'Player 1',
          image: 'player-1.png'
        },
        {
          name: 'Player 2',
          image: 'player-1.png'
        },
        {
          name: 'Player 3',
          image: 'player-1.png'
        }
      ],
      activeWorkers: [
        {
          active: true,
          name: 'Worker 1',
          image: 'worker-1.png'
        },

        {
          active: false,
          name: 'Worker 2',
          image: 'worker-1.png'
        }
      ],
      popUpData: {
        active: false
      }
    }
  },

  actions: {
    setLoading(val) {
      this.loading = val
    },

    closeMenu() {
      this.open = false
      fetchNui('close')
    },

    toggleMenu(val) {
      this.open = val
    },

    setPage(val) {
      this.page = val

      if (val === 'dashboard') {
        if (this.basket.length > 0) {
          this.clearBasket()
        }
      }
    },

    setPopUpData(data) {
      this.popUpData = {
        active: true,
        ...data
      }
    },

    closePopUp() {
      this.popUpData = {
        active: false
      }

      if (this.page === 'none') {
        this.open = false
        fetchNui('close')
      }
    },

    setMoney(money) {
      this.money = money
    },

    setCategories(categories) {
      this.categories = categories
    },

    setWorkers(workers) {
      this.workers = workers
      console.log(this.workers)
    },

    setUpgrades(upgrades) {
      console.log(upgrades)
      this.upgrades = upgrades
    },

    setShopItems(items) {
      this.shopItems = items
    },

    setActiveWorkers(workers) {
      this.activeWorkers = workers
    },

    setAccessedPlayers(players) {
      this.playersWithAccess = players
    },

    setCraftItems(items) {
      this.craftItems = items
    },

    setCraftingData(craftings) {
      this.craftings = craftings
    },

    removePlayer(player) {
      const index = this.playersWithAccess.findIndex((p) => p.name === player.name)
      this.playersWithAccess.splice(index, 1)
    },

    removeWorker(workerName) {
      const index = this.activeWorkers.findIndex((w) => w.name === workerName)
      this.activeWorkers.splice(index, 1)
    },

    addOrder(item) {
      item.remaining = ref(item.orderTime)
      let endTime = item.endTime
      item.id = Math.random().toString(36).substring(2, 11)

      const interval = setInterval(async () => {
        const now = Date.now() / 1000

        const remaining = endTime - now

        if (remaining > 0) {
          item.remaining.value = remaining
        } else {
          item.remaining.value = 0
          clearInterval(interval)

          if (!item.finished) {
            await fetchNui('orderComplete', {
              finished: item.finished,
              startTime: item.startTime
            })
          }
        }
      }, 1000)

      this.orders.unshift(item)
    },

    deleteCrafting(craft) {
      const index = this.craftings.findIndex((c) => c.id === craft.id)
      this.craftings.splice(index, 1)
    },

    deleteOrder(order) {
      const index = this.orders.findIndex((o) => o.id === order.id)
      this.orders.splice(index, 1)
    },

    addCrafting(item) {
      item.remaining = ref(item.craftTime)
      let endTime = item.endTime
      item.id = Math.random().toString(36).substring(2, 11)

      const interval = setInterval(async () => {
        const now = Date.now() / 1000

        const remaining = endTime - now

        if (remaining > 0) {
          item.remaining.value = remaining
        } else {
          item.remaining.value = 0
          clearInterval(interval)

          if (!item.finished) {
            await fetchNui('craftingComplete', {
              name: item.item,
              amount: item.itemAmount,
              finished: item.finished,
              startTime: item.startTime
            })
          }
        }
      }, 1000)

      this.craftings.unshift(item)
    },

    async toggleWorker(workerName) {
      this.setLoading(true)
      let resp = await fetchNui('toggleWorker', workerName)

      if (resp) {
        this.workers.forEach((worker) => {
          if (worker.name === workerName) {
            worker.active = !worker.active
          }
        })
      }

      this.setLoading(false)
    },

    async purchaseWorker(worker) {
      this.setLoading(true)
      let resp = await fetchNui('purchaseWorker', worker)

      if (resp) {
        this.money = resp.money
        this.activeWorkers = resp.activeWorkers
      }

      this.setLoading(false)
    },

    async purchaseLevel(upgrade) {
      const upgradeIndex = this.upgrades.findIndex((u) => u.id === upgrade.id)
      const upgradeData = this.upgrades[upgradeIndex]

      this.setLoading(true)
      let resp = await fetchNui('purchaseLevel', upgradeData)

      if (resp) {
        this.money = resp.money
        this.upgrades = resp.upgrades
      }

      this.setLoading(false)
    },

    clearBasket() {
      this.basket = []
    },

    updateBasket(item, isIncrement, amount) {
      const itemIndex = this.basket.findIndex((i) => i.name === item.name)

      if (amount < 0) {
        return
      }

      if (itemIndex === -1 && isIncrement) {
        this.basket.push({
          ...item,
          quantity: amount
        })
      } else if (itemIndex !== -1 && isIncrement) {
        this.basket[itemIndex].quantity += amount
      } else if (itemIndex !== -1 && isIncrement === false) {
        this.basket[itemIndex].quantity -= amount

        if (this.basket[itemIndex].quantity <= 0) {
          this.basket.splice(itemIndex, 1)
        }
      } else if (itemIndex !== -1 && isIncrement === null) {
        this.basket[itemIndex].quantity = amount

        if (this.basket[itemIndex].quantity <= 0) {
          this.basket.splice(itemIndex, 1)
        }
      } else if (itemIndex === -1 && !isIncrement === null) {
        this.basket.push({
          ...item,
          quantity: amount
        })
      }
    },

    setActiveCategory(category) {
      if (this.activeCategory === category) {
        this.activeCategory = 'all'
        return
      }

      this.activeCategory = category
    },

    async setCraftItem(item) {
      if (this.selectedItem.name === item.name) {
        this.setLoading(true)
        let resp = await fetchNui('craftItem', item)
        if (resp) {
          this.selectedItem = []
          this.money = resp[0]
          this.addCrafting(resp[1])
        }

        this.setLoading(false)
      } else {
        this.selectedItem = item
        this.selectedItem.amount = 1
      }
    },

    setItemAmount(item, increase) {
      if (this.selectedItem.name === item.name) {
        if (increase) {
          this.selectedItem.amount++
        } else {
          this.selectedItem.amount--
        }
      } else {
        this.selectedItem = item
        this.selectedItem.amount = 1
      }

      if (this.selectedItem.amount < 1) {
        this.selectedItem.amount = 1
      }
    }
  }
})
