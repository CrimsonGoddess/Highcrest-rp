<script setup>
import DashboardPage from './components/DashboardPage.vue'
import OrdersPage from './components/OrdersPage.vue'
import CraftPage from './components/CraftPage.vue'
import BuyWorkersPage from './components/BuyWorkersPage.vue'
import PlayersPage from './components/PlayersPage.vue'
import TransferPage from './components/TransferPage.vue'
import UpgradeShop from './components/UpgradeShop.vue'
import PopUp from './components/PopUp.vue'
import ManageWorkers from './components/ManageWorkers.vue'
import ShopPage from './components/ShopPage.vue'
import SellPage from './components/SellPage.vue'
import LoadingPage from './components/LoadingPage.vue'

import nuiEvents from './utils/nui-events'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { fetchNui } from './utils'
import { onMounted } from 'vue'

const menuData = useMenuData()
const { page, open } = storeToRefs(menuData)

onMounted(() => {
  nuiEvents()
  fetchNui('loaded')
})

window.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    menuData.closeMenu()
  }
})
</script>

<template>
  <Transition name="pages">
    <div class="main" v-if="open">
      <TransitionGroup name="pages">
        <DashboardPage v-if="page === 'dashboard'" key="dashboard" />
        <OrdersPage v-if="page === 'orders'" key="orders" />
        <CraftPage v-if="page === 'craftItems'" key="craftItems" />
        <BuyWorkersPage v-if="page === 'buyWorkers'" key="buyWorkers" />
        <PlayersPage v-if="page === 'access'" key="access" />
        <TransferPage v-if="page === 'transfer'" key="transfer" />
        <UpgradeShop v-if="page === 'upgrade'" key="upgrade" />
        <ManageWorkers v-if="page === 'manageWorkers'" key="manageWorkers" />
        <ShopPage v-if="page === 'buySupplies'" key="buySupplies" />
        <SellPage v-if="page === 'sellProduct'" key="sellProduct" />
        <LoadingPage />
        <PopUp key="popup" />
      </TransitionGroup>
    </div>
  </Transition>
</template>

<style scoped>
.main {
  width: 100vw;
  height: 100vh;
  background: radial-gradient(50% 125.69% at 50% 46.16%, #0b111a 0%, rgba(11, 14, 19, 0.87) 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
}

.pages-move,
.pages-enter-active,
.pages-leave-active {
  transition: all 0.3s ease;
}

.pages-enter-from,
.pages-leave-to {
  opacity: 0;
}

.pages-leave-active {
  position: absolute;
  transform: translateX(10px);
}
</style>
