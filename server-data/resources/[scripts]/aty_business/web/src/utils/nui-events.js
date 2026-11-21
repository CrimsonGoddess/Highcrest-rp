import { useMenuData } from '@/stores/data'
import { formatMoney } from '.'

export default function () {
  const menuData = useMenuData()

  window.addEventListener('message', ({ data }) => {
    switch (data.action) {
      case 'openPurchaseMenu':
        menuData.setPage('none')
        menuData.toggleMenu(true)
        menuData.setPopUpData({
          title: 'Purchase',
          subtitle: data.business.name,
          image: data.business.image,
          button: 'Purchase',
          action: 'purchase',
          inputs: [
            {
              value: formatMoney(data.business.price),
              title: 'Price',
              name: 'price',
              placeholder: formatMoney(data.business.price),
              text: formatMoney(data.business.price),
              disabled: true,
              icon: 'price-tag.png'
            },
            {
              value: Object.values(data.business.workers).length + ' Employees',
              title: 'Capacity',
              name: 'capacity',
              placeholder: Object.values(data.business.workers).length + ' Employees',
              text: Object.values(data.business.workers).length + ' Employees',
              disabled: true,
              icon: 'employee.png'
            }
          ]
        })
        break

      case 'setCraftings':
        Object.values(data.craftings).forEach((craft) => {
          menuData.addCrafting(craft)
        })
        break

      case 'setCraftingData':
        menuData.setCraftingData(data.craftings)
        break

      case 'setOrders':
        Object.values(data.orders).forEach((order) => {
          menuData.addOrder(order)
        })
        break

      case 'setOrderData':
        menuData.setOrderData(data.orders)
        break

      case 'openBusiness':
        menuData.setCategories(data.business.categories)
        menuData.setShopItems(data.business.shopItems)
        menuData.setWorkers(data.business.workers)
        menuData.setUpgrades(data.business.upgrades)
        menuData.setActiveWorkers(data.business.activeWorkers)
        menuData.setAccessedPlayers(data.business.accessedPlayers)
        menuData.setMoney(data.business.money)
        menuData.setCraftItems(data.business.craftItems)
        menuData.setActiveCategory('all')
        menuData.setPage('dashboard')
        menuData.toggleMenu(true)
        break

      case 'closeMenu':
        menuData.toggleMenu(false)
        menuData.setCategories([])
        menuData.setShopItems([])
        menuData.setWorkers([])
        menuData.setUpgrades([])
        menuData.setActiveWorkers([])
        menuData.setAccessedPlayers([])
        menuData.setMoney(0)
        menuData.setCraftItems([])
        menuData.setActiveCategory('all')
        menuData.setPage('none')
        menuData.closePopUp()
        break

      case 'close':
        menuData.toggleMenu(false)
        menuData.closePopUp()
        break

      case 'setAccessedPlayers':
        menuData.setAccessedPlayers(data.players)
        menuData.closePopUp()
        break

      default:
        break
    }
  })
}
