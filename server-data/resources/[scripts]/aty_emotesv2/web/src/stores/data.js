import { fetchNui } from '@/utils'
import { defineStore } from 'pinia'

localStorage.removeItem('sequences') // For testing purposes, remove this line later

export const useMenuData = defineStore('menuData', {
  state: () => {
    return {
      open: false,
      settingsOpen: false,
      selectedCategory: 'All',
      theme: localStorage.getItem('theme') || 'minified',
      favEmotes: JSON.parse(localStorage.getItem('favEmotes')) || [],
      savedEmotes: JSON.parse(localStorage.getItem('savedEmotes')) || [],
      selecting: false,
      selectedSequence: 0,
      request: {},
      sequences: JSON.parse(localStorage.getItem('sequences')) || [
        {
          id: 0,
          name: 'Add Sequence',
          emotes: []
        }
      ],
      settings: JSON.parse(localStorage.getItem('settings')) || {
        closeOnPlay: true,
        enableRequests: true
      },
      locales: {},
      emotes: [],
      categories: ['Favorites', 'All', 'Sequences']
    }
  },

  actions: {
    toggleMenu(val) {
      this.open = val
    },

    setLocales(locales) {
      this.locales = locales
    },

    closeMenu() {
      this.open = false
      this.settingsOpen = false
      fetchNui('closeMenu')
    },

    setTheme(theme) {
      this.theme = theme
      localStorage.setItem('theme', theme)
    },

    setEmotes(emotes) {
      this.emotes = emotes

      emotes.forEach((emote) => {
        if (!this.categories.includes(emote.category)) {
          this.categories.push(emote.category)
        }
      })

      this.categories.sort()
    },

    setCategory(category) {
      this.selectedCategory = category
    },

    toggleFav(emote) {
      const index = this.favEmotes.findIndex((e) => e.name == emote.name)
      if (index >= 0) {
        this.favEmotes.splice(index, 1)
      } else {
        this.favEmotes.push(emote)
      }
      localStorage.setItem('favEmotes', JSON.stringify(this.favEmotes))

      if (this.selectedCategory == 'Favorites') {
        if (this.favEmotes.length == 0) {
          this.selectedCategory = 'All'
        }
      }
    },

    addSavedEmote(emote) {
      const index = this.savedEmotes.findIndex((e) => e.name == emote.name)
      if (index < 0) {
        this.savedEmotes.push(emote)
      }
      localStorage.setItem('savedEmotes', JSON.stringify(this.savedEmotes))
    },

    removeSavedEmote(emote) {
      const index = this.savedEmotes.findIndex((e) => e.name == emote.name)
      if (index >= 0) {
        this.savedEmotes.splice(index, 1)
      }
      localStorage.setItem('savedEmotes', JSON.stringify(this.savedEmotes))
    },

    playEmote(emote) {
      fetchNui('playEmote', emote)

      if (this.settings.closeOnPlay) {
        fetchNui('closeMenu')
        this.open = false
      }
    },

    toggleSettings() {
      this.settingsOpen = !this.settingsOpen
    },

    setSetting(key, value) {
      this.settings[key] = value
      localStorage.setItem('settings', JSON.stringify(this.settings))

      if (key === 'enableRequests') {
        fetchNui('setRequestEnabled', value)
      }
    },

    addToSequence(emote) {
      if (this.selectedSequence === 0) return

      const sequence = this.sequences.find((s) => s.id === this.selectedSequence)
      if (!sequence) return

      if (sequence.emotes.length >= 5) {
        console.log('Max emotes in sequence reached')
        return
      }

      if (sequence.emotes.find((e) => e.name === emote.name)) {
        console.log('Emote already in sequence')
        return
      }

      emote.time = 1
      sequence.emotes.push(emote)
      this.selecting = false
      localStorage.setItem('sequences', JSON.stringify(this.sequences))
    },

    setSequenceName(name) {
      const sequence = this.sequences.find((s) => s.id === this.selectedSequence)

      if (sequence) {
        if (sequence.id === 0) return

        sequence.name = name
        localStorage.setItem('sequences', JSON.stringify(this.sequences))
      }
    },

    setSequenceTime(sequenceId, emoteName, time) {
      const sequence = this.sequences.find((s) => s.id === sequenceId)

      if (!time || time < 1) time = 1
      if (time > 10) time = 10

      if (sequence) {
        const emote = sequence.emotes.find((e) => e.name === emoteName)
        if (emote) {
          emote.time = time
          localStorage.setItem('sequences', JSON.stringify(this.sequences))
        }
      }
    },

    playQuickEmote(index) {
      if (index < 1 || index > 12) return

      const quickEmote = this.savedEmotes[index - 1]
      if (quickEmote) {
        fetchNui('playEmote', { name: quickEmote.name, category: quickEmote.category })
      }
    },

    startSelection(sequenceId) {
      if (sequenceId === 0) {
        const newId =
          this.sequences.length > 0 ? Math.max(...this.sequences.map((s) => s.id)) + 1 : 1
        this.sequences.push({
          id: newId,
          name: 'New Sequence',
          emotes: []
        })
        this.selectedSequence = newId
      }

      this.selecting = true
    },

    removeSequence(sequenceId) {
      this.sequences.forEach((element) => {
        if (element.id === sequenceId) {
          this.sequences.splice(this.sequences.indexOf(element), 1)
        }
      })

      this.selectedSequence = 0
      localStorage.setItem('sequences', JSON.stringify(this.sequences))

      if (this.sequences.length === 1) {
        this.selectedCategory = 'All'
      }
    },

    setRequest(request) {
      this.request = request
    },

    playQuickEmote(index) {
      if (index < 1 || index > 12) return

      const quickEmote = this.savedEmotes[index - 1]
      if (quickEmote) {
        fetchNui('playEmote', { name: quickEmote.name, category: quickEmote.category })
      }
    }
  }
})
