import Vue from 'vue';
import ObservabilityApp from './components/app.vue';

export default () => {
  const el = document.getElementById('js-observability');
  if (!el) return;

  const { dataset } = el;

  const authTokens = {};
  for (const key in dataset) {
    if (key.startsWith('authTokens')) {
      const newKey = key.replace(/^authTokens/, '');
      const formattedKey = newKey.charAt(0).toLowerCase() + newKey.slice(1);
      authTokens[formattedKey] = dataset[key];
    }
  }

  // eslint-disable-next-line no-new
  new Vue({
    el,
    render(h) {
      return h(ObservabilityApp, {
        props: {
          signozUrl: dataset.signozUrl,
          path: dataset.path,
          authTokens,
          title: dataset.title,
        },
      });
    },
  });
};
