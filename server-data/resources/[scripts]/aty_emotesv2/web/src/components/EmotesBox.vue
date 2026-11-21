<script setup>
import EmoteItem from './EmoteItem.vue'
import { onMounted, ref, watch } from 'vue'

import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'
import { fetchNui } from '@/utils'

const menuData = useMenuData()
const { locales, selectedCategory, emotes, favEmotes, sequences, theme, selectedSequence } =
  storeToRefs(menuData)

const searchText = ref('')

watch(selectedCategory, () => {
  searchText.value = ''

  setTimeout(() => {
    startHandler()
  }, 100)
})

const doesInclude = (name, search) => {
  if (!search) return true
  return name.toLowerCase().includes(search.toLowerCase())
}

const getSelectedEmotes = () => {
  if (selectedCategory.value === 'All' || selectedCategory.value === 'all') {
    return Object.values(emotes.value).filter((emote) => doesInclude(emote.name, searchText.value))
  } else if (selectedCategory.value === 'Favorites' || selectedCategory.value === 'favorites') {
    return favEmotes.value.filter((emote) => doesInclude(emote.name, searchText.value))
  } else if (selectedCategory.value === 'Sequences' || selectedCategory.value === 'sequences') {
    return sequences.value.filter((emote) => doesInclude(emote.name, searchText.value))
  } else {
    let emotess = []

    Object.values(emotes.value).forEach((emote) => {
      if (emote.category === selectedCategory.value) {
        emotess.push(emote)
      }
    })

    return emotess.filter((emote) => doesInclude(emote.name, searchText.value))
  }
}

function startHandler() {
  let emoteElements = document.querySelectorAll('.emotess .emote')
  let clicked = false

  emoteElements.forEach((emote) => {
    emote.addEventListener('mousedown', () => {
      clicked = true
      emote.classList.add('clicked')
    })

    emote.addEventListener('mouseleave', () => {
      emote.classList.remove('clicked')
    })
  })

  window.addEventListener('mousemove', (event) => {
    if (clicked) {
      if (!document.querySelector('.emote.copy')) {
        let original = document.querySelector('.emote.clicked')
        if (!original) return
        let copy = original.cloneNode(true)
        copy.classList.remove('clicked')
        copy.classList.add('copy')
        copy.style.position = 'absolute'
        copy.style.transform = 'translate(-50%, -50%)'
        copy.style.pointerEvents = 'none'
        copy.style.zIndex = '1000'
        document.body.appendChild(copy)
      } else {
        let copy = document.querySelector('.emote.copy')
        copy.style.left = event.clientX + 'px'
        copy.style.top = event.clientY + 'px'
      }
    }
  })

  window.addEventListener('mouseup', (event) => {
    clicked = false
    let copy = document.querySelector('.emote.copy')
    let quickEmotes = document.querySelector('.quick-emotes-wrapper')

    if (copy && quickEmotes) {
      let mouseX = event.clientX
      let mouseY = event.clientY
      let quickRect = quickEmotes.getBoundingClientRect()

      if (
        mouseX >= quickRect.left &&
        mouseX <= quickRect.right &&
        mouseY >= quickRect.top &&
        mouseY <= quickRect.bottom
      ) {
        let name = copy.dataset.name // 🔑 dataset.name üzerinden
        if (name) {
          let emote = emotes.value.find((e) => e.name === name)
          if (emote) {
            menuData.addSavedEmote(emote)
          }
        }
      }
    }

    if (copy) copy.remove()

    let emote = document.querySelector('.emote.clicked')
    if (emote) {
      emote.classList.remove('clicked')
    }
  })
}

onMounted(() => {
  startHandler()

  // quick emotes scroll
  let quickEmotes = document.querySelector('.quick-emotes-wrapper')
  if (!quickEmotes) return

  let isDown = false
  let startX
  let scrollLeft

  quickEmotes.addEventListener('mousedown', (e) => {
    isDown = true
    quickEmotes.classList.add('active')
    startX = e.pageX - quickEmotes.offsetLeft
    scrollLeft = quickEmotes.scrollLeft
  })

  quickEmotes.addEventListener('mouseleave', () => {
    isDown = false
    quickEmotes.classList.remove('active')
  })

  quickEmotes.addEventListener('mouseup', () => {
    isDown = false
    quickEmotes.classList.remove('active')
  })

  quickEmotes.addEventListener('mousemove', (e) => {
    if (!isDown) return
    e.preventDefault()
    const x = e.pageX - quickEmotes.offsetLeft
    const walk = x - startX
    quickEmotes.scrollLeft = scrollLeft - walk
  })
})
</script>

<template>
  <div class="emotes" :class="theme">
    <div class="section-title">
      <div class="icon-wrapper">
        <img :src="`./${selectedCategory.toLowerCase()}.svg`" alt="" />
      </div>

      <div class="title-wrapper">
        <div class="title">{{ locales[selectedCategory] }}</div>
        <div class="subtitle">{{ locales.emotes_desc }}</div>
      </div>

      <div class="search-box">
        <input type="text" :placeholder="locales.search_emotes" v-model="searchText" />
        <div class="icon">
          <svg
            width="11"
            height="12"
            viewBox="0 0 11 12"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              fill-rule="evenodd"
              clip-rule="evenodd"
              d="M8.70124 10.235C8.68909 10.0942 8.7077 9.95257 8.75579 9.81977C8.80388 9.68697 8.88028 9.56622 8.97971 9.46591C9.07913 9.36559 9.19919 9.28812 9.33156 9.23885C9.46393 9.18958 9.60543 9.16971 9.74625 9.18061C9.8502 9.18941 9.97395 9.22681 10.0999 9.26531L10.1362 9.27631L10.1692 9.28621C10.2853 9.32086 10.4002 9.35551 10.4882 9.40281C10.6075 9.46779 10.7121 9.55682 10.7952 9.66427C10.8784 9.77173 10.9384 9.89526 10.9714 10.0271C11.0043 10.1589 11.0096 10.2961 10.9868 10.4301C10.9641 10.564 10.9138 10.6918 10.8391 10.8053C10.7841 10.8884 10.6989 10.9742 10.6136 11.0605L10.5889 11.0847L10.5647 11.1095C10.4789 11.1958 10.3942 11.2816 10.3117 11.3372C10.1992 11.4124 10.0721 11.4631 9.93879 11.486C9.80545 11.5089 9.66877 11.5035 9.53765 11.4701C9.40652 11.4368 9.28388 11.3762 9.17769 11.2924C9.07149 11.2086 8.98412 11.1033 8.92124 10.9835C8.87271 10.8801 8.83403 10.7724 8.80574 10.6618L8.79584 10.6288L8.78484 10.5919C8.74634 10.4643 8.70949 10.3395 8.70069 10.2355"
              fill="white"
              fill-opacity="0.2"
            />
            <path
              d="M9.97046 5.52862C9.97046 8.30614 7.73855 10.5573 4.98523 10.5573C2.23191 10.5573 0 8.30559 0 5.52862C0 2.75165 2.23191 0.499939 4.98523 0.499939C7.73855 0.499939 9.97046 2.7511 9.97046 5.52862Z"
              fill="white"
              fill-opacity="0.2"
            />
          </svg>
        </div>
      </div>
    </div>

    <div class="emotes-wrapper emotess">
      <template
        v-for="emote in getSelectedEmotes()"
        :key="emote.name"
        v-if="selectedCategory !== 'Sequences'"
      >
        <EmoteItem :emote="emote" />
      </template>

      <template v-else v-for="emote in getSelectedEmotes()" :key="emote.id">
        <div
          v-if="emote.id !== 0"
          class="emote"
          :data-name="emote.name"
          @click.self="fetchNui('playSequence', sequences[selectedSequence]), menuData.closeMenu()"
          :class="theme"
        >
          <div class="emote-text-wrapper">
            <div class="emote-text">
              <div class="title">{{ locales.sequence_name }}</div>
              <div class="value">{{ sequences[selectedSequence].name }}</div>
            </div>
          </div>

          <div class="buttons-wrapper">
            <div class="btn" @click="menuData.removeSequence(selectedSequence)">
              <svg
                width="4"
                height="6"
                viewBox="0 0 4 6"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  d="M4 0.333333H3L2.71429 0H1.28571L1 0.333333H0V1H4M0.285714 5.33333C0.285714 5.51014 0.345918 5.67971 0.453082 5.80474C0.560245 5.92976 0.705591 6 0.857143 6H3.14286C3.29441 6 3.43975 5.92976 3.54692 5.80474C3.65408 5.67971 3.71429 5.51014 3.71429 5.33333V1.33333H0.285714V5.33333Z"
                  fill="white"
                  fill-opacity="0.2"
                />
              </svg>
            </div>
          </div>
        </div>
      </template>
    </div>
  </div>
</template>

<style scoped>
.emote {
  width: calc(100% / 5 - 0.4rem);
  height: 5.4375rem;
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.03) 0%,
    rgba(255, 255, 255, 0.027) 100%
  );
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 5px;
  padding: 0.7rem;
  display: inline-flex;
  justify-content: space-between;
  align-items: center;
  margin-right: 0.5rem;
  margin-bottom: 0.5rem;
  cursor: pointer;
  flex-shrink: 0;
}

.emote .title {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.7rem;
  color: rgba(255, 255, 255, 0.6);
  line-height: 120%;
}

.emote .value {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.8rem;
  color: #ffffff;
  line-height: 120%;
}

.emote.minified {
  width: calc(100% / 3 - 0.4rem);
  padding: 0.6rem;
}

.emote:hover {
  background: rgba(255, 255, 255, 0.05);
}

.emote.minified:nth-child(3n) {
  margin-right: 0;
}

.emote.extended:nth-child(5n) {
  margin-right: 0;
}

.emote.minified .title {
  font-size: 0.6rem;
}

.emote.minified .value {
  font-size: 0.7rem;
}

.emote-text-wrapper {
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  height: 100%;
  pointer-events: none;
}

.section-title {
  display: flex;
  align-items: center;
  gap: 1rem;
  margin-bottom: 1rem;
}

.icon-wrapper {
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.05) 0%,
    rgba(255, 255, 255, 0.045) 100%
  );
  outline: 3px solid rgba(255, 255, 255, 0.02);
  border-radius: 5px;
  width: 2rem;
  height: 2rem;
  display: flex;
  align-items: center;
  justify-content: center;
}

.title-wrapper {
  flex: 1;
}

.title {
  font-family: 'Montserrat';
  font-weight: 500;
  font-size: 1rem;
  line-height: 100%;
  color: #ffffff;
}

.subtitle {
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.6);
}

.icon-wrapper img {
  width: 1rem;
  height: 1rem;
  object-fit: contain;
}

.emotes-wrapper {
  width: 100%;
  height: calc(5.4375rem * 2 + 0.5rem);
  overflow: scroll;
}

.minified .emotes-wrapper {
  height: calc(5.4375rem * 4 + 2rem);
}

.emotes-wrapper::-webkit-scrollbar {
  width: 0;
  height: 0;
}

.search-box {
  width: 25%;
  height: 2rem;
  background: radial-gradient(
    50% 50% at 50% 50%,
    rgba(255, 255, 255, 0.03) 0%,
    rgba(255, 255, 255, 0.027) 100%
  );
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 5px;
  position: relative;
}

.minified .search-box {
  width: 40%;
}

.search-box input {
  width: 100%;
  height: 100%;
  background: transparent;
  border: none;
  outline: none;
  padding: 0 2rem 0 0.5rem;
  font-family: 'Poppins';
  font-weight: 300;
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.6);
}

.search-box .icon {
  position: absolute;
  top: 50%;
  right: 0.5rem;
  transform: translateY(-50%);
  display: flex;
  align-items: center;
  justify-content: center;
}

.emote.copy {
  width: 10rem;
}
.buttons-wrapper {
  width: 1rem;
  height: 100%;
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}

.btn {
  width: 1rem;
  height: 1rem;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 0.1rem;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.btn:hover {
  background: rgba(255, 255, 255, 0.1);
}

.btn svg {
  width: 50%;
  height: 50%;
  object-fit: contain;
}
</style>
