<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { formatMoney, formatTime, convertTime, fetchNui } from '@/utils'

const menuData = useMenuData()
const { page, money, craftings } = storeToRefs(menuData)

function openPopUp() {
  menuData.setPopUpData({
    title: 'Access',
    subtitle: 'Give Access',
    button: 'Send',
    action: 'giveAccess',
    inputs: [
      {
        title: 'ID',
        name: 'id',
        placeholder: 'Player ID',
        text: '0',
        disabled: false,
        icon: 'employee.png'
      }
    ]
  })
}

async function deleteCrafting(craft) {
  menuData.setLoading(true)
  let resp = await fetchNui('deleteCrafting', craft)
  if (resp) menuData.deleteCrafting(craft)
  menuData.setLoading(false)
}
</script>

<template>
  <div class="dashboard" v-if="page === 'dashboard'">
    <div class="buttons-section">
      <div class="header-wrapper">
        <div class="main-title">
          <div class="icon"><img src="@/assets/header-icon.png" /></div>
          <div class="title-wrapper">
            <div class="title">Dashboard</div>
            <div class="subtitle">of Business</div>
          </div>
        </div>

        <div class="money-wrapper">
          <div class="icon">
            <svg
              width="25"
              height="24"
              viewBox="0 0 25 24"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                fill-rule="evenodd"
                clip-rule="evenodd"
                d="M10.8048 0.0477612C7.99123 0.358777 5.46383 1.56403 3.49953 3.53151C1.68045 5.35354 0.510125 7.68787 0.111594 10.2891C-0.0101406 11.084 -0.0101406 12.9161 0.111594 13.711C0.385625 15.4995 1.00044 17.1149 1.96091 18.5699C3.21959 20.4766 4.98589 21.9937 7.02777 22.9221C8.74245 23.7016 10.4924 24.0483 12.3952 23.9856C14.2233 23.9252 15.845 23.5125 17.4279 22.7047C20.2383 21.2705 22.3865 18.7809 23.3887 15.7964C23.6714 14.9547 23.9532 13.5785 23.9532 13.0398C23.9532 12.935 23.9743 12.8363 24.0001 12.8204C24.0285 12.8028 24.047 12.4596 24.047 11.9476C24.047 11.3971 24.0307 11.114 24.0001 11.1329C23.9717 11.1504 23.9532 11.0846 23.9532 10.9658C23.9532 10.655 23.8207 9.82312 23.6737 9.21098C23.1447 7.00832 22.0507 5.0744 20.4175 3.45478C19.231 2.27817 17.6555 1.27692 16.1016 0.712121C15.4885 0.48923 14.4186 0.219371 13.7345 0.115074C13.1578 0.0271362 11.3641 -0.014067 10.8048 0.0477612ZM11.2197 3.84346C11.1643 3.86582 11.1011 3.91195 11.0791 3.94598C11.0571 3.98001 11.0286 4.35018 11.0157 4.76859C10.993 5.50457 10.9885 5.53303 10.8751 5.64117C10.8106 5.70267 10.5553 5.83007 10.3078 5.92434C9.31386 6.30276 8.63005 6.87651 8.2333 7.6649C7.96869 8.19074 7.90208 8.50912 7.9002 9.25785C7.89875 9.82795 7.91338 9.95953 8.01177 10.2599C8.29208 11.1157 9.04288 11.8792 10.1515 12.4356C10.3336 12.527 10.7765 12.7207 11.1358 12.8661C12.2386 13.3122 12.6442 13.5273 12.9394 13.8225C13.4804 14.3635 13.4865 15.048 12.9545 15.5152C12.6452 15.7867 12.0397 15.9818 11.5008 15.9836C10.8729 15.9857 9.65155 15.6798 9.02352 15.363C8.51089 15.1045 8.34594 15.1052 8.24253 15.3662C8.08953 15.7525 7.78133 16.921 7.78133 17.1148C7.78133 17.3136 7.79895 17.3525 7.93691 17.4577C8.30661 17.7397 9.0762 18.0034 10.0664 18.1875C10.3822 18.2462 10.677 18.3209 10.7216 18.3535C10.8092 18.4176 10.8643 18.8617 10.8713 19.5622C10.8748 19.9029 10.8849 19.9389 11.0121 20.0662L11.1491 20.2032H11.8528C12.9407 20.2032 12.9302 20.2134 12.9538 19.1361C12.9672 18.5226 12.9854 18.3571 13.0502 18.2582C13.138 18.1243 13.1472 18.1196 13.7661 17.8924C14.3257 17.6869 14.6516 17.4878 15.0802 17.0895C15.8693 16.3564 16.2363 15.5183 16.2314 14.461C16.2275 13.6162 15.9611 12.8659 15.432 12.2091C14.9216 11.5755 14.3479 11.2172 12.7778 10.5512C11.2032 9.88326 10.7813 9.5407 10.7813 8.92973C10.7813 8.52576 11.0113 8.21334 11.461 8.00634C11.6736 7.90851 11.7628 7.89848 12.422 7.89848C13.2797 7.89848 13.6432 7.96814 14.4046 8.27826C14.9772 8.51146 15.0456 8.52164 15.1636 8.39128C15.2733 8.27006 15.7026 6.83029 15.7029 6.58242C15.7032 6.37579 15.6128 6.25889 15.3516 6.12806C15.0839 5.994 14.3181 5.76885 13.8048 5.67332C13.0987 5.54198 13.0991 5.5424 13.0679 4.72495C13.0547 4.37873 13.0204 4.05159 12.9917 3.99796C12.963 3.94439 12.8727 3.87721 12.791 3.84871C12.6167 3.78796 11.3676 3.78379 11.2197 3.84346ZM0.0195312 12C0.0195312 12.477 0.0265156 12.6721 0.035 12.4336C0.0435313 12.1951 0.0435313 11.8049 0.035 11.5664C0.0265156 11.3279 0.0195312 11.5231 0.0195312 12Z"
                fill="url(#paint0_radial_2197_322)"
              />
              <defs>
                <radialGradient
                  id="paint0_radial_2197_322"
                  cx="0"
                  cy="0"
                  r="1"
                  gradientUnits="userSpaceOnUse"
                  gradientTransform="translate(12.0332 12.0055) rotate(53.4382) scale(20.1677 20.1807)"
                >
                  <stop stop-color="#5AFFE7" />
                  <stop offset="1" stop-color="#5AFFE7" stop-opacity="0" />
                </radialGradient>
              </defs>
            </svg>
          </div>
          <div class="title-wrapper">
            <div class="title">Money balance</div>
            <div class="subtitle">{{ formatMoney(money) }}</div>
          </div>
        </div>

        <div class="close-btn-wrapper" @click="menuData.closeMenu()">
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
          <span>Exit</span>
        </div>
      </div>

      <div class="buttons-wrapper">
        <table>
          <tbody>
            <tr>
              <td>
                <div class="button-box" @click="menuData.setPage('orders')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/craftings.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Active Orders</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
              <td>
                <div class="button-box" @click="menuData.setPage('craftItems')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/workers.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Craft Items</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
              <td>
                <div class="button-box" @click="menuData.setPage('buyWorkers')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/buy-workers.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Buy Workers</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
              <td rowspan="2">
                <div class="button-box" @click="menuData.setPage('manageWorkers')">
                  <div class="button-bg"><img src="/dashboard-dikey-item.png" /></div>

                  <div class="button-icon"><img src="/manage-workers.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Manage Workers</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
            </tr>

            <tr>
              <td>
                <div class="button-box" @click="menuData.setPage('transfer')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/sell-transfer.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Transfer & Sell Shop</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
              <td>
                <div class="button-box" @click="menuData.setPage('upgrade')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/upgrade.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Upgrade Shop</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
              <td>
                <div class="button-box" @click="menuData.setPage('access')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/access.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Players With Access</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
            </tr>

            <tr>
              <td>
                <div class="button-box" @click="menuData.setPage('buySupplies')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/buy-supplies.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Buy Supplies</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
              <td>
                <div class="button-box" @click="menuData.setPage('sellProduct')">
                  <div class="button-bg"><img src="/dashboard-item.png" /></div>

                  <div class="button-icon"><img src="/sell-product.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Sell Products</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
              <td colspan="2">
                <div class="button-box" @click="openPopUp()">
                  <div class="button-bg"><img src="/dashboard-yatay-item.png" /></div>

                  <div class="button-icon"><img src="/give-access.png" /></div>
                  <div class="button-text-wrapper">
                    <div class="button-title">Give Access</div>
                    <div class="button-desc">
                      Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis
                      molestie
                    </div>
                  </div>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <div class="craftings-section">
      <div class="header-wrapper">
        <div class="main-title">
          <div class="icon"><img src="/crafting-icon.png" /></div>
          <div class="title-wrapper">
            <div class="title">Craftings</div>
            <div class="subtitle">of Business</div>
          </div>
        </div>
      </div>

      <div class="craftings-box">
        <div class="list-header">
          <div class="item">Pic</div>
          <div class="item">Item name</div>
          <div class="item">Time of crafting</div>
          <div class="item">Management</div>
        </div>

        <TransitionGroup name="list" tag="div" class="craftings-wrapper">
          <template v-for="craft in craftings" :key="craft.id">
            <div class="crafting">
              <div class="item-bg"><img src="/list-item-small.png" /></div>
              <div class="item-image-wrapper">
                <div class="box"><img :src="craft.item + '.png'" /></div>
              </div>
              <div class="item-name">{{ craft.name }}</div>
              <div class="time-box-wrapper">
                <div class="circle-wrapper">
                  <svg>
                    <circle r="calc(.8vw - 1px)" cx=".8vw" cy=".8vw"></circle>
                    <circle
                      r="calc(.8vw - 1px)"
                      cx=".8vw"
                      cy=".8vw"
                      :style="
                        'stroke-dashoffset: ' +
                        convertTime(craft.remaining, 0, craft.craftTime, 0, 4.7) +
                        'vw'
                      "
                    ></circle>
                  </svg>
                  <div class="time-left">{{ formatTime(craft.remaining) }}</div>
                </div>
              </div>
              <div class="btn-wrapper">
                <div class="cancel-btn" @click="deleteCrafting(craft)">
                  {{ craft.remaining <= 0 ? 'Clear' : 'Cancel' }}
                </div>
              </div>
            </div>
          </template>
        </TransitionGroup>
      </div>
    </div>
  </div>
</template>

<style scoped>
.buttons-wrapper {
  display: flex;
  flex-wrap: wrap;
  gap: 1vh;
  width: 100%;
  height: fit-content;
}

table {
  border-spacing: 1vh;
}

.button-box {
  width: 100%;
  min-height: 20vh;
  display: flex;
  flex-direction: column;
  gap: 1vh;
  padding: 2vh;
  position: relative;
  z-index: 10;
  justify-content: space-between;
  cursor: pointer;
}

td[rowspan='2'] .button-box {
  height: 41vh;
}

.button-box:hover .button-bg {
  filter: drop-shadow(0px 0px 50px #5affe626);
}

.button-bg {
  width: 100%;
  height: 100%;
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
  transition: 0.1s ease-in-out filter;
  -webkit-transition: -webkit-filter 100ms ease-in-out;
}

.button-bg img {
  width: 100%;
  height: 100%;
}

.button-icon {
  width: 7vh;
  height: 7vh;
  display: flex;
}

.button-icon img {
  width: 100%;
  height: 100%;
}

.button-text-wrapper {
  display: flex;
  flex-direction: column;
  gap: 1vh;
}

.button-title {
  font-weight: 500;
  font-size: 14px;
  line-height: 100%;
  color: #ffffff;
}

.button-desc {
  font-weight: 300;
  font-size: 12px;
  line-height: 130%;
  color: #ffffff;
  opacity: 0.55;
}

.dashboard {
  width: 80vw;
  display: flex;
  height: fit-content;
  gap: 3vw;
}

.main-title {
  display: flex;
  align-items: center;
  gap: 1vh;
}

.buttons-section {
  width: 70%;
  display: flex;
  flex-direction: column;
  gap: 2vh;
}

.craftings-section {
  width: 30%;
  display: flex;
  flex-direction: column;
  gap: 2vh;
  height: 100%;
}

.craftings-section .craftings-box {
  display: flex;
  flex-direction: column;
  gap: 2vh;
  height: 100%;
}

.craftings-section .list-header {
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

.craftings-section .list-header .item {
  text-align: center;
}

.craftings-section .list-header .item:first-child {
  width: 15%;
}

.craftings-section .list-header .item:nth-child(2) {
  width: 20%;
}

.craftings-section .list-header .item:nth-child(3) {
  width: 40%;
}

.craftings-section .list-header .item:last-child {
  width: 25%;
}

.craftings-section .craftings-wrapper {
  height: 57vh;
  position: relative;
  overflow-y: scroll;
  padding-right: 5px;
}

.crafting {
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
}

.crafting:last-child {
  margin-bottom: 0;
}

.crafting .item-bg {
  width: 100%;
  height: 100%;
  position: absolute;
  top: 0;
  left: 0;
  z-index: -1;
}

.crafting .item-bg img {
  width: 100%;
  height: 100%;
}

.crafting .item-image-wrapper {
  width: 15%;
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
}

.crafting .item-image-wrapper .box {
  width: 3vh;
  height: 3vh;
  display: flex;
  justify-content: center;
  align-items: center;
  border: 1px solid rgba(255, 255, 255, 0.23);
  filter: drop-shadow(0px 4px 41px rgba(104, 174, 245, 0.55));
  border-radius: 5px;
}

.crafting .item-image-wrapper img {
  max-width: 90%;
  max-height: 80%;
}

.crafting .item-name {
  width: 20%;
  text-align: center;
}

.crafting .time-box-wrapper {
  width: 40%;
  display: flex;
  justify-content: center;
  align-items: center;
  text-align: center;
}

.crafting .time-box-wrapper .circle-wrapper {
  width: 100%;
  height: 2vw;
  display: flex;
  justify-content: center;
  align-items: center;
  position: relative;
}

.crafting .time-box-wrapper .circle-wrapper svg {
  width: 1.6vw;
  height: 1.6vw;
}

.crafting .time-box-wrapper .circle-wrapper svg circle {
  fill: none;
  stroke: rgba(255, 255, 255, 0.23);
  stroke-width: 1px;
  position: absolute;
  top: 0;
  left: 0;
}

.crafting .time-box-wrapper .circle-wrapper svg circle:last-child {
  stroke: #5affe7;
  filter: drop-shadow(0px 0px 2px rgba(90, 255, 231, 1));
  stroke-dasharray: 4.7vw;
  stroke-dashoffset: 4.7vw;
}

.crafting .time-box-wrapper .circle-wrapper .time-left {
  font-size: 12px;
  line-height: 100%;
  color: #ffffff;
  width: 40%;
}

.crafting .btn-wrapper {
  width: 25%;
  display: flex;
  justify-content: center;
  align-items: center;
  height: 100%;
}

.crafting .cancel-btn {
  width: 70%;
  height: 50%;
  display: flex;
  justify-content: center;
  align-items: center;
  background: rgba(255, 90, 90, 0.42);
  box-shadow: 0px 4px 33px rgba(255, 90, 90, 0.35);
  border-radius: 2px;
  font-weight: 300;
  font-size: 12px;
  line-height: 100%;
  color: #ffffff;
  cursor: pointer;
}

.crafting .cancel-btn:hover {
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
</style>
