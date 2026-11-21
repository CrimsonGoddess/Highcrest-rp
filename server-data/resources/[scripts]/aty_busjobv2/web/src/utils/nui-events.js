import { useMenuData } from '@/stores/data'

export default function () {
  const menuData = useMenuData()

  window.addEventListener('message', ({ data }) => {
    switch (data.action) {
      case 'openMenu':
        menuData.toggleMenu(true)
        menuData.setRoutes(data.routes)
        menuData.setRecentRoutes(data.recentRoutes)
        menuData.setProfilePicture(data.profilePicture)
        menuData.setExp(data.exp)
        menuData.setLevel(data.level)
        menuData.setName(data.name)

      case 'setRouteData':
        menuData.setRouteData(data.data)
        break

      case 'updateNextStop':
        menuData.updateNextStop(data.stop)
        break

      case 'updatePassengers':
        menuData.updatePassengers(data.passengers)
        break

      case 'updateTicketPrice':
        menuData.updateTicketPrice(data.ticketPrice)
        break

      case 'addError':
        menuData.addError(data.data)
        break

      case 'addNotification':
        menuData.addNotification(data.data)
        break

      case 'updateError':
        menuData.updateError(data.title, data.text, data.id)
        break

      case 'updateNotification':
        menuData.updateNotification(data.title, data.text, data.id)
        break

      case 'deleteError':
        menuData.deleteError(data.id)
        break

      case 'deleteNotification':
        menuData.deleteNotification(data.id)
        break

      default:
        break
    }
  })
}
