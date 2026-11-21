<script setup>
import WeedCard from './components/WeedCard.vue'
import PlayerCard from './components/PlayerCard.vue'
import ClaimCard from './components/ClaimCard.vue'
import ShopPage from './components/ShopPage.vue'
import InviteCard from './components/InviteCard.vue'
import RollCard from './components/RollCard.vue'
import LowPriceCard from './components/LowPriceCard.vue'
import BagCard from './components/BagCard.vue'
import Key from './components/Key.vue'
import nuiEvents from './utils/nui-events'

import { onMounted } from 'vue'
import { useMenuData } from './stores/data'
import { storeToRefs } from 'pinia'
import { fetchNui } from './utils'

const menuData = useMenuData()
const {
  weedData,
  fingerprints,
  weedCard,
  playerCard,
  claimCard,
  shopPage,
  inviteCard,
  rollCard,
  lowPriceCard,
  showKey,
  bagCard
} = storeToRefs(menuData)

onMounted(() => {
  nuiEvents()

  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      fetchNui('closeMenu')
      menuData.toggleIdentifyMenu(false)
      menuData.toggleInviteMenu(false)
      menuData.toggleShopMenu(false)
      menuData.toggleRollCard(false)
      menuData.toggleBagCard(false)
    }
  })
})
</script>

<template>
  <WeedCard
    v-if="weedCard && !showKey"
    :style="{ left: weedData.x * 100 + 10 + '%', top: weedData.y * 100 + -5 + '%' }"
    :isCop="weedData.isCop"
    :isUnknown="weedData.unknown"
    :weedDna="weedData.dna"
    :weedStage="weedData.weedStage"
    :weedName="weedData.weedName"
    :weedHealth="weedData.weedHealth"
    :weedWater="weedData.weedWater"
    :weedFertilizer="weedData.weedFertilizer"
    :weedGrowth="weedData.weedGrowth"
    :weedQuality="weedData.weedQuality"
    :speedMultiplier="weedData.speedMultiplier"
  />

  <PlayerCard v-if="playerCard" :fingerprints />

  <ClaimCard v-if="claimCard" />

  <ShopPage v-if="shopPage" />

  <InviteCard v-if="inviteCard" />

  <RollCard v-if="rollCard" />

  <LowPriceCard v-if="lowPriceCard" />

  <Key v-if="showKey" />

  <BagCard v-if="bagCard" />
</template>

<style scoped></style>
