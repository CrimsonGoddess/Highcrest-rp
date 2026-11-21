import { useMenuData } from '@/stores/data'

export default function () {
  const menuData = useMenuData()

  window.addEventListener('message', ({ data }) => {
    switch (data.action) {
      case 'openMenu':
        menuData.toggleMenu(true)
        break

      case 'showWeedInfo':
        menuData.setWeedData(data.weed)
        menuData.setWeedCard(data.onScreen)
        menuData.toggleKey(false)
        break

      case 'showPurchaseBuilding':
        menuData.setPurchaseBuilding(data.building)
        break

      case 'toggleInviteMenu':
        menuData.toggleInviteMenu(data.toggle)
        break

      case 'toggleIdentifyMenu':
        menuData.toggleIdentifyMenu(data.toggle)
        menuData.setIdentifyData(data.data)
        break

      case 'toggleShopMenu':
        menuData.toggleShopMenu(data.toggle)
        menuData.setShopData(data.items)
        break

      case 'toggleRollMenu':
        menuData.toggleRollCard(data.toggle)
        break

      case 'toggleLowPriceMenu':
        menuData.toggleLowPriceMenu(data.toggle)
        break

      case 'showKey':
        menuData.toggleKey(true)
        break

      case 'setKeyCoords':
        menuData.setKeyCoords(data.x, data.y)
        menuData.toggleKey(data.onScreen)
        break

      case 'toggleBagMenu':
        menuData.toggleBagCard(data.toggle)
        break

      default:
        break
    }
  })
}
