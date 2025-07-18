import Vue from 'vue';
import UnarchiveSettings from '~/groups_projects/unarchive/components/unarchive_settings.vue';

export default function initUnarchiveSettings() {
  const el = document.getElementById('js-unarchive-settings');
  if (!el) return null;

  return new Vue({
    el,
    name: 'UnarchiveSettingsRoot',
    render(createElement) {
      return createElement(UnarchiveSettings, { props: el.dataset });
    },
  });
}
