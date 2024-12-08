import Vue from 'vue';
import SettingsApp from './components/settings_app.vue';

export const mountSettingsApp = () => {
  const el = document.getElementById('js-extensions-marketplace-settings-app');

  if (!el) {
    return null;
  }

  return new Vue({
    el,
    render(h) {
      return h(SettingsApp);
    },
  });
};
