<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue'

const props = defineProps({
  modelValue: [String, Number],
  options: {
    type: Array,
    required: true,
  },
  placeholder: {
    type: String,
    default: 'Select...',
  },
})

const emit = defineEmits(['update:modelValue'])

const isOpen = ref(false)
const selectRef = ref(null)

const toggleDropdown = () => {
  isOpen.value = !isOpen.value
}

const selectOption = (option) => {
  const value = typeof option === 'object' ? option.value : option
  emit('update:modelValue', value)
  isOpen.value = false
}

const getLabel = (value) => {
  const option = props.options.find((opt) => {
    if (typeof opt === 'object') return opt.value === value
    return opt === value
  })
  if (!option) return props.placeholder
  return typeof option === 'object' ? option.label : option
}

const handleClickOutside = (event) => {
  if (selectRef.value && !selectRef.value.contains(event.target)) {
    isOpen.value = false
  }
}

onMounted(() => {
  window.addEventListener('mousedown', handleClickOutside)
})

onBeforeUnmount(() => {
  window.removeEventListener('mousedown', handleClickOutside)
})
</script>

<template>
  <div class="custom-select" ref="selectRef" :class="{ active: isOpen }">
    <div class="select-box" @click="toggleDropdown">
      <span class="selected-value">{{ getLabel(modelValue) }}</span>
      <div class="arrow" :class="{ open: isOpen }">
        <svg
          width="10"
          height="6"
          viewBox="0 0 10 6"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path
            d="M1 1L5 5L9 1"
            stroke="currentColor"
            stroke-width="1.5"
            stroke-linecap="round"
            stroke-linejoin="round"
          />
        </svg>
      </div>
    </div>

    <Transition name="dropdown">
      <div class="options-container" v-if="isOpen">
        <div
          v-for="(option, index) in options"
          :key="index"
          class="option"
          :class="{ selected: (typeof option === 'object' ? option.value : option) === modelValue }"
          @click="selectOption(option)"
        >
          {{ typeof option === 'object' ? option.label : option }}
        </div>
      </div>
    </Transition>
  </div>
</template>

<style scoped>
.custom-select {
  position: relative;
  width: 100%;
  user-select: none;
}

.select-box {
  background: rgba(108, 108, 108, 0.15);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 4px;
  padding: 6px 10px;
  color: rgba(255, 255, 255, 0.9);
  font-size: 11px;
  cursor: pointer;
  display: flex;
  justify-content: space-between;
  align-items: center;
  transition: all 0.2s ease;
}

.custom-select.active .select-box {
  border-color: #69ffec;
  background: rgba(105, 255, 236, 0.05);
}

.selected-value {
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.arrow {
  display: flex;
  align-items: center;
  justify-content: center;
  color: rgba(255, 255, 255, 0.5);
  transition: transform 0.2s ease;
}

.arrow.open {
  transform: rotate(180deg);
  color: #69ffec;
}

.options-container {
  position: absolute;
  top: calc(100% + 4px);
  left: 0;
  width: 100%;
  background: #1e1e24;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 6px;
  max-height: 150px;
  overflow-y: auto;
  z-index: 1000;
  box-shadow: 0 10px 25px rgba(0, 0, 0, 0.5);
  padding: 4px;
}

.option {
  padding: 8px 10px;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.7);
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.15s ease;
}

.option:hover {
  background: rgba(255, 255, 255, 0.05);
  color: white;
}

.option.selected {
  background: rgba(105, 255, 236, 0.15);
  color: #69ffec;
}

/* Custom Scrollbar */
.options-container::-webkit-scrollbar {
  width: 4px;
}

.options-container::-webkit-scrollbar-track {
  background: transparent;
}

.options-container::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
}

/* Transition */
.dropdown-enter-active,
.dropdown-leave-active {
  transition: all 0.2s ease;
}

.dropdown-enter-from,
.dropdown-leave-to {
  opacity: 0;
  transform: translateY(-10px);
}
</style>
