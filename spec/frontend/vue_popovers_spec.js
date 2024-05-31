import { setHTMLFixture, resetHTMLFixture } from 'helpers/fixtures';
import initVuePopovers from '~/vue_popovers';

describe('VuePopovers', () => {
  const popovers = [
    {
      icon: 'lock',
      triggerClass: '!gl-text-gray-400',
      options: {
        title: 'Setting locked',
        content: 'This setting is disabled',
      },
    },
    {
      options: {
        title: 'Test popover',
        content: 'Content about this',
      },
    },
  ];

  function htmlEncode(str = '') {
    return str.replace(/"/g, '&quot;');
  }

  beforeEach(() => {
    setHTMLFixture(
      popovers
        .map(
          (x) =>
            `<div><div class="js-vue-popover" data-app-data="${htmlEncode(
              JSON.stringify(x),
            )}"</div></div>`,
        )
        .join('\n'),
    );
  });

  afterEach(() => {
    resetHTMLFixture();
  });

  const findJsHooks = () => document.querySelectorAll('.js-vue-popover');
  const findPopovers = () => document.querySelectorAll('.gl-popover');
  const findPopoverTriggers = () => document.querySelectorAll('.gl-button');

  const serializePopoverTrigger = (trigger) => ({
    icon: trigger.querySelector('svg > use').getAttribute('href').replace('file-mock#', ''),
    triggerClass: [...trigger.classList].filter(
      (cssClass) => !['btn', 'btn-link', 'btn-md', 'gl-button', 'btn-icon'].includes(cssClass),
    ),
  });

  const serializePopover = (popover) => ({
    title: popover.querySelector('span').textContent.trim(),
    content: popover.getAttribute('content'),
  });

  it('starts with only JsHooks', () => {
    expect(findJsHooks().length).toBe(popovers.length);
    expect(findPopoverTriggers().length).toBe(0);
  });

  describe('when mounted', () => {
    beforeEach(() => {
      initVuePopovers();
    });

    it('replaces JsHook with Popovers and triggers', () => {
      expect(findJsHooks().length).toBe(0);
      expect(findPopoverTriggers().length).toBe(popovers.length);
      expect(findPopovers().length).toBe(popovers.length);
    });

    it('passes along props to gl-button', () => {
      const expectedPopoverTriggerProps = [
        {
          icon: 'lock',
          triggerClass: ['!gl-text-gray-400'],
        },
        {
          icon: 'question-o',
          triggerClass: [],
        },
      ];

      expect([...findPopoverTriggers()].map(serializePopoverTrigger)).toStrictEqual(
        expectedPopoverTriggerProps,
      );
    });

    it('passes along props to gl-popover', () => {
      const expectedPopoverProps = [
        {
          title: 'Setting locked',
          content: 'This setting is disabled',
        },
        {
          title: 'Test popover',
          content: 'Content about this',
        },
      ];

      expect([...findPopovers()].map(serializePopover)).toStrictEqual(expectedPopoverProps);
    });
  });
});
