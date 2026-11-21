<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { ranks, locales } = storeToRefs(menuData)

const permissionKeys = [
  'canWithdraw',
  'canDeposit',
  'canOrder',
  'canDirectSale',
  'canManageEmployees',
  'canEditRanks',
  'canEditPrices',
  'canManageStock',
  'canCreateCoupons',
  'canCreateListing'
]

const getPermissionCount = (rank) => {
  const permissions = rank.permissions || rank
  return permissionKeys.filter((key) => permissions[key]).length
}

const editRank = (key) => {
  const rank = ranks.value[key]
  if (!rank) return

  const permOptions = permissionKeys.map((pKey) => ({
    label: locales.value[pKey] || pKey,
    value: pKey,
    checked: rank.permissions ? !!rank.permissions[pKey] : !!rank[pKey]
  }))

  menuData.setPopupData({
    active: true,
    title: locales.value['edit_rank'] || 'Edit Rank',
    description:
      locales.value['edit_rank_desc'] || 'Adjust the name and permissions for this rank.',
    inputs: [
      {
        id: 'label',
        title: locales.value['rank_label'] || 'Rank Label',
        type: 'text',
        value: rank.label
      },
      {
        id: 'permissions',
        title: locales.value['permissions'] || 'Permissions',
        type: 'multi-select',
        options: permOptions
      }
    ],
    button: {
      label: locales.value['save'] || 'Save',
      action: async (response) => {
        const item = response.find((i) => i.id === 'label')
        const permsItem = response.find((i) => i.id === 'permissions')

        if (item && permsItem) {
          const newLabel = item.value
          const selectedPerms = permsItem.value
          const newRanks = { ...ranks.value }

          const updatedRank = {
            label: newLabel,
            permissions: {}
          }

          permissionKeys.forEach((pk) => {
            updatedRank.permissions[pk] = selectedPerms.includes(pk)
          })

          // Ensure boss always has canEditRanks
          if (key === 'boss') updatedRank.permissions.canEditRanks = true

          newRanks[key] = updatedRank
          let resp = await menuData.updateRanks(newRanks)
          if (resp) {
            menuData.closePopup()
          }
        }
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

const deleteRank = (key) => {
  const rank = ranks.value[key]
  if (!rank) return

  menuData.setPopupData({
    active: true,
    title: locales.value['confirmation_title'] || 'Confirmation',
    description:
      (locales.value['delete_rank_confirm'] || 'Are you sure you want to delete this rank?') +
      ` (${rank.label})`,
    button: {
      label: locales.value['delete'] || 'Delete',
      action: async () => {
        const newRanks = { ...ranks.value }
        delete newRanks[key]
        let resp = await menuData.updateRanks(newRanks)
        if (resp) {
          menuData.closePopup()
        }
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
</script>

<template>
  <div class="ranks-page scroll">
    <div class="ranks-grid">
      <div v-for="(rank, key) in ranks" :key="key" class="rank-card">
        <div class="rank-header">
          <div class="rank-info">
            <div class="name-row">
              <span class="name">{{ rank.label }}</span>
              <span v-if="key === 'boss'" class="system-badge">{{
                locales['system'] || 'System'
              }}</span>
            </div>
            <div class="perm-badge">
              {{ getPermissionCount(rank) }} {{ locales['permissions'] || 'Permissions' }}
            </div>
          </div>
          <div class="actions">
            <button class="list-action-btn" @click="editRank(key)" :title="locales['edit']">
              <svg
                width="14"
                height="14"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2.5"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
                <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
              </svg>
            </button>
            <button
              v-if="key !== 'boss'"
              class="list-action-btn delete"
              @click="deleteRank(key)"
              :title="locales['delete']"
            >
              <svg
                width="14"
                height="14"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2.5"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <polyline points="3 6 5 6 21 6" />
                <path
                  d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"
                />
              </svg>
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.ranks-page {
  height: 100%;
  padding-right: 0.5rem;
}

.ranks-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 1rem;
}

.rank-card {
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: rgb(255 255 255 / 4%) 0px 0px 26.4px inset;
  border-radius: 6px;
  padding: 1.2rem;
  transition: all 0.2s ease-in-out;
  display: flex;
  flex-direction: column;
}

.rank-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
}

.rank-info {
  display: flex;
  flex-direction: column;
}

.name-row {
  display: flex;
  align-items: center;
  gap: 0.6rem;
}

.name {
  color: #fff;
  font-weight: 700;
  font-size: 1rem;
  letter-spacing: 0.5px;
}

.system-badge {
  font-size: 0.65rem;
  padding: 0.2rem 0.5rem;
  background: var(--primary-color-01);
  color: var(--primary-color);
  border-radius: 4px;
  text-transform: uppercase;
  font-weight: 500;
  line-height: 100%;
}

.perm-badge {
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.3);
  font-weight: 500;
}

.actions {
  display: flex;
  gap: 0.5rem;
}

.list-action-btn {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  color: rgba(255, 255, 255, 0.4);
  width: 32px;
  height: 32px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s;
}

.list-action-btn:hover {
  background: var(--primary-color-01);
  color: var(--primary-color);
  border-color: var(--primary-color-04);
}

.list-action-btn.delete:hover {
  background: rgba(255, 82, 82, 0.1);
  color: #ff5252;
  border-color: rgba(255, 82, 82, 0.2);
}

.scroll {
  overflow-y: auto;
}

.scroll::-webkit-scrollbar {
  width: 4px;
}

.scroll::-webkit-scrollbar-thumb {
  background: var(--primary-color-04);
  border-radius: 10px;
}
</style>
