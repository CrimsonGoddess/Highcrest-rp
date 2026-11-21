/* eslint-disable */

export async function fetchNui(action, payload) {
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

export function formatMoney(amount) {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD'
  }).format(amount)
}

export function formatTime(seconds) {
  if (seconds <= 0) {
    return 'Finished'
  }

  const date = new Date(null)
  date.setSeconds(seconds)
  let timeString = date.toISOString().substr(11, 8)

  // remove hours if not needed
  if (timeString.startsWith('00:')) {
    timeString = timeString.substr(3)
  }

  return timeString
}

export function convertTime(value, oldMin, oldMax, newMin, newMax) {
  const oldRange = oldMax - oldMin
  const newRange = newMax - newMin
  const newValue = ((value - oldMin) * newRange) / oldRange + newMin
  return newValue
}
