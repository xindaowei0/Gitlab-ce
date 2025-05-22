import Vue from 'vue';
import { getSystemColorScheme } from '~/lib/utils/css_utils';
import ObservabilityApp from './components/app.vue';

const COLOR_MODES = {
  1: 'light',
  2: 'dark',
  3: 'system',
};

const mapSystemColorScheme = (scheme) => {
  return scheme === 'gl-dark' ? 'dark' : 'light';
};

export default () => {
  const el = document.getElementById('js-observability');
  if (!el) return null;
  const { dataset } = el;

  const authTokens = {};
  for (const key in dataset) {
    if (key.startsWith('authTokens')) {
      const newKey = key.replace(/^authTokens/, '');
      const formattedKey = newKey.charAt(0).toLowerCase() + newKey.slice(1);
      authTokens[formattedKey] = dataset[key];
    }
  }

  const selectedColorMode = COLOR_MODES[dataset.colorMode] || 'light';
  const colorMode =
    selectedColorMode === 'system'
      ? mapSystemColorScheme(getSystemColorScheme())
      : selectedColorMode;

  return new Vue({
    el,
    render(h) {
      return h(ObservabilityApp, {
        props: {
          o11yUrl: dataset.o11yUrl,
          path: dataset.path,
          authTokens,
          title: dataset.title,
          colorMode,
        },
      });
    },
  });
};
