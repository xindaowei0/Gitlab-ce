import Vue from 'vue';
import { GlPopover } from '@gitlab/ui';

// Check if Vue.createApp exists to determine if we're using Vue 3
const isVue3 = typeof Vue.createApp === 'function';

const mountVuePopover = (el) => {
  const props = JSON.parse(el.dataset.appData);

  if (isVue3) {
    // Vue 3 implementation
    const { createApp, h } = Vue;

    const PopoverWrapper = {
      render() {
        return h(GlPopover, {
          ...props,
          attrs: props,
        });
      },
    };

    const app = createApp(PopoverWrapper);

    // Mount and remove the original element
    const mountPoint = document.createElement('div');
    el.parentNode.insertBefore(mountPoint, el);
    el.parentNode.removeChild(el);

    app.mount(mountPoint);

    return app;
  }
  // Vue 2 implementation
  return new Vue({
    el,
    render(createElement) {
      return createElement(GlPopover, {
        props,
        // "target" is a prop in the nested BPopover but is not a prop in GlPopover,
        // so we have to pass down as attrs
        attrs: props,
      });
    },
  });
};

export default () => [...document.querySelectorAll('.js-vue-popover')].map(mountVuePopover);
