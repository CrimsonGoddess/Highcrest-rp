import { useMenuData } from '@/stores/data'
import { fetchNui } from '@/utils'

// Function to apply colors from config to CSS variables
function applyColors(colors) {
  if (!colors) return

  const root = document.documentElement

  // Helper function to normalize hex color (strip alpha if present)
  const normalizeHex = (hex) => {
    if (!hex) return hex
    // If hex is 9 characters (#RRGGBBAA), strip the alpha
    if (hex.length === 9) {
      return hex.substring(0, 7)
    }
    return hex
  }

  // Helper function to convert hex to RGB values
  const hexToRgb = (hex) => {
    const normalized = normalizeHex(hex)
    if (!normalized) return null

    const result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(normalized)
    return result
      ? {
          r: parseInt(result[1], 16),
          g: parseInt(result[2], 16),
          b: parseInt(result[3], 16)
        }
      : null
  }

  // Apply all color variables with normalized hex values
  const primaryColor = normalizeHex(colors.PrimaryColor)
  const primaryRgb = hexToRgb(primaryColor)

  const primaryColorDark = normalizeHex(colors.PrimaryColorDark)
  const primaryDarkRgb = hexToRgb(primaryColorDark)

  root.style.setProperty('--primary-color', primaryColor)
  root.style.setProperty('--primary-color-dark', primaryColorDark)
  root.style.setProperty('--background-primary', normalizeHex(colors.BackgroundPrimary))
  root.style.setProperty('--background-secondary', normalizeHex(colors.BackgroundSecondary))
  root.style.setProperty('--text-primary', normalizeHex(colors.TextPrimary))
  root.style.setProperty('--text-secondary', normalizeHex(colors.TextSecondary))
  root.style.setProperty('--button-primary-start', normalizeHex(colors.ButtonPrimaryStart))
  root.style.setProperty('--button-primary-end', normalizeHex(colors.ButtonPrimaryEnd))
  root.style.setProperty('--button-secondary-start', normalizeHex(colors.ButtonSecondaryStart))
  root.style.setProperty('--button-secondary-end', normalizeHex(colors.ButtonSecondaryEnd))
  root.style.setProperty('--status-success', normalizeHex(colors.StatusSuccess))
  root.style.setProperty('--status-warning', normalizeHex(colors.StatusWarning))
  root.style.setProperty('--status-error', normalizeHex(colors.StatusError))
  root.style.setProperty('--status-danger', normalizeHex(colors.StatusDanger))

  // Create RGB variables for primary color with different opacities
  if (primaryRgb) {
    root.style.setProperty('--primary-rgb', `${primaryRgb.r}, ${primaryRgb.g}, ${primaryRgb.b}`)
    root.style.setProperty(
      '--primary-color-01',
      `rgba(${primaryRgb.r}, ${primaryRgb.g}, ${primaryRgb.b}, 0.1)`
    )
    root.style.setProperty(
      '--primary-color-016',
      `rgba(${primaryRgb.r}, ${primaryRgb.g}, ${primaryRgb.b}, 0.16)`
    )
    root.style.setProperty(
      '--primary-color-02',
      `rgba(${primaryRgb.r}, ${primaryRgb.g}, ${primaryRgb.b}, 0.2)`
    )
    root.style.setProperty(
      '--primary-color-03',
      `rgba(${primaryRgb.r}, ${primaryRgb.g}, ${primaryRgb.b}, 0.3)`
    )
    root.style.setProperty(
      '--primary-color-04',
      `rgba(${primaryRgb.r}, ${primaryRgb.g}, ${primaryRgb.b}, 0.4)`
    )
    root.style.setProperty(
      '--primary-color-06',
      `rgba(${primaryRgb.r}, ${primaryRgb.g}, ${primaryRgb.b}, 0.6)`
    )
  }

  // Create RGB variables for primary-dark color with different opacities
  if (primaryDarkRgb) {
    root.style.setProperty(
      '--primary-dark-rgb',
      `${primaryDarkRgb.r}, ${primaryDarkRgb.g}, ${primaryDarkRgb.b}`
    )
    root.style.setProperty(
      '--primary-dark-color-02',
      `rgba(${primaryDarkRgb.r}, ${primaryDarkRgb.g}, ${primaryDarkRgb.b}, 0.2)`
    )
    root.style.setProperty(
      '--primary-dark-color-03',
      `rgba(${primaryDarkRgb.r}, ${primaryDarkRgb.g}, ${primaryDarkRgb.b}, 0.3)`
    )
    root.style.setProperty(
      '--primary-dark-color-05',
      `rgba(${primaryDarkRgb.r}, ${primaryDarkRgb.g}, ${primaryDarkRgb.b}, 0.5)`
    )
    root.style.setProperty(
      '--primary-dark-color-06',
      `rgba(${primaryDarkRgb.r}, ${primaryDarkRgb.g}, ${primaryDarkRgb.b}, 0.6)`
    )
  }
}

export default function () {
  const menuData = useMenuData()

  window.addEventListener('message', ({ data }) => {
    switch (data.action) {
      case 'openShop':
        menuData.setMenu('dealership')
        menuData.setVehicles(data.vehicles)
        menuData.setSelectedVehicle(data.selectedVehicle)
        menuData.setCoupons(data.coupons)
        menuData.setHide(false)
        if (data.myLicense) menuData.myLicense = data.myLicense
        break

      case 'openInstallmentsMenu':
        menuData.setMenu('installments')
        menuData.setInstallments(data.installments)
        break

      case 'openBossMenu':
        menuData.setMenu('boss')
        menuData.setTab('dashboard')
        menuData.setShop(data.shop)
        menuData.setBalance(data.shop.balance)
        menuData.setOrders(data.shop.orders)
        menuData.setSales(data.shop.sales)
        menuData.setVehicles(data.shop.vehicles)
        menuData.setListedVehicles(data.shop.listings)
        menuData.setCoupons(data.shop.coupons)
        if (data.myLicense) menuData.myLicense = data.myLicense
        break

      case 'syncEmployees':
        if (data.data.employees) menuData.setEmployees(data.data.employees)
        if (data.data.ranks) menuData.setRanks(data.data.ranks)
        break

      case 'updateBossMenu':
        menuData.setShop(data.shop)
        menuData.setBalance(data.shop.balance)
        menuData.setOrders(data.shop.orders)
        menuData.setSales(data.shop.sales)
        menuData.setVehicles(data.shop.vehicles)
        menuData.setListedVehicles(data.shop.listings)
        menuData.setCoupons(data.shop.coupons)
        menuData.setRanks(data.shop.ranks)
        menuData.setEmployees(data.shop.employees)
        break

      case 'orderStatusUpdate':
        menuData.setOrderStatus(data.order)
        break

      case 'openAdminMenu':
        menuData.setMenu('admin')
        menuData.setDealerships(data.dealerships)
        break

      case 'setLocales':
        menuData.setLocales(data)
        if (data.colors) {
          applyColors(data.colors)
        }
        if (data.shop) {
          menuData.setShop(data.shop)
        }
        if (data.maxInstallmentMonths) {
          menuData.setMaxInstallmentMonths(data.maxInstallmentMonths)
        }
        if (data.maxCartItems) {
          menuData.setMaxCartItems(data.maxCartItems)
        }
        break

      case 'openDirectSaleMenu':
        menuData.setMenu('direct-sale')
        menuData.setDirectSaleVehicles(data.vehicles)
        break

      case 'openOfferPopup': {
        // eslint-disable-next-line
        const offer = data.offer
        let isProcessing = false

        // Format Description
        const paymentMethod =
          offer.paymentMethod === 'bank' || offer.paymentMethod === 'cash'
            ? offer.paymentMethod.charAt(0).toUpperCase() + offer.paymentMethod.slice(1)
            : 'Installments'

        let details = [{ label: 'Vehicle', text: offer.vehicle.label }]

        if (offer.color) {
          const colorStr = typeof offer.color === 'string' ? offer.color : 'Custom'
          details.push({
            label: 'Color',
            text: colorStr.charAt(0).toUpperCase() + colorStr.slice(1)
          })
        }

        details.push({ label: 'Payment', text: paymentMethod })

        if (offer.paymentMethod === 'installments' && offer.months) {
          details.push({ label: 'Duration', text: `${offer.months} Months` })
          const monthly = Math.ceil(offer.price / offer.months)
          details.push({ label: 'Monthly', text: `$${monthly}` })
        }

        menuData.setPopupData({
          active: true,
          title: 'Incoming Offer',
          description: `${offer.shopName} has sent you an offer.`,
          optionalSection: {
            title: 'Details',
            value: details
          },
          currentValueTitle: 'Total Price',
          currentValue: `$${offer.price}`,
          inputs: [],
          button: {
            label: 'Accept',
            action: () => {
              if (isProcessing) return
              isProcessing = true
              fetchNui('respondToDirectOffer', {
                dealerId: offer.dealerId,
                accepted: true,
                offerData: offer
              })
              menuData.closePopup()
            }
          },
          secondaryButton: {
            label: 'Reject',
            action: () => {
              if (isProcessing) return
              isProcessing = true
              fetchNui('respondToDirectOffer', {
                dealerId: offer.dealerId,
                accepted: false,
                offerData: offer
              })
              menuData.closePopup()
            }
          },
          thirdButton: {
            label: menuData.locales['cancel'],
            action: () => {
              menuData.closePopup()
            }
          }
        })
        break
      }

      case 'openShowcase': {
        const stats = data.vehicle.stats || []
        const stock = data.vehicle.stock || 0
        const discount = data.vehicle.discount || 0
        const isOutOfStock = stock <= 0

        menuData.setPopupData({
          active: true,
          type: 'showcase',
          title: data.vehicle.label,
          description: `${data.vehicle.category}${discount > 0 ? ` | ${discount}% OFF` : ''}${isOutOfStock ? ' | OUT OF STOCK' : ` | ${stock} IN STOCK`}`,
          optionalSection: {
            title: 'Technical Specifications',
            value: stats
          },
          currentValueTitle: 'Price',
          currentValue: `$${data.vehicle.price?.toLocaleString()}`,
          inputs: [],
          secondaryButton: {
            label: menuData.locales['cancel'],
            action: () => {
              menuData.closeMenu()
            }
          }
        })
        break
      }

      case 'showDirectSaleResult': {
        const result = data.data
        const titleLabel = result.success
          ? menuData.locales['sale_completed'] || 'Sale Completed!'
          : menuData.locales['sale_rejected'] || 'Sale Rejected'

        let description = ''
        if (result.success) {
          description = (
            menuData.locales['sale_success_desc'] ||
            'Congratulations! The {vehicle} has been successfully sold for {price}.'
          )
            .replace('{vehicle}', result.vehicleModel)
            .replace('{price}', `$${(result.price || 0).toLocaleString()}`)
        } else {
          description = (
            menuData.locales['sale_rejected_desc'] ||
            'The offer for the {vehicle} was rejected. Reason: {reason}'
          )
            .replace('{vehicle}', result.vehicleModel)
            .replace('{reason}', result.reason || 'Unknown')
        }

        menuData.setPopupData({
          active: true,
          type: 'directSaleResult',
          title: titleLabel,
          description: description,
          resultData: result,
          secondaryButton: {
            label: menuData.locales['cancel'],
            action: () => {
              menuData.closePopup()
            }
          }
        })
        break
      }

      case 'closeOfferWaitingPopup':
        menuData.closePopup()
        break

      case 'updateTestDrive':
        menuData.setTestDriveActive(true)
        menuData.setTestDriveTime(data.time)
        break

      case 'stopTestDrive':
        menuData.setTestDriveActive(false)
        break

      case 'close':
        menuData.closeMenu()
        break

      case 'receiveHireRequest': {
        const shopName = data.shopName
        const bossId = data.bossId

        menuData.setPopupData({
          active: true,
          title: 'Employment Offer',
          description: `You have been offered a position at ${shopName}.`,
          button: {
            label: 'Accept',
            action: () => {
              menuData.respondToHireRequest(shopName, bossId, true)
              menuData.closePopup()
            }
          },
          secondaryButton: {
            label: 'Decline',
            action: () => {
              menuData.respondToHireRequest(shopName, bossId, false)
              menuData.closePopup()
            }
          }
        })
        break
      }

      case 'setEmployees':
        menuData.setEmployees(data.employees)
        break

      case 'setRanks':
        menuData.setRanks(data.ranks)
        break

      case 'openTransferOffer': {
        const offer = data.offer
        menuData.setPopupData({
          active: true,
          title: menuData.locales['incoming_transfer'] || 'Incoming Ownership Offer',
          description: (
            menuData.locales['incoming_transfer_desc'] ||
            '%s wants to transfer the dealership %s to you.'
          )
            .replace('%s', offer.sellerName)
            .replace('%s', offer.shopName),
          currentValueTitle: menuData.locales['transfer_price'] || 'Transfer Price',
          currentValue: `$${(offer.price || 0).toLocaleString()}`,
          button: {
            label: menuData.locales['confirm'] || 'Accept',
            action: async () => {
              const resp = await fetchNui('respondToTransferOffer', { accept: true })
              if (resp) {
                menuData.closeMenu()
              }
              menuData.closePopup()
            }
          },
          secondaryButton: {
            label: menuData.locales['cancel'] || 'Decline',
            action: async () => {
              await fetchNui('respondToTransferOffer', { accept: false })
              menuData.closeMenu()
              menuData.closePopup()
            }
          }
        })
        break
      }

      default:
        break
    }
  })
}
