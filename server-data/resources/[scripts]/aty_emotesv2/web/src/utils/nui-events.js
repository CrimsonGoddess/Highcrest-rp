import { useMenuData } from '@/stores/data'

export default function () {
  const menuData = useMenuData()

  window.addEventListener('message', ({ data }) => {
    switch (data.action) {
      case 'openMenu':
        menuData.toggleMenu(true)
        break

      case 'setEmotes':
        menuData.setEmotes(data.emotes)
        break

      case 'setRequest':
        menuData.setRequest(data.request)
        break

      case 'playQuickEmote':
        menuData.playQuickEmote(data.index)
        break

      case 'setLocales':
        menuData.setLocales(data.locales)
        break

      case 'closeMenu':
        menuData.toggleMenu(false)
        break

      default:
        break
    }
  })
}
