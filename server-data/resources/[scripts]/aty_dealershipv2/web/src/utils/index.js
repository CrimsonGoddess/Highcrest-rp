/* eslint-disable */

import { mockData } from './mockData'

export async function fetchNui(action, payload) {
  if (!window.invokeNative) {
    console.log(`[Mock NUI] ${action}`, payload)
    await new Promise((resolve) => setTimeout(resolve, 300))

    switch (action) {
      case 'getCategories':
        return JSON.parse(JSON.stringify(mockData.categories))
      case 'getCatalog':
        return JSON.parse(JSON.stringify(mockData.catalog))
      case 'openLocationSelector':
        return { x: 0, y: 0, z: 0, w: 0 }
      case 'createDealership':
        console.log('Mock: Created Dealership', payload)
        return true
      case 'deleteDealership':
        console.log('Mock: Deleted Dealership', payload)
        return true
      case 'updateDealership':
        console.log('Mock: Updated Dealership', payload)
        return { ...payload.data, locations: payload.locations }
      case 'editVehicleFromCatalog':
        console.log('Mock: Edited Vehicle', payload)
        return true
      case 'addVehicleToCatalog':
        console.log('Mock: Added Vehicle', payload)
        return true
      case 'removeVehicleFromCatalog':
        console.log('Mock: Removed Vehicle', payload)
        return true
      case 'resolveVehicleModel': {
        const model = String(payload?.model || '').toLowerCase()
        if (!model || model === 'invalid') return { valid: false, model }
        return {
          valid: true,
          model,
          name: model.charAt(0).toUpperCase() + model.slice(1),
          label: 'Mock Motors',
          category: 'super',
          inCatalog: !!mockData.catalog[model]
        }
      }
      case 'purchaseVehicle':
        if (payload.method === 'finance') {
          console.log('Mock: Financed Vehicle', payload)
          // Create a mock installment
          const total = payload.model.price * 1.15 // 15% interest
          const installment = {
            id: mockData.installments.length + 1,
            vehicle_label: payload.model.label || 'Unknown',
            plate: 'NEW ' + Math.floor(Math.random() * 1000),
            total_amount: total,
            remaining_amount: total,
            monthly_payment: total / payload.months,
            remaining_months: payload.months,
            next_payment_date: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString()
          }
          mockData.installments.push(installment)
          return true
        }
        console.log('Mock: Purchased Vehicle', payload)
        return true
      case 'payInstallment':
        console.log('Mock: Paid Installment', payload)
        {
          const idx = mockData.installments.findIndex((i) => i.id === payload.id)
          if (idx !== -1) {
            const inst = mockData.installments[idx]
            if (payload.type === 'full') {
              inst.remaining_amount = 0
              inst.remaining_months = 0
            } else {
              inst.remaining_amount -= payload.amount
              inst.remaining_months -= 1
              // Update date
              const d = new Date(inst.next_payment_date)
              d.setMonth(d.getMonth() + 1)
              inst.next_payment_date = d.toISOString()
            }
            // Return updated object
            return inst
          }
        }
        return true
      case 'testDriveVehicle':
      case 'orderVehicle':
      case 'cancelOrder':
      case 'depositMoney':
      case 'withdrawMoney':
      case 'withdrawMoney':
      case 'editVehiclePrice':
        return true
      case 'orderCart': {
        console.log('Mock: Cart Order', payload)
        const cartOrder = {
          id: (mockData.bossShop.orders?.length || 0) + 1,
          label: payload.items.map((i) => `${i.quantity}x ${i.model}`).join(', '),
          items: payload.items,
          quantity: payload.items.reduce((s, i) => s + i.quantity, 0),
          price: 999999,
          status: 0,
          date: new Date().toISOString().split('T')[0]
        }
        if (!mockData.bossShop.orders) mockData.bossShop.orders = []
        mockData.bossShop.orders.unshift(cartOrder)
        return mockData.bossShop.orders
      }
      case 'verifyCoupon': {
        const coupon = mockData.bossShop.coupons?.find((c) => c.code === payload.code)
        if (coupon && coupon.limit > 0) {
          return coupon
        }
        return false
      }
      case 'createCoupon':
        console.log('Mock: Created Coupon', payload)
        if (!mockData.bossShop.coupons) mockData.bossShop.coupons = []
        mockData.bossShop.coupons.push({
          code: payload.code,
          percentage: parseInt(payload.percentage),
          limit: parseInt(payload.limit),
          duration: parseInt(payload.duration)
        })
        return true
      case 'deleteCoupon':
        console.log('Mock: Deleted Coupon', payload)
        if (mockData.bossShop.coupons) {
          mockData.bossShop.coupons = mockData.bossShop.coupons.filter(
            (c) => c.code !== payload.code
          )
        }
        return true
      default:
        return true
    }
  }

  const options = {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(payload)
  }

  const url = `https://${GetParentResourceName()}/${action}`

  try {
    const response = await fetch(url, options)

    return await response.json()
  } catch (e) {
    console.error(`Failed to fetch NUI: ${e.message} (${action})`)

    return false
  }
}
