<script setup>
import { ref, onMounted } from 'vue'
import { useDataStore } from '@/stores/data'
import CustomSelect from '@/components/CustomSelect.vue'

const dataStore = useDataStore()
const emit = defineEmits(['setUser', 'back'])

const props = defineProps({
  targetId: {
    type: String,
    required: true,
  },
  editMode: {
    type: Boolean,
    default: false,
  },
  initialData: {
    type: Object,
    default: () => ({}),
  },
})

const formData = ref({
  firstname: '',
  lastname: '',
  dateOfBirth: '',
  gender: 'Male',
  nationality: '',
})

let isSaving = ref(false)

onMounted(() => {
  if (props.editMode && props.initialData) {
    formData.value.firstname = props.initialData.firstname || ''
    formData.value.lastname = props.initialData.lastname || ''
    formData.value.dateOfBirth = props.initialData.dateOfBirth || ''
    formData.value.gender = props.initialData.gender || 'Male'
    formData.value.nationality = props.initialData.nationality || ''
  }
})

async function saveCitizen() {
  if (!formData.value.firstname || !formData.value.lastname) return

  isSaving.value = true

  const payload = {
    citizenid: props.targetId,
    name: formData.value.firstname,
    surname: formData.value.lastname,
    birthdate: formData.value.dateOfBirth,
    gender: formData.value.gender,
    nationality: formData.value.nationality,
    photo: '', 
  }

  const endpoint = props.editMode 
    ? 'https://aty_fingerprint/editFingerprintRecord' 
    : 'https://aty_fingerprint/addFingerprintRecord'

  const response = await fetch(endpoint, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
  })

  let data = await response.json()
  
  if (data && data.citizenDb) {
    dataStore.setCitizenDatabase(data.citizenDb)
    // find the updated user to show
    const updatedUser = data.citizenDb.find(u => u.id === props.targetId)
    if (updatedUser) {
      emit('setUser', updatedUser)
    } else {
      emit('back')
    }
  }

  isSaving.value = false
}
</script>

<template>
  <div class="page">
    <div class="page-title-wrapper">
      <div class="page-title">{{ editMode ? 'Edit Citizen' : 'Register Citizen' }}</div>
      <div class="page-subtitle">{{ editMode ? 'Update existing citizen records' : 'Enter missing citizen details to register' }}</div>
    </div>

    <div class="form-wrapper">
      <div class="input-group">
        <label>First Name</label>
        <input type="text" v-model="formData.firstname" placeholder="John" />
      </div>

      <div class="input-group">
        <label>Last Name</label>
        <input type="text" v-model="formData.lastname" placeholder="Doe" />
      </div>

      <div class="input-group">
        <label>Date of Birth</label>
        <input type="text" v-model="formData.dateOfBirth" placeholder="01/01/1990" />
      </div>

      <div class="input-group">
        <label>Gender</label>
        <CustomSelect v-model="formData.gender" :options="['Male', 'Female']" />
      </div>

      <div class="input-group">
        <label>Nationality</label>
        <input type="text" v-model="formData.nationality" placeholder="American" />
      </div>
    </div>

    <div class="actions">
      <button class="btn cancel-btn" @click="emit('back')">Cancel</button>
      <button class="btn save-btn" @click="saveCitizen" :disabled="isSaving || !formData.firstname || !formData.lastname">
        {{ isSaving ? 'Saving...' : 'Save' }}
      </button>
    </div>
  </div>
</template>

<style scoped>
.page {
  display: flex;
  flex-direction: column;
  gap: 10px;
  height: 100%;
}

.form-wrapper {
  display: flex;
  flex-direction: column;
  gap: 8px;
  flex: 1;
  overflow-y: auto;
  padding-right: 4px;
}

.input-group {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.input-group label {
  font-weight: 500;
  font-size: 10px;
  color: rgba(255, 255, 255, 0.5);
}

.input-group input {
  background: rgba(108, 108, 108, 0.15);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 4px;
  padding: 6px 8px;
  color: rgba(255, 255, 255, 0.9);
  font-size: 11px;
  outline: none;
  transition: border-color 0.2s;
}

.input-group input:focus {
  border-color: #69ffec;
}

.actions {
  display: flex;
  gap: 8px;
  margin-top: auto;
}

.btn {
  flex: 1;
  padding: 8px 0;
  border: none;
  border-radius: 4px;
  font-size: 11px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}

.cancel-btn {
  background: rgba(255, 255, 255, 0.1);
  color: white;
}

.cancel-btn:hover {
  background: rgba(255, 255, 255, 0.2);
}

.save-btn {
  background: rgba(105, 255, 236, 0.2);
  color: #69ffec;
}

.save-btn:hover:not(:disabled) {
  background: rgba(105, 255, 236, 0.3);
}

.save-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}
</style>
