<template>
  <div style="height: 100%">
    <!-- Grafik -->
    <Line :data="chartData" :options="chartOptions" />
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { Line } from 'vue-chartjs'
import {
  Chart as ChartJS,
  Title,
  Tooltip,
  Legend,
  LineElement,
  PointElement,
  CategoryScale,
  LinearScale,
  Filler
} from 'chart.js'

ChartJS.register(
  Title,
  Tooltip,
  Legend,
  LineElement,
  PointElement,
  CategoryScale,
  LinearScale,
  Filler
)

// --- State ---
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { selectedPeriod, sales } = storeToRefs(menuData)

// --- Chart Options ---
const chartOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: {
    legend: { display: false },
    tooltip: {
      backgroundColor: '#111',
      titleColor: '#fff',
      bodyColor: '#fff',
      padding: 10,
      displayColors: false,
      callbacks: {
        title: (items) => `Time: ${items[0].label}`,
        label: (item) => {
          let val = item.formattedValue.replace(/\B(?=(\d{3})+(?!\d))/g, '.')
          return `Money: $${val}`
        }
      }
    }
  },
  scales: {
    x: {
      ticks: { color: '#bbb' },
      grid: { color: 'rgba(255,255,255,0.05)' }
    },
    y: {
      ticks: {
        color: '#bbb',
        callback: (val) => val.toLocaleString('tr-TR')
      },
      grid: { color: 'rgba(255,255,255,0.05)' }
    }
  }
}

// --- Data Grouping Function ---
function groupSales(data, mode) {
  const now = new Date()
  let grouped = {}
  let labels = []

  if (mode === 'daily') {
    // Bugün saatlik
    for (let h = 0; h < 24; h++) {
      grouped[h] = 0
      labels.push(`${h}:00`)
    }
    data.forEach((sale) => {
      const date = new Date(sale.timestamp)
      if (date.toDateString() === now.toDateString()) {
        grouped[date.getHours()] += sale.price
      }
    })
  }

  if (mode === 'weekly') {
    // Bu hafta günlük
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
    days.forEach((d) => (grouped[d] = 0))
    labels = days
    data.forEach((sale) => {
      const date = new Date(sale.timestamp)
      const startOfWeek = new Date(now)
      startOfWeek.setDate(now.getDate() - now.getDay() + 1) // Pazartesi
      if (date >= startOfWeek && date <= now) {
        grouped[days[date.getDay() === 0 ? 6 : date.getDay() - 1]] += sale.price
      }
    })
  }

  if (mode === 'monthly') {
    // Bu ay günlük
    const daysInMonth = new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()
    for (let d = 1; d <= daysInMonth; d++) {
      grouped[d] = 0
      labels.push(`${d}`)
    }
    data.forEach((sale) => {
      const date = new Date(sale.timestamp)
      if (date.getMonth() === now.getMonth() && date.getFullYear() === now.getFullYear()) {
        grouped[date.getDate()] += sale.price
      }
    })
  }

  if (mode === 'yearly') {
    // Bu yıl aylık
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ]
    months.forEach((m) => (grouped[m] = 0))
    labels = months
    data.forEach((sale) => {
      const date = new Date(sale.timestamp)
      if (date.getFullYear() === now.getFullYear()) {
        grouped[months[date.getMonth()]] += sale.price
      }
    })
  }

  return {
    labels,
    datasets: [
      {
        label: 'Total Sales',
        data: Object.values(grouped),
        borderColor:
          getComputedStyle(document.documentElement).getPropertyValue('--primary-color').trim() ||
          '#69FFEC',
        pointBackgroundColor:
          getComputedStyle(document.documentElement).getPropertyValue('--primary-color').trim() ||
          '#69FFEC',
        pointBorderColor: '#000',
        borderWidth: 2,
        pointRadius: 6,
        pointHoverRadius: 8,
        tension: 0.4,
        fill: true,
        backgroundColor: (ctx) => {
          const gradient = ctx.chart.ctx.createLinearGradient(0, 0, 0, ctx.chart.height)
          const primaryColor =
            getComputedStyle(document.documentElement).getPropertyValue('--primary-color').trim() ||
            '#69FFEC'
          // Convert hex to rgba
          const hex = primaryColor.replace('#', '')
          const r = parseInt(hex.substr(0, 2), 16)
          const g = parseInt(hex.substr(2, 2), 16)
          const b = parseInt(hex.substr(4, 2), 16)
          gradient.addColorStop(0, `rgba(${r},${g},${b},0.25)`)
          gradient.addColorStop(1, `rgba(${r},${g},${b},0)`)
          return gradient
        }
      }
    ]
  }
}

// --- Computed Chart Data ---
const chartData = computed(() => groupSales(sales.value, selectedPeriod.value))
</script>
