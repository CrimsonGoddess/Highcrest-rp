<script setup>
import { useMenuData } from '@/stores/data'
import { formatMoney } from '@/utils'
import { storeToRefs } from 'pinia'
import { fetchNui } from '@/utils'

const menuData = useMenuData()
const { categories, shopItems, basket, activeCategory } = storeToRefs(menuData)

async function purchaseItems() {
  menuData.setLoading(true)
  let resp = await fetchNui('purchaseItems', basket.value)

  if (resp) {
    menuData.clearBasket()
    menuData.addOrder(resp.data)
    menuData.setMoney(resp.money)
  }

  menuData.setLoading(false)
}
</script>

<template>
  <div class="workers">
    <div class="workers-section">
      <div class="header-wrapper">
        <div class="main-title">
          <div class="icon"><img src="/buy-supplies.png" /></div>
          <div class="title-wrapper">
            <div class="title">Buy Supplies</div>
            <div class="subtitle">For Business</div>
          </div>
        </div>

        <div class="close-btn-wrapper" @click="menuData.setPage('dashboard')">
          <div class="icon-wrapper">
            <svg
              width="12"
              height="12"
              viewBox="0 0 12 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                fill-rule="evenodd"
                clip-rule="evenodd"
                d="M3.25509 0.0171517C2.47812 0.124598 1.75529 0.665158 1.42094 1.38885C1.23406 1.79327 1.21042 1.96413 1.21019 2.91092C1.20997 3.83458 1.21031 3.83659 1.38903 4.02491C1.49614 4.13771 1.73004 4.21438 1.88231 4.18654C2.05235 4.15546 2.21661 4.04186 2.3023 3.89605L2.38064 3.76282L2.39553 2.93067C2.40862 2.19888 2.41686 2.0832 2.46382 1.97158C2.6291 1.5788 2.96847 1.29302 3.36818 1.20992C3.46256 1.19032 4.56782 1.18309 6.69674 1.1882L9.88402 1.19585L10.0392 1.25912C10.3522 1.38676 10.624 1.65858 10.7516 1.97158L10.8149 2.12673V6.0054V9.88407L10.7516 10.0392C10.624 10.3522 10.3522 10.624 10.0392 10.7517L9.88402 10.815L6.69674 10.8226C4.56782 10.8277 3.46256 10.8205 3.36818 10.8009C2.96847 10.7178 2.6291 10.432 2.46382 10.0392C2.41686 9.9276 2.40862 9.81191 2.39553 9.08013L2.38064 8.24798L2.3023 8.11475C2.21661 7.96894 2.05235 7.85534 1.88231 7.82426C1.73004 7.79641 1.49614 7.87309 1.38903 7.98589C1.21031 8.17421 1.20997 8.17622 1.21019 9.09987C1.21036 9.84196 1.21699 9.96799 1.26664 10.1751C1.47332 11.0373 2.12163 11.6944 3.01538 11.9478C3.18883 11.9969 3.38132 11.9997 6.59776 11.9997C10.4537 11.9997 10.1404 12.0182 10.6738 11.7594C11.1742 11.5166 11.5187 11.1723 11.7597 10.6739C12.0199 10.1359 11.9996 10.531 11.9996 6.0054C11.9996 1.47976 12.0199 1.87485 11.7597 1.33689C11.5188 0.838669 11.1772 0.497204 10.67 0.247503C10.1364 -0.0152599 10.3417 -0.00284824 6.59776 0.0015805C4.80584 0.00369614 3.30163 0.0106919 3.25509 0.0171517ZM5.13979 3.67633C4.94454 3.76725 4.84234 3.91938 4.82615 4.14318C4.80601 4.42143 4.84093 4.47935 5.32363 4.96874L5.76187 5.41302L3.11216 5.41364C0.593253 5.41423 0.456923 5.41683 0.349648 5.4665C-0.116549 5.68233 -0.116549 6.32847 0.349648 6.54429C0.456923 6.59397 0.593253 6.59657 3.11216 6.59716L5.76187 6.59778L5.32363 7.04206C4.83994 7.53241 4.80598 7.58897 4.82634 7.87029C4.84801 8.17009 5.05678 8.37122 5.3735 8.39748C5.48557 8.40676 5.55248 8.39525 5.64401 8.35094C5.72717 8.31071 6.07915 7.97718 6.75643 7.29684C7.71509 6.33389 7.74835 6.29682 7.78149 6.15474C7.81892 5.99429 7.80332 5.87575 7.72471 5.72331C7.6475 5.57358 5.76009 3.70432 5.63253 3.65128C5.48213 3.58875 5.30901 3.59755 5.13979 3.67633Z"
                fill="white"
              />
            </svg>
          </div>
          <span>Back</span>
        </div>
      </div>

      <div class="main-section">
        <div class="workers-box">
          <div class="list-header">
            <div class="item">Pic</div>
            <div class="item">Category name</div>
          </div>

          <TransitionGroup name="list" tag="div" class="workers-wrapper">
            <template v-for="category in categories" :key="category.name">
              <div
                class="worker"
                :class="{ active: category.category === activeCategory }"
                @click="menuData.setActiveCategory(category.category)"
              >
                <div class="item-bg"><img src="/list-item-small.png" /></div>
                <div class="item-image-wrapper">
                  <div class="box"><img :src="category.image" /></div>
                </div>
                <div class="item-name">{{ category.name }}</div>
              </div>
            </template>
          </TransitionGroup>
        </div>

        <TransitionGroup name="list" tag="div" class="purchase-workers-section">
          <template v-for="item in shopItems" :key="item.name">
            <div
              class="purchase-box"
              v-if="(item.category === activeCategory || activeCategory === 'all') && item.price"
            >
              <img src="/shop-item.png" class="item-bg" />

              <div class="icon">
                <img :src="item.image" /><img :src="item.image" class="blur" />
              </div>

              <div class="name">{{ item.name }}</div>

              <div class="bottom-wrapper">
                <div class="amount-box-wrapper">
                  <div class="arrow-box" @click="menuData.updateBasket(item, false, 1)">
                    <img src="/arrow-bg.png" class="bg" />
                    <svg
                      width="8"
                      height="14"
                      viewBox="0 0 8 14"
                      fill="none"
                      xmlns="http://www.w3.org/2000/svg"
                    >
                      <path d="M7 1L1 7L7 13" stroke="#5AFFE7" />
                    </svg>
                  </div>
                  <div class="input-box">
                    <img src="/input-bg.png" class="bg" />
                    <input
                      @input="menuData.updateBasket(item, null, $event.target.value)"
                      type="number"
                      min="0"
                      :value="
                        basket.some((basketItem) => basketItem.name === item.name)
                          ? basket.find((basketItem) => basketItem.name === item.name).quantity
                          : 0
                      "
                      placeholder="Enter Amount"
                    />
                  </div>
                  <div class="arrow-box" @click="menuData.updateBasket(item, true, 1)">
                    <img src="/arrow-bg.png" class="bg" /><svg
                      width="8"
                      height="14"
                      viewBox="0 0 8 14"
                      fill="none"
                      xmlns="http://www.w3.org/2000/svg"
                    >
                      <path d="M1 1L7 7L1 13" stroke="#5AFFE7" />
                    </svg>
                  </div>
                </div>

                <div class="price-box-wrapper">
                  <div class="purchase-btn">Price</div>
                  <div class="price-box">
                    <div class="item-bg"><img src="/price.png" /></div>
                    <div class="price">{{ formatMoney(item.price) }}</div>
                  </div>
                </div>
              </div>
            </div>
          </template>
        </TransitionGroup>

        <div class="workers-box">
          <TransitionGroup name="list" tag="div" class="workers-wrapper">
            <template v-for="basketItem in basket" :key="basketItem.name">
              <div class="worker">
                <div class="item-bg"><img src="/list-item-small.png" /></div>
                <div class="item-image-wrapper">
                  <div class="box"><img :src="basketItem.image" /></div>
                </div>
                <div class="item-name">{{ basketItem.name }}</div>
                <div class="btn-wrapper">
                  <div class="amount-box">{{ basketItem.quantity }}x</div>
                  <div class="delete-btn" @click="menuData.updateBasket(basketItem, null, 0)">
                    <svg
                      width="15"
                      height="15"
                      viewBox="0 0 15 15"
                      fill="none"
                      xmlns="http://www.w3.org/2000/svg"
                    >
                      <path d="M14 1L7.5 7.5M1 14L7.5 7.5M7.5 7.5L1 1L14 14" stroke="white" />
                    </svg>
                  </div>
                </div>
              </div>
            </template>
          </TransitionGroup>

          <Transition name="fade">
            <div v-if="basket.length > 0" class="purchase-btn full" @click="purchaseItems">
              Purchase ({{
                formatMoney(basket.reduce((acc, item) => acc + item.price * item.quantity, 0))
              }})
            </div>
          </Transition>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.workers {
  width: fit-content;
  display: flex;
  height: fit-content;
  gap: 3vw;
  transition: all 0.2s ease;
}

.purchase-workers-section {
  width: 24vw;
  max-height: 59vh;
  height: fit-content;
  display: flex;
  gap: 2vh;
  overflow-y: scroll;
  flex-wrap: wrap;
  position: relative;
  transition: all 0.2s ease;
}

.workers-section .workers-box {
  width: 15vw;
  height: 100%;
  display: flex;
  flex-direction: column;
  gap: 2vh;
  position: relative;
  transition: all 0.2s ease;
}

.workers-section .workers-box:last-child {
  width: 17vw;
}

.bottom-wrapper {
  display: flex;
  align-items: center;
  flex-direction: column;
  gap: 0.5vh;
  width: 100%;
}

.amount-box-wrapper {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5vh;
  z-index: 10;
}

.amount-box-wrapper .arrow-box {
  width: 3vh;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  border-radius: 5px;
  position: relative;
  cursor: pointer;
}

.amount-box-wrapper .arrow-box:hover {
  background: rgba(255, 255, 255, 0.05);
}

.amount-box-wrapper .input-box {
  width: 7vh;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  border-radius: 5px;
  position: relative;
}

.amount-box-wrapper .input-box input {
  width: 100%;
  height: 100%;
  background: rgba(255, 255, 255, 0.05);
  border: none;
  border-radius: 5px;
  line-height: 100%;
  text-align: center;
  color: #ffffff;
  outline: none;
  font-size: 12px;
  color: rgba(255, 255, 255, 0.78);
}

.amount-box-wrapper .input-box input::-webkit-inner-spin-button {
  -webkit-appearance: none;
  margin: 0;
}

.amount-box-wrapper img {
  width: 100%;
  height: 100%;
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
}

.purchase-box .title {
  font-weight: 300;
  font-size: 13px;
  line-height: 100%;
  color: rgba(255, 255, 255, 0.55);
}

.purchase-box .name {
  font-weight: 500;
  font-size: 15px;
  line-height: 100%;
  text-align: center;
  color: #ffffff;
}

.purchase-box .description {
  font-weight: 300;
  font-size: 11px;
  line-height: 100%;
  text-align: center;
  color: rgba(255, 255, 255, 0.55);
}

.price-box-wrapper {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  padding-left: 2vh;
}

.purchase-btn.full {
  width: 100%;
  cursor: pointer;
  bottom: 0;
}

.purchase-btn.full:hover {
  background: linear-gradient(97.12deg, #65f8e2 -14.73%, #7672fa 116.65%);
}

.purchase-btn {
  width: 40%;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: linear-gradient(97.12deg, #5affe7 -14.73%, #6360d0 116.65%);
  border-radius: 5px;
  font-weight: 300;
  font-size: 12px;
  line-height: 100%;
  text-align: center;
  color: rgba(0, 0, 0, 0.52);
  position: relative;
  z-index: 999;
}

.price-box {
  width: 60%;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 10;
  position: relative;
  padding-right: 1.5vh;
  font-weight: 300;
  font-size: 12px;
  line-height: 18px;
  text-align: center;
  color: #68f5a0;
}

.price-box .item-bg {
  width: 100%;
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
  transform: translateX(-20%);
}

.price-box .item-bg img {
  width: 100%;
  height: 100%;
}

.purchase-box {
  width: calc(50% - 1vh);
  height: 23vh;
  display: flex;
  flex-direction: column;
  gap: 2vh;
  position: relative;
  z-index: 10;
  align-items: center;
  justify-content: center;
  padding: 1vh;
  overflow: hidden;
}

.purchase-box .icon {
  height: 7vh;
  display: flex;
  justify-content: center;
  align-items: center;
  position: relative;
}

.purchase-box .icon .blur {
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
  filter: blur(20px);
}

.purchase-box .icon img {
  width: 100%;
  height: 100%;
}

.purchase-box > img {
  width: 100%;
  height: 100%;
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
}

.main-section {
  width: 100%;
  display: flex;
  gap: 2vw;
  position: relative;
}

.main-title {
  display: flex;
  align-items: center;
  gap: 1vh;
}

.workers-section {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 2vh;
  height: 100%;
}

.workers-section .list-header {
  display: flex;
  align-items: center;
  gap: 1vh;
  height: 4vh;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 2px;
  font-size: 12px;
  line-height: 100%;
  color: rgba(255, 255, 255, 0.4);
}

.workers-section .list-header .item {
  text-align: center;
}

.workers-section .list-header .item:first-child {
  width: 20%;
}

.workers-section .list-header .item:nth-child(2) {
  width: 50%;
  text-align: left;
}

.workers-section .list-header .item:nth-child(3) {
  width: 80%;
  text-align: right;
  padding-right: 2vh;
}

.workers-section .workers-wrapper {
  height: 54vh;
  position: relative;
  overflow-y: scroll;
  padding-right: 5px;
}

.worker {
  display: flex;
  align-items: center;
  gap: 1vh;
  height: 6vh;
  font-size: 12px;
  line-height: 100%;
  color: #ffffff;
  position: relative;
  z-index: 10;
  margin-bottom: 1vh;
  width: 100%;
  cursor: pointer;
}

.worker:hover {
  background: rgba(255, 255, 255, 0.05);
  border-radius: 5px;
}

.worker.active {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 5px;
}

.worker:last-child {
  margin-bottom: 0;
}

.worker .item-bg {
  width: 100%;
  height: 100%;
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
}

.worker .item-bg img {
  width: 100%;
  height: 100%;
}

.worker .item-image-wrapper {
  width: 20%;
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
}

.worker .item-image-wrapper .box {
  width: 3vh;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  border: 1px solid rgba(255, 255, 255, 0.23);
  filter: drop-shadow(0px 4px 41px rgba(104, 174, 245, 0.55));
  border-radius: 5px;
}

.worker .item-image-wrapper img {
  max-width: 90%;
  max-height: 80%;
}

.worker .item-name {
  width: 50%;
  text-align: left;
}

.worker .btn-wrapper {
  width: 30%;
  display: flex;
  justify-content: end;
  align-items: center;
  height: 100%;
  padding-right: 2vh;
  gap: 1vh;
}

.worker .amount-box {
  width: 3vh;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: radial-gradient(
      77.4% 145.7% at 50% 50%,
      rgba(90, 255, 231, 0.25) 0%,
      rgba(90, 255, 231, 0) 100%
    )
    /* warning: gradient uses a rotation that is not supported by CSS and may not behave as expected */;
  border: 1px solid rgba(90, 255, 231, 0.3);
  border-radius: 3px;
}

.worker .delete-btn {
  width: 3vh;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: rgba(255, 90, 90, 0.42);
  box-shadow: 0px 4px 33px rgba(255, 90, 90, 0.35);
  border-radius: 3px;
  cursor: pointer;
}

.worker .delete-btn:hover {
  background: rgba(255, 90, 90, 0.52);
}

.header-wrapper {
  display: flex;
  align-items: flex-start;
  height: 7vh;
  gap: 2vh;
  position: relative;
  width: 100%;
  justify-content: space-between;
}

.header-wrapper .main-title .icon {
  width: 6vh;
  height: 6vh;
  display: flex;
  justify-content: center;
  align-items: center;
}

.header-wrapper .main-title .icon img {
  width: 100%;
  height: 100%;
}

.header-wrapper .main-title .title-wrapper {
  display: flex;
  flex-direction: column;
  justify-content: center;
  padding-top: 3%;
}

.header-wrapper .main-title .title {
  font-weight: 275;
  font-size: 24px;
  line-height: 100%;
  color: #5affe7;
  text-shadow: 0px 0px 68px #5affe7;
}

.header-wrapper .main-title .subtitle {
  font-family: 'Brothership';
  font-size: 48px;
  color: #5affe7;
  text-shadow: 0px 0px 68px #5affe7;
}

.money-wrapper {
  display: flex;
  align-items: center;
  gap: 1vh;
}

.money-wrapper .icon {
  width: 5vh;
  height: 5vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: radial-gradient(
      73% 73% at 50% 50%,
      rgba(255, 255, 255, 0.15) 0%,
      rgba(255, 255, 255, 0) 100%
    )
    /* warning: gradient uses a rotation that is not supported by CSS and may not behave as expected */;
  border-radius: 7px;
}

.money-wrapper .title {
  font-weight: 275;
  font-size: 15px;
  line-height: 100%;
  color: #5affe7;
  text-shadow: 0px 0px 68px #5affe7;
}

.money-wrapper .subtitle {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 24px;
  line-height: 100%;
  color: #5affe7;
  text-shadow: 0px 0px 68px #5affe7;
}

.close-btn-wrapper {
  display: flex;
  align-items: center;
  gap: 1vh;
  cursor: pointer;
  background: rgba(255, 90, 90, 0.42);
  box-shadow: 0px 4px 33px rgba(255, 90, 90, 0.35);
  border-radius: 2px;
  padding: 3px 7px 3px 3px;
  font-weight: 300;
  font-size: 12px;
  line-height: 100%;
  color: #ffffff;
}

.icon-wrapper {
  width: 2vh;
  height: 2vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: rgba(255, 90, 90, 0.42);
  box-shadow: 0px 4px 33px rgba(255, 90, 90, 0.35);
  border-radius: 2px;
}

.close-btn-wrapper:hover {
  background: rgba(255, 90, 90, 0.52);
}

/* The switch - the box around the slider */
.switch {
  position: relative;
  display: inline-block;
  width: 3vw;
  height: 50%;
}

/* Hide default HTML checkbox */
.switch input {
  opacity: 0;
  width: 0;
  height: 0;
}

/* The slider */
.slider {
  position: absolute;
  cursor: pointer;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.44);
  -webkit-transition: 0.4s;
  transition: 0.4s;
}

.slider:before {
  position: absolute;
  content: '';
  height: 2.3vh;
  width: 2.3vh;
  left: 4px;
  bottom: 4px;
  background: rgba(255, 255, 255, 0.37);
  -webkit-transition: 0.4s;
  transition: 0.4s;
  border-radius: 3px;
}

input:checked + .slider:before {
  background: #68f5a0;
  box-shadow: 0px 0px 11.4px rgba(104, 245, 160, 0.25);
  border-radius: 2px;
}

input:checked + .slider:before {
  transform: translateX(calc(100% - 2px));
}
</style>
