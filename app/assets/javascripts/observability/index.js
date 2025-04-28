import Vue from 'vue';
import ObservabilityApp from './components/app.vue';

export default () => {
  const el = document.getElementById('js-observability');
  if (!el) return;

  const { dataset } = el;

  // eslint-disable-next-line no-new
  new Vue({
    el,
    render(h) {
      return h(ObservabilityApp, {
        props: {
          signozUrl: dataset.signozUrl,
          path: dataset.path,
        },
      });
    },
  });
};