import { defineStore } from 'pinia'

export const useDataStore = defineStore('dataStore', {
  state: () => ({
    uiOpen: false,
    isRequested: false,
    citizenDatabase: [],
    manualRegister: false,
  }),
  actions: {
    setUiOpen(value) {
      this.uiOpen = value
    },
    setCitizenDatabase(value) {
      this.citizenDatabase = value
    },
    setIsRequested(value) {
      this.isRequested = value
    },
    setManualRegister(value) {
      this.manualRegister = value
    },
  },
  getters: {
    getUiOpen: (state) => state.uiOpen,
    getCitizenDatabase: (state) => state.citizenDatabase,
    getIsRequested: (state) => state.isRequested,
    getManualRegister: (state) => state.manualRegister,
  },
})
