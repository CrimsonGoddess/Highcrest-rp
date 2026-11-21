<script setup>
import { useMenuData } from '@/stores/data'
import { storeToRefs } from 'pinia'

const menuData = useMenuData()
const { theme, locales, settings, selectedSequence, sequences } = storeToRefs(menuData)
</script>

<template>
  <div class="settings-wrapper" @click.self="menuData.toggleSettings()">
    <div class="settings-box">
      <div class="title-wrapper">
        <div class="title">{{ locales.menu_title }}</div>
        <div class="subtitle">{{ locales.settings_subtitle }}</div>
      </div>

      <div class="setting-wrapper">
        <div class="setting-title">
          <div class="text">{{ locales.settings_theme }}</div>
        </div>

        <div class="content">
          <div
            class="theme-box"
            :class="{ active: theme === 'minified' }"
            @click="menuData.setTheme('minified')"
          >
            <div class="setting-title-wrapper">
              <div class="setting-subtitle">{{ locales.theme }}</div>
              <div class="setting-value">{{ locales.minified }}</div>

              <div class="icon"></div>
            </div>
          </div>

          <div
            class="theme-box"
            :class="{ active: theme === 'extended' }"
            @click="menuData.setTheme('extended')"
          >
            <div class="setting-title-wrapper">
              <div class="setting-subtitle">{{ locales.theme }}</div>
              <div class="setting-value">{{ locales.extended }}</div>

              <div class="icon"></div>
            </div>
          </div>
        </div>
      </div>

      <div class="setting-wrapper">
        <div class="setting-title">
          <div class="text">{{ locales.settings_options }}</div>
        </div>

        <div class="content">
          <div class="option-box">
            <div class="setting-title-wrapper">
              <div class="setting-subtitle">{{ locales.using }}</div>
              <div class="setting-value">{{ locales.close_on_use }}</div>
            </div>

            <div
              :class="settings.closeOnPlay ? 'input-box' : 'input-box deactive'"
              @click="menuData.setSetting('closeOnPlay', !settings.closeOnPlay)"
            >
              <div class="toggle"></div>
            </div>
          </div>

          <div class="option-box">
            <div class="setting-title-wrapper">
              <div class="setting-subtitle">{{ locales.request }}</div>
              <div class="setting-value">{{ locales.enable_request }}</div>
            </div>

            <div
              :class="settings.enableRequests ? 'input-box' : 'input-box deactive'"
              @click="menuData.setSetting('enableRequests', !settings.enableRequests)"
            >
              <div class="toggle"></div>
            </div>
          </div>
        </div>
      </div>

      <div class="setting-wrapper">
        <div class="setting-title">
          <div class="text">{{ locales.setting_sequences }}</div>

          <div class="inputs-wrapper">
            <input
              type="text"
              name="sequence-name"
              id="sequence-name"
              @input="menuData.setSequenceName($event.target.value)"
              :value="sequences[selectedSequence].name"
            />

            <select name="sequences" id="sequences" v-model="selectedSequence">
              <option v-for="seq in sequences" :key="seq.id" :value="seq.id">
                {{ seq.name }}
              </option>
            </select>
          </div>
        </div>

        <div class="content">
          <template v-if="sequences[selectedSequence]">
            <template v-for="(emote, i) in sequences[selectedSequence].emotes" :key="emote.name">
              <div class="seq-box">
                <div class="icon">{{ i + 1 }}</div>
                <div class="seq-title-wrapper">
                  <div class="seq-subtitle">{{ locales.emote_name }}</div>
                  <div class="seq-title">{{ emote.label }}</div>
                </div>
                <input
                  v-model="emote.time"
                  @input="menuData.setSequenceTime(selectedSequence, emote.name, emote.time)"
                />
              </div>
            </template>

            <div class="seq-box empty" @click="menuData.startSelection(selectedSequence)">
              <div class="plus">
                <svg
                  width="17"
                  height="17"
                  viewBox="0 0 17 17"
                  fill="none"
                  xmlns="http://www.w3.org/2000/svg"
                >
                  <path
                    d="M15.7297 7.80469H9.72974V1.80469C9.72974 1.53947 9.62438 1.28512 9.43684 1.09758C9.24931 0.910045 8.99495 0.804688 8.72974 0.804688C8.46452 0.804688 8.21017 0.910045 8.02263 1.09758C7.83509 1.28512 7.72974 1.53947 7.72974 1.80469V7.80469H1.72974C1.46452 7.80469 1.21017 7.91004 1.02263 8.09758C0.835093 8.28512 0.729736 8.53947 0.729736 8.80469C0.729736 9.0699 0.835093 9.32426 1.02263 9.51179C1.21017 9.69933 1.46452 9.80469 1.72974 9.80469H7.72974V15.8047C7.72974 16.0699 7.83509 16.3243 8.02263 16.5118C8.21017 16.6993 8.46452 16.8047 8.72974 16.8047C8.99495 16.8047 9.24931 16.6993 9.43684 16.5118C9.62438 16.3243 9.72974 16.0699 9.72974 15.8047V9.80469H15.7297C15.995 9.80469 16.2493 9.69933 16.4368 9.51179C16.6244 9.32426 16.7297 9.0699 16.7297 8.80469C16.7297 8.53947 16.6244 8.28512 16.4368 8.09758C16.2493 7.91004 15.995 7.80469 15.7297 7.80469Z"
                    fill="white"
                    fill-opacity="0.3"
                  />
                </svg>
              </div>
            </div>
          </template>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.settings-wrapper {
  position: absolute;
  left: 0;
  top: 0;
  width: 100vw;
  height: 100vh;
  z-index: 999;
  background: rgba(0, 0, 0, 0.75);
  display: flex;
  justify-content: center;
  align-items: center;
  overflow: hidden;
}

.settings-box {
  width: 25vw;
  height: fit-content;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1.7rem;
  position: relative;
  overflow: hidden;
  background: radial-gradient(100% 671.12% at 100% 0%, #0d202a 0%, #0b0b0d 48.35%, #060e12 100%)
    /* warning: gradient uses a rotation that is not supported by CSS and may not behave as expected */;
  outline: 5px solid rgba(16, 16, 16, 0.3);
  border-radius: 15px;
  padding: 2rem;
}

.title-wrapper {
  text-align: center;
}

.title {
  font-family: 'Montserrat';
  font-weight: 700;
  font-size: 1.625rem;
  line-height: 100%;
  color: #ffffff;
}

.subtitle {
  font-family: 'Poppins';
  font-size: 1rem;
  line-height: 100%;
  letter-spacing: 0.68em;
  color: rgba(255, 255, 255, 0.55);
}

.setting-wrapper {
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.8rem;
}

.setting-title {
  background: rgba(0, 0, 0, 0.25);
  border-radius: 5px;
  width: 100%;
  padding: 0.7rem;
  color: #fff;
  font-family: 'Poppins';
  font-size: 0.8rem;
  display: flex;
  justify-content: space-between;
}

.content {
  width: 100%;
  display: flex;
  gap: 0.6rem;
  flex-wrap: wrap;
}

.theme-box,
.option-box {
  width: calc(50% - 0.3rem);
  background: rgba(255, 255, 255, 0.05);
  border-radius: 5px;
  padding: 0.7rem;
  cursor: pointer;
  opacity: 0.5;
  position: relative;
}

.theme-box.active {
  opacity: 1;
}

.theme-box.active .icon {
  background: #34abde;
}

.theme-box .icon {
  position: absolute;
  right: 0.5rem;
  top: 0.5rem;
  width: 0.5rem;
  height: 0.5rem;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.05);
}

.option-box {
  opacity: 1;
  display: flex;
  justify-content: space-between;
  background: rgba(255, 255, 255, 0.03);
}

.setting-subtitle {
  font-family: 'Poppins';
  font-size: 0.8rem;
  color: #ffffff;
  opacity: 0.5;
}

.setting-value {
  font-family: 'Poppins';
  font-size: 0.9rem;
  color: #ffffff;
  font-weight: 500;
}

.input-box {
  width: 1.2rem;
  height: 100%;
  background: radial-gradient(
    67.5% 67.5% at 50% 50%,
    rgba(52, 171, 222, 0.12) 0%,
    rgba(28, 92, 120, 0.12) 100%
  );
  border-radius: 5px;
  position: relative;
}

.toggle {
  background: radial-gradient(67.5% 67.5% at 50% 50%, #34abde 0%, #1c5c78 100%);
  border-radius: 5px;
  width: 0.9rem;
  height: 0.9rem;
  position: absolute;
  left: 50%;
  top: 0.1rem;
  transform: translateX(-50%);
  transition: all 0.2s ease-in-out;
}

.input-box.deactive {
  background: radial-gradient(
    67.5% 67.5% at 50% 50%,
    rgba(255, 48, 58, 0.12) 0%,
    rgba(255, 48, 58, 0.12) 100%
  );
}

.input-box.deactive .toggle {
  background: radial-gradient(67.5% 67.5% at 50% 50%, #ff303a 0%, #b3242d 100%);
  top: auto;
  bottom: 0.1rem;
}

input,
select {
  background: radial-gradient(
    132.5% 132.5% at 50% 50%,
    rgba(255, 255, 255, 0.06) 0%,
    rgba(44, 44, 44, 0.03) 100%
  );
  border: 1px solid rgba(255, 255, 255, 0.06);
  border-radius: 4px;
  width: 50%;
  font-size: 0.7rem;
  color: #ffffff;
  padding: 0.2rem;
  outline: none;
}

.inputs-wrapper {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  width: 60%;
}

.seq-box {
  background: rgba(255, 255, 255, 0.03);
  border-radius: 5px;
  width: calc(50% - 0.3rem);
  overflow: hidden;
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding-right: 0.5rem;
  height: 4rem;
}

.seq-box .icon {
  background: #34abde;
  border-radius: 5px 0px 0px 5px;
  width: 15%;
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
  font-family: 'Poppins';
  font-weight: 600;
  font-size: 0.9rem;
  color: #000000;
}

.seq-title {
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.9rem;
  color: #ffffff;
}

.seq-subtitle {
  font-family: 'Poppins';
  font-size: 0.7rem;
  color: #ffffff;
  opacity: 0.5;
}

.seq-title-wrapper {
  flex: 1;
}

.seq-box input {
  width: 15%;
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.03);
  border-radius: 4px;
  height: calc(100% - 1rem);
  font-family: 'Poppins';
  font-weight: 500;
  font-size: 0.9rem;
  text-align: center;
  color: #ffffff;
}

.seq-box.empty {
  justify-content: center;
  cursor: pointer;
}

.seq-box .plus {
  width: 1.5rem;
  height: 1.5rem;
}

.seq-box .plus svg {
  width: 100%;
  height: 100%;
}
</style>
