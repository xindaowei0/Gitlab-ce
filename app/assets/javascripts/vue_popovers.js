import Vue from 'vue';
import { convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';
import HelpPopover from '~/vue_shared/components/help_popover.vue';

const mountVuePopover = (el) => {
  let props = {};

  try {
    props = {
      ...convertObjectPropsToCamelCase(JSON.parse(el.dataset.appData)),
    };
  } catch {
    props = {};
  }

  return new Vue({
    el,
    render(createElement) {
      return createElement(HelpPopover, {
        props,
      });
    },
  });
};

export default () => [...document.querySelectorAll('.js-vue-popover')].map(mountVuePopover);
