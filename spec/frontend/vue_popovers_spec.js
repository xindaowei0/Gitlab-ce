import { escape } from 'lodash';
import Vue from 'vue';
import { setHTMLFixture, resetHTMLFixture } from 'helpers/fixtures';
import initVuePopovers from '~/vue_popovers';

// Check if we're using Vue 3
const isVue3 = typeof Vue.createApp === 'function';
// Import nextTick appropriately for the Vue version
const nextTick = isVue3 ? Vue.nextTick : Vue.nextTick;

describe('VuePopovers', () => {
  const popovers = [
    {
      target: 'popover-1',
      title: 'Setting locked',
      content: 'This setting is disabled',
    },
    {
      target: 'popover-2',
      title: 'Test popover',
      content: 'Content about this',
    },
  ];

  beforeEach(() => {
    setHTMLFixture(
      popovers
        .map(
          (x) =>
            `<div><div class="js-vue-popover" data-app-data="${escape(
              JSON.stringify(x),
            )}"></div></div>`,
        )
        .join('\n'),
    );
  });

  afterEach(() => {
    resetHTMLFixture();
  });

  const findJsHooks = () => document.querySelectorAll('.js-vue-popover');
  const findPopovers = () => document.querySelectorAll('.gl-popover');

  const serializePopover = (popover) => ({
    target: popover.getAttribute('target'),
    title: popover.getAttribute('title'),
    content: popover.getAttribute('content'),
  });

  it('starts with only JsHooks', () => {
    expect(findJsHooks().length).toBe(popovers.length);
    expect(findPopovers().length).toBe(0);
  });

  describe('when mounted', () => {
    beforeEach(async () => {
      // Initialize Vue popovers
      initVuePopovers();

      // Wait for Vue to update the DOM
      await nextTick();
    });

    it('replaces JsHook with Popovers and triggers', () => {
      // The original js-vue-popover elements should be removed
      expect(findJsHooks().length).toBe(0);

      // And gl-popover elements should be added
      expect(findPopovers().length).toBe(popovers.length);
    });

    it('passes along props to gl-popover', () => {
      const actual = [...findPopovers()].map(serializePopover);

      // The gl-popover elements should have the same attributes as the original popovers
      expect(actual).toEqual(popovers);
    });
  });
});
