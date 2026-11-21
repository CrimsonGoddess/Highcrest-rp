import { fetchNui } from '@/utils'
import { defineStore } from 'pinia'

export const useMenuData = defineStore('menuData', {
  state: () => {
    return {
      open: false,
      level: 1,
      exp: 1230,
      name: 'Guest',
      profilePicture: 'https://randomuser.me/api/portraits/lego/6.jpg',
      selectedRoute: 0,
      errors: [],
      notifications: [],
      routeData: {
        active: false,
        nextStop: 'Test Route',
        ticketPrice: 12,
        passengers: 12
      },
      routes: [
        {
          routeName: 'Test Route',
          stops: 12,
          time: '15:00',
          price: 12,
          activeWorkers: 3,
          salary: 1000,
          minRoutes: 3
        },
        {
          routeName: 'Test Route 2',
          stops: 15,
          time: '17:00',
          price: 20,
          activeWorkers: 6,
          salary: 1000,
          minRoutes: 3
        },
        {
          routeName: 'Test Route 3',
          stops: 15,
          time: '17:00',
          price: 20,
          activeWorkers: 6,
          salary: 1000,
          minRoutes: 5
        },
        {
          routeName: 'Test Route 3',
          stops: 15,
          time: '17:00',
          price: 20,
          activeWorkers: 6,
          salary: 1000,
          minRoutes: 6
        }
      ],
      recentRoutes: [
        {
          routeName: 'Test Route 3',
          time: '12/12/2021 15:00'
        },
        {
          routeName: 'Test Route 2',
          time: '12/15/2021 11:00'
        },
        {
          routeName: 'Test Route 1',
          time: '12/15/2022 17:00'
        },
        {
          routeName: 'Test Route 52',
          time: '12/15/2023 15:00'
        }
      ]
    }
  },

  actions: {
    toggleMenu(val) {
      this.open = val

      if (!val) {
        fetchNui('closeMenu')
      }
    },

    setSelectedRoute(val) {
      this.selectedRoute = val
    },

    setRoutes(val) {
      this.routes = val
    },

    setRecentRoutes(val) {
      this.recentRoutes = val
    },

    setProfilePicture(val) {
      this.profilePicture = val
    },

    setExp(val) {
      this.exp = val
    },

    setLevel(val) {
      this.level = val
    },

    setName(val) {
      this.name = val
    },

    async startJob() {
      let resp = await fetchNui('startJob', this.routes[this.selectedRoute].name)

      if (!resp) {
        console.error('Failed to start job')
      } else {
        this.open = false
      }
    },

    setRouteData(val) {
      this.routeData = val
    },

    updateNextStop(val) {
      this.routeData.nextStop = val
    },

    updatePassengers(val) {
      this.routeData.passengers = val
    },

    updateTicketPrice(val) {
      this.routeData.ticketPrice = val
    },

    addError(val) {
      let index = this.errors.findIndex((error) => error.id === val.id)

      if (index !== -1) {
        return
      }

      this.errors.push(val)
    },

    updateError(title, text, id) {
      let index = this.errors.findIndex((error) => error.id === id)

      if (index === -1) {
        return
      }

      this.errors[index].title = title
      this.errors[index].text = text
    },

    deleteError(id) {
      let index = this.errors.findIndex((error) => error.id === id)

      if (index === -1) {
        return
      }

      this.errors.splice(index, 1)
    },

    addNotification(val) {
      let index = this.notifications.findIndex((notification) => notification.id === val.id)

      if (index !== -1) {
        return
      }

      this.notifications.push(val)
    },

    updateNotification(title, text, id) {
      let index = this.notifications.findIndex((notification) => notification.id === id)

      if (index === -1) {
        return
      }

      this.notifications[index].title = title
      this.notifications[index].text = text
    },

    deleteNotification(id) {
      let index = this.notifications.findIndex((notification) => notification.id === id)

      if (index === -1) {
        return
      }

      this.notifications.splice(index, 1)
    }
  }
})
