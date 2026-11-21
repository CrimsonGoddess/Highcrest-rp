<script setup>
import PenIcon from '@/assets/pen-icon.svg'
import { fetchNui } from '@/utils/'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { listedVehicles, locales } = storeToRefs(menuData)

const setPopup = (type, value) => {
  if (type == 'edit') {
    let location = {}
    let color = ''
    let colorsData = []
    let colors = [
      {
        label: locales.value['red'],
        value: { r: 255, g: 0, b: 0 }
      },
      {
        label: locales.value['blue'],
        value: { r: 0, g: 0, b: 255 }
      },
      {
        label: locales.value['green'],
        value: { r: 0, g: 255, b: 0 }
      },
      {
        label: locales.value['yellow'],
        value: { r: 255, g: 255, b: 0 }
      },
      {
        label: locales.value['purple'],
        value: { r: 128, g: 0, b: 128 }
      },
      {
        label: locales.value['black'],
        value: { r: 0, g: 0, b: 0 }
      },
      {
        label: locales.value['white'],
        value: { r: 255, g: 255, b: 255 }
      }
    ]

    for (const col of colors) {
      colorsData.push({
        value: col.value,
        title: col.label,
        action: async () => {
          color = col.value
        }
      })
    }

    menuData.setPopupData({
      active: true,
      title: locales.value['edit_vehicle'],
      description: locales.value['edit_vehicle_description'],
      inputs: [
        {
          id: 'color',
          title: locales.value['select_color'],
          type: 'buttons',
          buttons: colorsData
        }
      ],
      button: {
        label: locales.value['update'],
        action: async () => {
          menuData.setHide(true)
          let resp = await fetchNui('openLocationSelector', {
            type: 'vehicle',
            model: value
          })
          if (resp) {
            location = resp
            fetchNui('editListing', {
              location,
              value,
              color
            })
          }
          menuData.setHide(false)
          menuData.setPopupData({ active: false })
        }
      },
      secondaryButton: {
        label: locales.value['cancel'],
        action: () => {
          menuData.closePopup()
        }
      }
    })
  } else {
    menuData.setPopupData({
      active: true,
      title: locales.value['delete_listing'],
      description: locales.value['delete_listing_description'],
      button: {
        label: locales.value['delete'],
        action: async () => {
          let resp = await fetchNui('deleteListing', { value })

          if (resp) {
            menuData.removeListing(value)
          }

          menuData.setPopupData({ active: false })
        }
      },
      secondaryButton: {
        label: locales.value['cancel'],
        action: () => {
          menuData.closePopup()
        }
      }
    })
  }
}
</script>

<template>
  <div class="table">
    <div class="table-header">
      <div class="tab-item">{{ locales['vehicle'] }}</div>
      <div class="tab-item"></div>
    </div>

    <div class="table-content">
      <div class="table-row" v-for="value in listedVehicles" :key="value.id">
        <div class="tab-item">{{ value.vehicle }}</div>
        <div class="tab-item">
          <div class="buttons-wrapper">
            <div class="btn edit" @click="setPopup('edit', value.vehicle)">
              <img :src="PenIcon" alt="Edit Icon" />
            </div>
            <div class="btn close" @click="setPopup('close', value.vehicle)">
              <svg
                width="10"
                height="10"
                viewBox="0 0 10 10"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  d="M1 9L9 1M1 1L9 9"
                  stroke="#D03737"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                />
              </svg>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.table {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.table-header {
  width: 100%;
  display: flex;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.3);
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 0 0.9rem;
  height: 3.4rem;
  align-items: center;
}

.tab-item {
  width: 50%;
  text-align: left;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.tab-item:last-child {
  display: flex;
  justify-content: end;
}

.table-content {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
  width: 100%;
  overflow-y: scroll;
  height: 100%;
}

.table-content::-webkit-scrollbar {
  width: 0;
}

.table-row {
  display: flex;
  justify-content: space-between;
  padding: 0.7rem 0.9rem;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  width: 100%;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: #ffffff;
  align-items: center;
}

.buttons-wrapper {
  display: flex;
  align-items: center;
  justify-content: end;
  gap: 0.3rem;
}

.btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 1.2rem;
  height: 1.2rem;
  cursor: pointer;
}

.buttons-wrapper {
  display: flex;
  align-items: center;
  justify-content: end;
  gap: 0.3rem;
}

.btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 1.2rem;
  height: 1.2rem;
  cursor: pointer;
}

.btn.edit {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(103, 103, 103, 0.15) 0%,
    rgba(255, 255, 255, 0.3) 100%
  );
  border-radius: 5px;
}

.btn.close {
  background: radial-gradient(217.5% 217.5% at 50% 50%, rgba(106, 28, 28, 0.5) 0%, #d03737 100%);
  border-radius: 5px;
}

.btn.edit:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(103, 103, 103, 0.2) 0%,
    rgba(255, 255, 255, 0.4) 100%
  );
}

.btn.close:hover {
  background: radial-gradient(217.5% 217.5% at 50% 50%, rgba(106, 28, 28, 0.7) 0%, #d03737 100%);
}
</style>
