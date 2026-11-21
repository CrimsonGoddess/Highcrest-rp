<script setup>
import SearchIcon from '@/assets/search.svg'
import CancelIcon from '@/assets/cancel.svg'
import SettingIcon from '@/assets/setting.svg'
import EyeIcon from '@/assets/eye.svg'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { ref, computed, watch, onMounted, onUnmounted } from 'vue'
import { fetchNui } from '@/utils'

const menuData = useMenuData()
const { dealerships, locales } = storeToRefs(menuData)

const isVehiclesPage = ref(false)
const catalog = ref({})
const currentPage = ref(1)
const itemsPerPage = 20
let searchQuery = ref('')

const categoryFilter = ref('all')
const sortMode = ref('name')
const openFilter = ref(null)

const toggleVehiclesPage = async () => {
  if (!isVehiclesPage.value) {
    catalog.value = (await fetchNui('getCatalog')) || {}
    isVehiclesPage.value = true
    currentPage.value = 1
  } else {
    isVehiclesPage.value = false
  }
  searchQuery.value = ''
}

const refreshCatalog = async () => {
  catalog.value = (await fetchNui('getCatalog')) || {}
}

const formatCurrency = (value) => {
  return Number(value || 0).toLocaleString('en-US', {
    style: 'currency',
    currency: 'USD',
    maximumFractionDigits: 0
  })
}

const prettyCategory = (value) => {
  if (!value) return ''
  return value.charAt(0).toUpperCase() + value.slice(1)
}

// Categories that actually exist in the catalog, most used first
const categoryList = computed(() => {
  const counts = {}
  Object.values(catalog.value).forEach((v) => {
    if (v && v.category) counts[v.category] = (counts[v.category] || 0) + 1
  })
  return Object.entries(counts)
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .map(([value, count]) => ({ value, count, label: prettyCategory(value) }))
})

const categoryOptions = computed(() => [
  {
    value: 'all',
    label: `${locales.value['all'] || 'All'} (${Object.keys(catalog.value).length})`
  },
  ...categoryList.value.map((c) => ({ value: c.value, label: `${c.label} (${c.count})` }))
])

const sortOptions = computed(() => [
  { value: 'name', label: locales.value['sort_name'] || 'Name (A-Z)' },
  { value: 'price_desc', label: locales.value['sort_price_desc'] || 'Price (High to Low)' },
  { value: 'price_asc', label: locales.value['sort_price_asc'] || 'Price (Low to High)' },
  { value: 'category', label: locales.value['sort_category'] || 'Category' }
])

const currentCategoryLabel = computed(
  () => categoryOptions.value.find((o) => o.value === categoryFilter.value)?.label || ''
)

const currentSortLabel = computed(
  () => sortOptions.value.find((o) => o.value === sortMode.value)?.label || ''
)

const toggleFilter = (name) => {
  openFilter.value = openFilter.value === name ? null : name
}

const selectCategory = (value) => {
  categoryFilter.value = value
  openFilter.value = null
}

const selectSort = (value) => {
  sortMode.value = value
  openFilter.value = null
}

const filteredCatalog = computed(() => {
  const query = searchQuery.value.toLowerCase().trim()

  let entries = Object.entries(catalog.value).filter(([k, v]) => {
    if (categoryFilter.value !== 'all' && v.category !== categoryFilter.value) return false
    if (!query) return true
    return (
      k.toLowerCase().includes(query) ||
      (v.name && v.name.toLowerCase().includes(query)) ||
      (v.label && v.label.toLowerCase().includes(query)) ||
      (v.model && v.model.toLowerCase().includes(query)) ||
      (v.category && v.category.toLowerCase().includes(query))
    )
  })

  const fullName = ([k, v]) => `${v.label || ''} ${v.name || k}`.trim().toLowerCase()

  entries.sort((a, b) => {
    if (sortMode.value === 'price_desc') return (b[1].price || 0) - (a[1].price || 0)
    if (sortMode.value === 'price_asc') return (a[1].price || 0) - (b[1].price || 0)
    if (sortMode.value === 'category') {
      const diff = (a[1].category || '').localeCompare(b[1].category || '')
      if (diff !== 0) return diff
    }
    return fullName(a).localeCompare(fullName(b))
  })

  return entries
})

const paginatedCatalog = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage
  const end = start + itemsPerPage
  return filteredCatalog.value.slice(start, end)
})

const totalPages = computed(() => {
  return Math.max(1, Math.ceil(filteredCatalog.value.length / itemsPerPage))
})

const nextPage = () => {
  if (currentPage.value < totalPages.value) {
    currentPage.value++
  }
}

const prevPage = () => {
  if (currentPage.value > 1) {
    currentPage.value--
  }
}

// Watch search query to reset pagination
watch([searchQuery, categoryFilter, sortMode], () => {
  currentPage.value = 1
})

// Keep the page in range when the list shrinks (e.g. after a delete)
watch(totalPages, (pages) => {
  if (currentPage.value > pages) currentPage.value = pages
})

const handleMessage = (event) => {
  const data = event.data
  if (data.action === 'setCatalog') {
    catalog.value = data.catalog
  } else if (data.action === 'updateDealerships') {
    menuData.setDealerships(data.dealerships)
  }
}

// Close the catalog filters when clicking anywhere else
const handleOutsideClick = (event) => {
  if (!openFilter.value) return
  if (event.target.closest && event.target.closest('.filter-box')) return
  openFilter.value = null
}

onMounted(() => {
  window.addEventListener('message', handleMessage)
  window.addEventListener('click', handleOutsideClick)
})

onUnmounted(() => {
  window.removeEventListener('message', handleMessage)
  window.removeEventListener('click', handleOutsideClick)
})

const getStatus = (status) => {
  if (status === 0) {
    return { class: 'cancelled', text: locales.value['deactivated'] }
  } else if (status === 1) {
    return { class: 'completed', text: locales.value['active'] }
  } else {
    return { class: 'unknown', text: locales.value['unknown'] }
  }
}

const openDashboard = (value) => {
  menuData.setMenu('boss')
  menuData.setTab('dashboard')
  menuData.setBalance(value.balance)
  menuData.setOrders(value.orders)
  menuData.setSales(value.sales)
  menuData.setVehicles(value.vehicles)
  menuData.setListedVehicles(value.listings)

  fetchNui('setShop', value)
}

/* ------------------------------------------------------------------ *
 *  Catalog vehicle management (add / edit / delete)
 * ------------------------------------------------------------------ */

let vehicleFormId = 0

const confirmDeleteVehicle = (vehicle) => {
  let busy = false

  menuData.setPopupData({
    active: true,
    title: locales.value['delete_vehicle'] || 'Delete Vehicle',
    description:
      locales.value['delete_vehicle_confirm'] ||
      'This vehicle will be removed from the catalog and from every dealership selling it.',
    preview: { model: vehicle.model || vehicle.key },
    infoRows: [
      {
        title: locales.value['vehicle'] || 'Vehicle',
        value: `${vehicle.label || ''} ${vehicle.name || ''}`.trim() || vehicle.key
      },
      { title: locales.value['model'] || 'Model', value: vehicle.model || vehicle.key },
      { title: locales.value['category'] || 'Category', value: prettyCategory(vehicle.category) },
      { title: locales.value['price'] || 'Price', value: formatCurrency(vehicle.price) }
    ],
    button: {
      label: locales.value['delete'] || 'Delete',
      danger: true,
      action: async () => {
        if (busy) return
        busy = true

        const resp = await fetchNui('removeVehicleFromCatalog', {
          key: vehicle.key,
          name: vehicle.key
        })

        busy = false

        if (resp) {
          menuData.closePopup()
          await refreshCatalog()
        }
      }
    },
    thirdButton: {
      label: locales.value['cancel'] || 'Cancel',
      action: () => menuData.closePopup()
    }
  })
}

const openVehicleForm = async (mode, vehicle) => {
  const isEdit = mode === 'edit'
  const source = vehicle || {}
  const originalKey = isEdit ? source.key : null

  const categories = (await fetchNui('getCategories')) || []
  const options = categories.map((c) => ({
    value: c.value,
    label: c.count ? `${c.label || prettyCategory(c.value)} (${c.count})` : c.label || c.value
  }))

  const formId = ++vehicleFormId
  const isCurrentForm = () => menuData.popupData?.formId === formId
  const inputById = (id) => (menuData.popupData?.inputs || []).find((i) => i.id === id)

  const setPreview = (state, text) => {
    if (!isCurrentForm() || !menuData.popupData.preview) return
    menuData.popupData.preview.state = state
    menuData.popupData.preview.text = text
  }

  const required = locales.value['field_required'] || 'This field is required'
  const invalidChars = locales.value['invalid_spawn_name'] || 'Only letters, numbers and _ allowed'
  const keyPattern = /^[a-zA-Z0-9_]+$/

  // The catalog key mirrors the spawn name until the admin edits it by hand
  let autoKey = !isEdit
  let checkTimer = null
  let busy = false

  const checkModel = async (raw) => {
    const model = String(raw || '')
      .trim()
      .toLowerCase()

    if (!model) return setPreview('idle', '')

    setPreview('loading', locales.value['checking_model'] || 'Checking model...')

    const resp = await fetchNui('resolveVehicleModel', { model })

    if (!isCurrentForm()) return

    if (!resp || !resp.valid) {
      setPreview(
        'invalid',
        (locales.value['model_not_found'] || 'Model "%s" is not streamed on this server').replace(
          '%s',
          model
        )
      )
      return
    }

    setPreview(
      'valid',
      `${resp.label ? resp.label + ' ' : ''}${resp.name} · ${prettyCategory(resp.category)}`
    )

    const nameInput = inputById('name')
    const labelInput = inputById('label')
    const categoryInput = inputById('category')
    const keyInput = inputById('id')

    if (nameInput && !String(nameInput.value || '').trim()) nameInput.value = resp.name
    if (labelInput && !String(labelInput.value || '').trim()) labelInput.value = resp.label || ''
    if (categoryInput && !categoryInput.value?.value && resp.category) {
      categoryInput.value = options.find((o) => o.value === resp.category) || {
        value: resp.category,
        label: prettyCategory(resp.category)
      }
    }
    if (keyInput && autoKey) keyInput.value = model
  }

  const queueModelCheck = (value) => {
    if (checkTimer) clearTimeout(checkTimer)
    checkTimer = setTimeout(() => checkModel(value), 450)
  }

  menuData.setPopupData({
    active: true,
    formId,
    wide: true,
    gridInputs: true,
    title: isEdit
      ? `${locales.value['edit_vehicle'] || 'Edit Vehicle'} — ${source.key}`
      : locales.value['add_vehicle'] || 'Add Vehicle',
    description: isEdit
      ? locales.value['edit_vehicle_desc'] || 'Changes are applied to every dealership instantly.'
      : locales.value['add_vehicle_desc'] || 'Add a new vehicle to the global catalog.',
    preview: {
      inputId: 'model',
      state: 'idle',
      text: '',
      emptyText: locales.value['no_preview'] || 'Enter a spawn name'
    },
    inputs: [
      {
        id: 'model',
        title: locales.value['spawn_name'] || 'Spawn Name',
        type: 'text',
        half: true,
        value: source.model || '',
        placeholder: 'adder',
        hint: locales.value['spawn_name_hint'] || 'Model name used in game',
        onChange: (value) => queueModelCheck(value),
        validate: (value) => {
          const text = String(value || '').trim()
          if (!text) return required
          if (!keyPattern.test(text)) return invalidChars
          return null
        }
      },
      {
        id: 'id',
        title: locales.value['catalog_key'] || 'Catalog Key',
        type: 'text',
        half: true,
        value: source.key || '',
        placeholder: 'adder',
        hint: locales.value['catalog_key_hint'] || 'Unique id, usually the spawn name',
        onChange: () => {
          autoKey = false
        },
        validate: (value) => {
          const text = String(value || '')
            .trim()
            .toLowerCase()
          if (!text) return required
          if (!keyPattern.test(text)) return invalidChars
          if (catalog.value[text] && text !== originalKey) {
            return locales.value['vehicle_already_exists'] || 'This key is already in use'
          }
          return null
        }
      },
      {
        id: 'label',
        title: locales.value['brand'] || 'Brand',
        type: 'text',
        half: true,
        value: source.label || '',
        placeholder: 'Truffade',
        hint: locales.value['brand_hint'] || 'Optional manufacturer'
      },
      {
        id: 'name',
        title: locales.value['name'] || 'Name',
        type: 'text',
        half: true,
        value: source.name || '',
        placeholder: 'Adder',
        validate: (value) => (String(value || '').trim() ? null : required)
      },
      {
        id: 'price',
        title: locales.value['base_price'] || 'Base Price',
        type: 'number',
        half: true,
        value: source.price ?? '',
        placeholder: '100000',
        hint: source.price ? formatCurrency(source.price) : locales.value['price_hint'] || 'Buy price for dealerships',
        onChange: (value) => {
          const input = inputById('price')
          if (!input) return
          const number = Number(value)
          input.hint = number > 0 ? formatCurrency(number) : locales.value['price_hint'] || 'Buy price for dealerships'
        },
        validate: (value) => {
          if (value === '' || value === null || value === undefined) return required
          const number = Number(value)
          if (!number || number < 1) return locales.value['edit_invalid'] || 'Price must be greater than $0'
          return null
        }
      },
      {
        id: 'category',
        title: locales.value['category'] || 'Category',
        type: 'dropdown',
        half: true,
        creatable: true,
        placeholder: locales.value['select_category'] || 'Select Category',
        value: source.category
          ? options.find((o) => o.value === source.category) || {
              value: source.category,
              label: prettyCategory(source.category)
            }
          : null,
        options: options,
        validate: (value) => (value ? null : required)
      }
    ],
    button: {
      label: isEdit ? locales.value['save'] || 'Save' : locales.value['create'] || 'Create',
      action: async (response) => {
        if (busy) return
        busy = true

        const data = {}
        response.forEach((r) => {
          data[r.id] = r.value
        })

        data.model = String(data.model || '')
          .trim()
          .toLowerCase()
        data.id = String(data.id || '')
          .trim()
          .toLowerCase()
        data.name = String(data.name || '').trim()
        data.label = String(data.label || '').trim()
        data.price = Number(data.price)

        if (isEdit) data.key = originalKey

        const resp = await fetchNui(
          isEdit ? 'editVehicleFromCatalog' : 'addVehicleToCatalog',
          data
        )

        busy = false

        if (resp) {
          menuData.closePopup()
          await refreshCatalog()
        }
      }
    },
    secondaryButton: isEdit
      ? {
          label: locales.value['delete'] || 'Delete',
          action: () => confirmDeleteVehicle(source)
        }
      : {
          label: locales.value['cancel'] || 'Cancel',
          action: () => menuData.closePopup()
        },
    thirdButton: isEdit
      ? {
          label: locales.value['cancel'] || 'Cancel',
          action: () => menuData.closePopup()
        }
      : null
  })

  if (isEdit && source.model) {
    checkModel(source.model)
  }
}

const setPopup = async (type, value) => {
  if (type === 'edit') {
    let categories = await fetchNui('getCategories')
    let newlocations = value.locations

    value.vehicles.forEach((vehicle) => {
      if (vehicle.category) {
        categories.forEach((cat, i) => {
          if (cat.value === vehicle.category) {
            categories[i].checked = true
          }
        })
      }
    })

    menuData.setPopupData({
      active: true,
      title: locales.value['edit_price'],
      description: locales.value['editing_details'],
      inputs: [
        {
          id: 'name',
          title: locales.value['name'],
          type: 'text',
          value: value.name,
          placeholder: locales.value['name_placeholder']
        },
        {
          id: 'price',
          title: locales.value['price'],
          type: 'number',
          value: value.price,
          placeholder: locales.value['price_placeholder']
        },
        {
          id: 'blip',
          title: locales.value['blip'],
          type: 'number',
          value: value.blip,
          placeholder: locales.value['blip_placeholder']
        },
        {
          id: 'job',
          title: locales.value['job'],
          type: 'text',
          value: value.job,
          placeholder: locales.value['job_placeholder']
        },
        {
          id: 'pedModel',
          title: locales.value['pedModel'],
          type: 'text',
          value: value.pedModel,
          placeholder: locales.value['pedModel_placeholder']
        },
        {
          id: 'type',
          title: locales.value['type'],
          type: 'dropdown',
          placeholder: locales.value['type_placeholder'],
          value: { value: value.type, label: value.type },
          options: [
            { value: 'owned', label: 'Owned' },
            { value: 'self-served', label: 'Self-Served' }
          ]
        },
        {
          id: 'locations',
          title: locales.value['locations'],
          type: 'buttons',
          buttons: [
            {
              value: newlocations['dashboard'],
              title: locales.value['dashboard'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'dashboard',
                  type: 'marker'
                })
                if (resp) {
                  newlocations['dashboard'] = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: newlocations['dealership'],
              title: locales.value['dealership'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'dealership',
                  type: 'marker'
                })
                if (resp) {
                  newlocations['dealership'] = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: newlocations['purchase'],
              title: locales.value['purchase'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'purchase',
                  type: 'marker'
                })
                if (resp) {
                  newlocations['purchase'] = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: newlocations['ped'],
              title: locales.value['ped'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', { id: 'ped', type: 'ped' })
                if (resp) {
                  newlocations['ped'] = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: newlocations['preview'],
              title: locales.value['preview'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'preview',
                  type: 'vehicle'
                })
                if (resp) {
                  newlocations['preview'] = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: newlocations['spawn'],
              title: locales.value['spawn'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', { id: 'spawn', type: 'vehicle' })
                if (resp) {
                  newlocations['spawn'] = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: newlocations['test'],
              title: locales.value['test'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', { id: 'test', type: 'vehicle' })
                if (resp) {
                  newlocations['test'] = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: newlocations['orderPoint'],
              title: locales.value['orderPoint'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'orderPoint',
                  type: 'vehicle'
                })
                if (resp) {
                  newlocations['orderPoint'] = resp
                }
                menuData.setHide(false)
              }
            }
          ]
        },
        {
          id: 'categories',
          title: locales.value['categories'],
          type: 'multi-select',
          placeholder: locales.value['categories_placeholder'],
          value: [],
          options: categories
        }
      ],
      button: {
        label: 'Update',
        action: async (response) => {
          let hasMissing = false
          let missingFields = []

          for (let r of response) {
            if (r.id === 'categories' && (!r.value || r.value.length === 0)) {
              hasMissing = true
              missingFields.push(locales.value['categories'] || 'Categories')
            } else if (!r.value && r.value !== 0) {
              hasMissing = true
              missingFields.push(locales.value[r.id] || r.id)
            }
          }

          for (let key in newlocations) {
            if (
              newlocations[key].x === 0 &&
              newlocations[key].y === 0 &&
              newlocations[key].z === 0
            ) {
              hasMissing = true
              missingFields.push(locales.value[key] || key)
            }
          }

          if (hasMissing) {
            fetchNui('notify', {
              message: `${locales.value['missing_fields'] || 'Missing:'} ${missingFields.join(', ')}`,
              type: 'error'
            })
            return
          }

          let resp = await fetchNui('updateDealership', {
            id: value.id,
            data: response,
            locations: newlocations,
            oldName: value.name
          })

          if (resp) {
            menuData.closePopup()
            menuData.updateDealership(value.name, resp)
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
  } else if (type === 'delete') {
    menuData.setPopupData({
      active: true,
      title: locales.value['delete_dealership'],
      description: locales.value['delete_confirmation'],
      button: {
        label: locales.value['delete'],
        action: async () => {
          let resp = await fetchNui('deleteDealership', { name: value.name })

          if (resp) {
            menuData.deleteDealership(value.name)
          }

          menuData.closePopup()
        }
      },
      secondaryButton: {
        label: locales.value['cancel'],
        action: () => {
          menuData.closePopup()
        }
      }
    })
  } else if (type === 'create') {
    let categories = await fetchNui('getCategories')

    let locations = {
      dashboard: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      },
      dealership: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      },
      purchase: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      },
      ped: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      },
      preview: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      },
      spawn: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      },
      test: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      },
      orderPoint: {
        x: 0,
        y: 0,
        z: 0,
        w: 0
      }
    }

    menuData.setPopupData({
      active: true,
      title: locales.value['create_dealership'],
      description: locales.value['create_dealership_description'],
      inputs: [
        {
          id: 'name',
          title: locales.value['name'],
          type: 'text',
          placeholder: locales.value['name_placeholder']
        },
        {
          id: 'price',
          title: locales.value['price'],
          type: 'number',
          placeholder: locales.value['price_placeholder']
        },
        {
          id: 'blip',
          title: locales.value['blip'],
          type: 'number',
          placeholder: locales.value['blip_placeholder']
        },
        {
          id: 'job',
          title: locales.value['job'],
          type: 'text',
          placeholder: locales.value['job_placeholder']
        },
        {
          id: 'pedModel',
          title: locales.value['pedModel'],
          type: 'text',
          value: 'ig_siemonyetarian',
          placeholder: locales.value['pedModel_placeholder']
        },
        {
          id: 'type',
          title: locales.value['type'],
          type: 'dropdown',
          placeholder: locales.value['type_placeholder'],
          value: { value: 'owned', label: 'owned' },
          options: [
            { value: 'owned', label: 'owned' },
            { value: 'self-served', label: 'self-served' }
          ]
        },
        {
          id: 'locations',
          title: locales.value['locations'],
          type: 'buttons',
          buttons: [
            {
              value: locations['dashboard'],
              title: locales.value['dashboard'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'dashboard',
                  type: 'marker'
                })
                if (resp) {
                  locations.dashboard = resp
                  menuData.popupData.inputs[6].buttons[0].value = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: locations['dealership'],
              title: locales.value['dealership'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'dealership',
                  type: 'marker'
                })
                if (resp) {
                  locations.dealership = resp
                  menuData.popupData.inputs[6].buttons[1].value = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: locations['purchase'],
              title: locales.value['purchase'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'purchase',
                  type: 'marker'
                })
                if (resp) {
                  locations.purchase = resp
                  menuData.popupData.inputs[6].buttons[2].value = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: locations['ped'],
              title: locales.value['ped'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', { id: 'ped', type: 'ped' })
                if (resp) {
                  locations.ped = resp
                  menuData.popupData.inputs[6].buttons[3].value = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: locations['preview'],
              title: locales.value['preview'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'preview',
                  type: 'vehicle'
                })
                if (resp) {
                  locations.preview = resp
                  menuData.popupData.inputs[6].buttons[4].value = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: locations['spawn'],
              title: locales.value['spawn'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', { id: 'spawn', type: 'vehicle' })
                if (resp) {
                  locations.spawn = resp
                  menuData.popupData.inputs[6].buttons[5].value = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: locations['test'],
              title: locales.value['test'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', { id: 'test', type: 'vehicle' })
                if (resp) {
                  locations.test = resp
                  menuData.popupData.inputs[6].buttons[6].value = resp
                }
                menuData.setHide(false)
              }
            },
            {
              value: locations['orderPoint'],
              title: locales.value['orderPoint'],
              action: async () => {
                menuData.setHide(true)
                let resp = await fetchNui('openLocationSelector', {
                  id: 'orderPoint',
                  type: 'vehicle'
                })
                if (resp) {
                  locations.orderPoint = resp
                  menuData.popupData.inputs[6].buttons[7].value = resp
                }
                menuData.setHide(false)
              }
            }
          ]
        },
        {
          id: 'categories',
          title: locales.value['categories'],
          type: 'multi-select',
          placeholder: locales.value['choose_categories'],
          value: [],
          options: categories
        }
      ],
      button: {
        label: 'Create',
        action: async (response) => {
          let hasMissing = false
          let missingFields = []

          for (let r of response) {
            if (r.id === 'categories' && (!r.value || r.value.length === 0)) {
              hasMissing = true
              missingFields.push(locales.value['categories'] || 'Categories')
            } else if (!r.value && r.value !== 0) {
              hasMissing = true
              missingFields.push(locales.value[r.id] || r.id)
            }
          }

          for (let key in locations) {
            if (locations[key].x === 0 && locations[key].y === 0 && locations[key].z === 0) {
              hasMissing = true
              missingFields.push(locales.value[key] || key)
            }
          }

          if (hasMissing) {
            fetchNui('notify', {
              message: `${locales.value['missing_fields'] || 'Missing:'} ${missingFields.join(', ')}`,
              type: 'error'
            })
            return
          }

          let resp = await fetchNui('createDealership', {
            data: response,
            locations: locations
          })

          if (resp) {
            menuData.closeMenu()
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
}
</script>

<template>
  <div class="admin-menu">
    <div class="header">
      <div class="title-wrapper">
        <div class="logo-wrapper">
          <svg
            width="16"
            height="20"
            viewBox="0 0 16 20"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              d="M15.5556 3.9049C14.0849 3.9049 12.8889 2.73326 12.8889 1.29254C12.8889 1.17707 12.8421 1.06632 12.7587 0.984671C12.6754 0.903019 12.5623 0.857147 12.4444 0.857147H3.55556C3.43768 0.857147 3.32464 0.903019 3.24129 0.984671C3.15794 1.06632 3.11111 1.17707 3.11111 1.29254C3.11111 2.73326 1.91511 3.9049 0.444444 3.9049C0.32657 3.9049 0.213524 3.95077 0.130175 4.03242C0.0468253 4.11407 0 4.22482 0 4.34029V7.6606C0 12.6964 3.07467 17.1905 7.83289 19.1101C7.94138 19.1538 8.06306 19.1538 8.17156 19.1101C12.9271 17.1909 16 12.6968 16 7.6606V4.34029C16 4.22482 15.9532 4.11407 15.8698 4.03242C15.7865 3.95077 15.6734 3.9049 15.5556 3.9049Z"
              :fill="'var(--primary-color)'"
            />
          </svg>
        </div>
        <div class="text-wrapper">
          <div class="title">
            <span>{{ locales['admin'] }}</span> <span>{{ locales['menu'] }}</span>
          </div>
          <div class="subtitle">{{ locales['manage_dealership'] }}</div>
        </div>
      </div>

      <div class="buttons-wrapper">
        <div
          class="create-button"
          v-if="isVehiclesPage"
          @click="openVehicleForm('add')"
        >
          <div class="icon">
            <svg
              width="11"
              height="10"
              viewBox="0 0 11 10"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                fill-rule="evenodd"
                clip-rule="evenodd"
                d="M5.5 0C2.73858 0 0.5 2.23858 0.5 5C0.5 7.76142 2.73858 10 5.5 10C8.26142 10 10.5 7.76142 10.5 5C10.5 2.23858 8.26142 0 5.5 0ZM5.88462 3.46154C5.88462 3.24912 5.71242 3.07692 5.5 3.07692C5.28758 3.07692 5.11538 3.24912 5.11538 3.46154V4.61538H3.96154C3.74912 4.61538 3.57692 4.78758 3.57692 5C3.57692 5.21242 3.74912 5.38462 3.96154 5.38462H5.11538V6.53846C5.11538 6.75088 5.28758 6.92308 5.5 6.92308C5.71242 6.92308 5.88462 6.75088 5.88462 6.53846V5.38462H7.03846C7.25088 5.38462 7.42308 5.21242 7.42308 5C7.42308 4.78758 7.25088 4.61538 7.03846 4.61538H5.88462V3.46154Z"
                fill="var(--primary-color)"
              />
            </svg>
          </div>
          <span>{{ locales['add_vehicle'] || 'Add Vehicle' }}</span>
        </div>

        <div class="create-button" v-if="!isVehiclesPage" @click="setPopup('create', {})">
          <div class="icon">
            <svg
              width="11"
              height="10"
              viewBox="0 0 11 10"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                fill-rule="evenodd"
                clip-rule="evenodd"
                d="M5.5 0C2.73858 0 0.5 2.23858 0.5 5C0.5 7.76142 2.73858 10 5.5 10C8.26142 10 10.5 7.76142 10.5 5C10.5 2.23858 8.26142 0 5.5 0ZM5.88462 3.46154C5.88462 3.24912 5.71242 3.07692 5.5 3.07692C5.28758 3.07692 5.11538 3.24912 5.11538 3.46154V4.61538H3.96154C3.74912 4.61538 3.57692 4.78758 3.57692 5C3.57692 5.21242 3.74912 5.38462 3.96154 5.38462H5.11538V6.53846C5.11538 6.75088 5.28758 6.92308 5.5 6.92308C5.71242 6.92308 5.88462 6.75088 5.88462 6.53846V5.38462H7.03846C7.25088 5.38462 7.42308 5.21242 7.42308 5C7.42308 4.78758 7.25088 4.61538 7.03846 4.61538H5.88462V3.46154Z"
                fill="var(--primary-color)"
              />
            </svg>
          </div>
          <span>{{ locales['create'] }}</span>
        </div>

        <div class="create-button" @click="toggleVehiclesPage">
          <div class="icon">
            <svg
              v-if="!isVehiclesPage"
              width="12"
              height="12"
              viewBox="0 0 24 24"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M11 4H4C2.9 4 2 4.9 2 6V20C2 21.1 2.9 22 4 22H18C19.1 22 20 21.1 20 20V13"
                stroke="var(--primary-color)"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              />
              <path
                d="M18.5 2.5C18.8978 2.10217 19.4374 1.87868 20 1.87868C20.5626 1.87868 21.1022 2.10217 21.5 2.5C21.8978 2.89782 22.1213 3.43739 22.1213 4C22.1213 4.56261 21.8978 5.10217 21.5 5.5L12 15L8 16L9 12L18.5 2.5Z"
                stroke="var(--primary-color)"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              />
            </svg>
            <svg
              v-else
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M19 12H5M5 12L12 19M5 12L12 5"
                stroke="var(--primary-color)"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              />
            </svg>
          </div>
          <span>{{ isVehiclesPage ? locales['back'] || 'Back' : locales['edit_vehicles'] || 'Edit Vehicles' }}</span>
        </div>

        <div class="close-btn" @click="menuData.closeMenu()">
          <svg
            width="14"
            height="14"
            viewBox="0 0 14 14"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              d="M1 13L13 1M1 1L13 13"
              stroke="white"
              stroke-opacity="0.3"
              stroke-width="1.5"
              stroke-linecap="round"
              stroke-linejoin="round"
            />
          </svg>
        </div>
      </div>
    </div>

    <div class="content-wrapper">
      <div class="content">
        <div class="toolbar">
          <div class="search-box">
            <div class="icon"><img :src="SearchIcon" alt="Search Icon" /></div>
            <input
              type="text"
              :placeholder="
                isVehiclesPage
                  ? locales['search_vehicle'] || 'Search vehicle by name.'
                  : locales['search_dealership']
              "
              v-model="searchQuery"
            />
          </div>

          <template v-if="isVehiclesPage">
            <div
              class="filter-box"
              :class="{ active: openFilter === 'category' }"
              @click="toggleFilter('category')"
            >
              <div class="filter-label">{{ locales['category'] || 'Category' }}</div>
              <div class="filter-value">{{ currentCategoryLabel }}</div>
              <div class="filter-items" @click.stop>
                <div
                  class="filter-item"
                  v-for="option in categoryOptions"
                  :key="option.value"
                  :class="{ selected: option.value === categoryFilter }"
                  @click="selectCategory(option.value)"
                >
                  {{ option.label }}
                </div>
              </div>
            </div>

            <div
              class="filter-box"
              :class="{ active: openFilter === 'sort' }"
              @click="toggleFilter('sort')"
            >
              <div class="filter-label">{{ locales['sort_by'] || 'Sort' }}</div>
              <div class="filter-value">{{ currentSortLabel }}</div>
              <div class="filter-items" @click.stop>
                <div
                  class="filter-item"
                  v-for="option in sortOptions"
                  :key="option.value"
                  :class="{ selected: option.value === sortMode }"
                  @click="selectSort(option.value)"
                >
                  {{ option.label }}
                </div>
              </div>
            </div>
          </template>
        </div>

        <div class="table" v-if="!isVehiclesPage">
          <div class="table-header">
            <div class="tab-item">{{ locales['id'] }}</div>
            <div class="tab-item">{{ locales['type'] }}</div>
            <div class="tab-item">{{ locales['name'] }}</div>
            <div class="tab-item">{{ locales['owner'] }}</div>
            <div class="tab-item">{{ locales['balance'] }}</div>
            <div class="tab-item">{{ locales['status'] }}</div>
            <div class="tab-item"></div>
          </div>

          <div class="table-content">
            <div class="table-row" v-for="value in dealerships" :key="value.id">
              <div class="tab-item">{{ value.id }}</div>
              <div class="tab-item">{{ value.type }}</div>
              <div class="tab-item">{{ value.name }}</div>
              <div class="tab-item">{{ value?.owner || locales['none'] }}</div>
              <div class="tab-item">
                {{ value.balance.toLocaleString('en-US', { style: 'currency', currency: 'USD' }) }}
              </div>
              <div class="tab-item status" :class="getStatus(value.status).class">
                <div class="box">{{ getStatus(value.status).text }}</div>
              </div>
              <div class="tab-item">
                <div class="buttons-wrapper">
                  <div class="btn open" @click="openDashboard(value)">
                    <img :src="EyeIcon" alt="Eye Icon" />
                  </div>
                  <div class="btn edit" @click="setPopup('edit', value)">
                    <img :src="SettingIcon" alt="Setting Icon" />
                  </div>
                  <div class="btn purchase" @click="setPopup('delete', value)">
                    <img :src="CancelIcon" alt="Cancel Icon" />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div class="table" v-else>
          <div class="table-header">
            <div class="tab-item" style="width: 13%">{{ locales['image'] || 'Image' }}</div>
            <div class="tab-item" style="width: 18%">{{ locales['catalog_key'] || 'Key' }}</div>
            <div class="tab-item" style="width: 27%">{{ locales['name'] || 'Name' }}</div>
            <div class="tab-item" style="width: 15%">{{ locales['category'] || 'Category' }}</div>
            <div class="tab-item" style="width: 15%">{{ locales['price'] || 'Price' }}</div>
            <div class="tab-item" style="width: 12%"></div>
          </div>
          <div class="table-content">
            <div class="table-row" v-for="[key, veh] in paginatedCatalog" :key="key">
              <div class="tab-item" style="width: 13%">
                <img
                  :src="`https://docs.fivem.net/vehicles/${veh.model || key}.webp`"
                  alt="Vehicle Image"
                  class="veh-image"
                  @error="(e) => (e.target.src = 'https://docs.fivem.net/vehicles/placeholder.webp')"
                />
              </div>
              <div class="tab-item key-cell" style="width: 18%">
                {{ key }}
                <div class="model-badge" v-if="veh.model && veh.model !== key">{{ veh.model }}</div>
              </div>
              <div class="tab-item" style="width: 27%">
                {{ `${veh.label || ''} ${veh.name || ''}`.trim() || key }}
              </div>
              <div class="tab-item" style="width: 15%">{{ prettyCategory(veh.category) }}</div>
              <div class="tab-item" style="width: 15%">
                {{ formatCurrency(veh.price) }}
              </div>
              <div class="tab-item" style="width: 12%">
                <div class="buttons-wrapper">
                  <div class="btn edit" @click="openVehicleForm('edit', { ...veh, key: key })">
                    <img :src="SettingIcon" alt="Setting Icon" />
                  </div>
                  <div
                    class="btn purchase"
                    @click="confirmDeleteVehicle({ ...veh, key: key })"
                  >
                    <img :src="CancelIcon" alt="Cancel Icon" />
                  </div>
                </div>
              </div>
            </div>

            <div class="empty-state" v-if="filteredCatalog.length === 0">
              {{ locales['no_vehicles_found'] || 'No vehicles match your search.' }}
            </div>
          </div>

          <!-- Pagination Controls -->
          <div class="pagination-wrapper">
            <div class="page-btn" :class="{ disabled: currentPage === 1 }" @click="prevPage">
              &lt;
            </div>
            <div class="page-info">
              {{ locales['page'] || 'Page' }} {{ currentPage }} / {{ totalPages }}
              <span class="total-results">({{ filteredCatalog.length }} {{ locales['results'] || 'results' }})</span>
            </div>
            <div class="page-btn" :class="{ disabled: currentPage === totalPages }" @click="nextPage">
              &gt;
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.admin-menu {
  position: absolute;
  left: 50%;
  top: 50%;
  transform: translate(-50%, -50%);
  background: var(--background-primary);
  border-radius: 10px;
  height: 60vh;
  display: flex;
  flex-direction: column;
  transition: all 0.3s ease-in-out;
  overflow: hidden;
}

.header {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 1.5rem;
  padding-bottom: 1rem;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  gap: 1.3rem;
}

.title-wrapper {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
}

.logo-wrapper {
  background: radial-gradient(
    137.14% 137.14% at 50% 50%,
    var(--primary-color-01) 0%,
    rgba(105, 255, 236, 0) 100%
  );
  border-radius: 5px;
  width: 2.5rem;
  height: 2.5rem;
  display: flex;
  align-items: center;
  justify-content: center;
}

.title {
  display: flex;
  align-items: center;
}

.title span:first-child {
  font-family: 'Poppins';
  font-weight: 700;
  font-size: 1.1rem;
  background: linear-gradient(
    97.8deg,
    var(--button-secondary-start) 2.68%,
    var(--button-secondary-end) 114.28%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  text-fill-color: transparent;
  text-shadow: 0px 1px 29px rgba(255, 255, 255, 0.4);
  line-height: 100%;
}

.title span:last-child {
  font-family: 'Christopher';
  font-weight: 500;
  font-size: 2rem;
  background: linear-gradient(
    102.8deg,
    var(--button-primary-start) 0%,
    var(--button-primary-end) 112.34%
  );
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  text-fill-color: transparent;
  text-shadow: 0px 1px 29px var(--primary-color-04);
  line-height: 100%;
}

.subtitle {
  font-family: 'Poppins';
  font-size: 0.8rem;
  text-align: center;
  color: rgba(255, 255, 255, 0.5);
  line-height: 100%;
}

.content-wrapper {
  padding: 1.5rem;
  width: 52.1vw;
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  flex: 1;
  overflow: hidden;
}

.content-header .close-btn {
  width: 1.9rem;
  height: 1.9rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: radial-gradient(
    213.33% 213.33% at 50% 50%,
    rgba(153, 153, 153, 0.05) 0%,
    rgba(255, 255, 255, 0.1) 100%
  );
  border-radius: 5px;
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.content-header .close-btn:hover {
  background: radial-gradient(
    213.33% 213.33% at 50% 50%,
    rgba(153, 153, 153, 0.1) 0%,
    rgba(255, 255, 255, 0.2) 100%
  );
}

.close-btn:active {
  transform: scale(0.9);
}

.content {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  flex: 1;
  overflow: hidden;
}

.buttons-wrapper {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.buttons-wrapper .create-button {
  background: var(--primary-color-01);
  border: 0.5px dashed var(--primary-color);
  border-radius: 5px;
  display: flex;
  height: 1.9rem;
  align-items: center;
  gap: 0.3rem;
  padding: 0 1.4rem;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: var(--primary-color);
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.create-button .icon {
  display: flex;
  align-items: center;
  justify-content: center;
}

.create-button:hover {
  background: var(--primary-color-02);
}

.create-button:active {
  transform: scale(0.95);
}

.close-btn {
  width: 1.9rem;
  height: 1.9rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: radial-gradient(
    213.33% 213.33% at 50% 50%,
    rgba(153, 153, 153, 0.05) 0%,
    rgba(255, 255, 255, 0.1) 100%
  );
  border-radius: 5px;
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.close-btn:hover {
  background: radial-gradient(
    213.33% 213.33% at 50% 50%,
    rgba(153, 153, 153, 0.1) 0%,
    rgba(255, 255, 255, 0.2) 100%
  );
}

.close-btn:active {
  transform: scale(0.95);
}

.toolbar {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  width: 100%;
}

.search-box {
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  padding: 0 0.8rem;
  gap: 0.4vw;
  width: 100%;
  flex: 1;
  height: 2.6rem;
}

/* Catalog filters — same surface language as the search box */
.filter-box {
  position: relative;
  flex: 0 0 11rem;
  height: 2.6rem;
  padding: 0 0.8rem;
  display: flex;
  flex-direction: column;
  justify-content: center;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  font-family: 'Poppins';
  cursor: pointer;
  user-select: none;
  transition: all 0.1s ease-in-out;
}

.filter-box:hover {
  border-color: rgba(255, 255, 255, 0.12);
}

.filter-box.active {
  border-color: var(--primary-color);
}

.filter-label {
  font-size: 0.6rem;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  color: rgba(255, 255, 255, 0.3);
  line-height: 1.2;
}

.filter-value {
  font-size: 0.8rem;
  color: #ffffff;
  line-height: 1.2;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.filter-items {
  display: none;
  position: absolute;
  left: -1px;
  top: calc(100% + 3px);
  width: calc(100% + 2px);
  max-height: 15rem;
  overflow-y: auto;
  flex-direction: column;
  gap: 0.25rem;
  background: #121418;
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  border-radius: 5px;
  padding: 0.4rem;
  z-index: 50;
}

.filter-box.active .filter-items {
  display: flex;
}

.filter-items::-webkit-scrollbar {
  width: 0;
}

.filter-item {
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.7);
  padding: 0.45rem 0.5rem;
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.1s ease-in-out;
}

.filter-item:hover {
  background: rgba(255, 255, 255, 0.05);
  color: #ffffff;
}

.filter-item.selected {
  background: var(--primary-color-01);
  color: var(--primary-color);
}

.key-cell {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.35rem;
}

.model-badge {
  font-size: 0.65rem;
  color: rgba(255, 255, 255, 0.4);
  background: rgba(255, 255, 255, 0.05);
  border-radius: 3px;
  padding: 0.1rem 0.3rem;
  line-height: normal;
}

.empty-state {
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 3rem 1rem;
  font-family: 'Poppins';
  font-size: 0.85rem;
  color: rgba(255, 255, 255, 0.25);
}

.search-box .icon {
  display: flex;
}

.search-box .icon img {
  width: 1rem;
  height: 1rem;
}

.search-box input {
  background: transparent;
  border: none;
  outline: none;
  color: white;
  font-size: 0.9rem;
  font-family: 'Poppins';
  line-height: 100%;
  width: 100%;
}

.table {
  width: 100%;
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  overflow: hidden;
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
  width: calc(100% / 7);
  text-align: center;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.table-content {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
  width: 100%;
  overflow-y: scroll;
  flex: 1;
}

.table-content::-webkit-scrollbar {
  width: 0;
}

.table-row {
  display: flex;
  justify-content: space-between;
  padding: 0.6rem 0.9rem;
  align-items: center;
  background: rgba(255, 255, 255, 0.02);
  border: 0.5px solid rgba(255, 255, 255, 0.06);
  box-shadow: inset 0px 0px 26.4px rgba(255, 255, 255, 0.04);
  border-radius: 5px;
  width: 100%;
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: var(--text-primary);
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

.btn img {
  width: 0.8rem;
  height: 0.8rem;
  object-fit: contain;
}

.btn.edit {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(103, 103, 103, 0.15) 0%,
    rgba(255, 255, 255, 0.3) 100%
  );
  border-radius: 5px;
}

.btn.purchase {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(106, 28, 28, 0.5) 0%,
    var(--status-danger) 100%
  );

  border-radius: 5px;
}

.btn.edit:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(103, 103, 103, 0.2) 0%,
    rgba(255, 255, 255, 0.4) 100%
  );
}

.btn.purchase:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(106, 28, 28, 0.7) 0%,
    var(--status-danger) 100%
  );
}

.btn.open {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(49, 255, 118, 0.15) 0%,
    rgba(255, 255, 255, 0.3) 100%
  );
}

.btn.open:hover {
  background: radial-gradient(
    217.5% 217.5% at 50% 50%,
    rgba(49, 255, 118, 0.2) 0%,
    rgba(255, 255, 255, 0.4) 100%
  );
}

.btn {
  border-radius: 5px;
  transition: all 0.1s ease-in-out;
}

.btn:active {
  transform: scale(0.93);
}

.status {
  display: flex;
  align-items: center;
  justify-content: center;
}

.status.pending .box {
  color: var(--status-warning);
  background: rgba(215, 128, 36, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}

.status.completed .box {
  color: var(--status-success);
  background: rgba(31, 138, 67, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}

.status.cancelled .box {
  color: var(--status-error);
  background: rgba(235, 51, 51, 0.1);
  border-radius: 5px;
  padding: 0.2rem 0.5rem;
  width: fit-content;
}

.veh-image {
  width: 4rem;
  height: 2.5rem;
  object-fit: contain;
  filter: drop-shadow(0 0 5px rgba(255, 255, 255, 0.1));
}

.pagination-wrapper {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 1rem;
  padding-top: 0.8rem;
  font-family: 'Poppins';
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.6);
  border-top: 1px solid rgba(255, 255, 255, 0.05);
}

.page-btn {
  background: rgba(255, 255, 255, 0.05);
  border: 0.5px solid rgba(255, 255, 255, 0.1);
  border-radius: 4px;
  width: 1.6rem;
  height: 1.6rem;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s ease;
  user-select: none;
  font-size: 0.7rem;
}

.page-btn:hover:not(.disabled) {
  background: var(--primary-color-01);
  color: var(--primary-color);
  border-color: var(--primary-color);
}

.page-btn.disabled {
  opacity: 0.3;
  cursor: not-allowed;
}

.total-results {
  font-size: 0.75rem;
  margin-left: 0.5rem;
  color: rgba(255, 255, 255, 0.3);
}
</style>
