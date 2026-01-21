import { GlButton } from '@gitlab/ui';
import { nextTick } from 'vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import WikiSidebarToggle from '~/wikis/components/wiki_sidebar_toggle.vue';
import { createMockDirective, getBinding } from 'helpers/vue_mock_directive';

describe('WikiSidebarToggle', () => {
  let wrapper;

  const createComponent = (props = { action: 'open' }) => {
    window.gl = {
      wiki: {
        expandSidebar: jest.fn(),
        collapseSidebar: jest.fn(),
      },
    };

    wrapper = shallowMountExtended(WikiSidebarToggle, {
      propsData: props,
      directives: {
        GlTooltip: createMockDirective('gl-tooltip'),
      },
    });
  };

  const getGlButton = () => wrapper.getComponent(GlButton);

  describe.each`
    action     | icon                        | handler              | title
    ${'open'}  | ${'list-bulleted'}          | ${'expandSidebar'}   | ${'Open sidebar'}
    ${'close'} | ${'chevron-double-lg-left'} | ${'collapseSidebar'} | ${'Close sidebar'}
  `('when action=$action', ({ action, icon, handler, title }) => {
    beforeEach(() => {
      createComponent({ action });
    });

    it('shows the correct icon', () => {
      expect(getGlButton().props('icon')).toBe(icon);
    });

    it('calls the correct handler', async () => {
      getGlButton().vm.$emit('click');
      await nextTick();

      expect(window.gl.wiki[handler]).toHaveBeenCalled();
    });

    it('has the correct title', () => {
      expect(getGlButton().attributes('title')).toBe(title);
    });
  });

  it.each`
    action     | isValid
    ${'open'}  | ${true}
    ${'close'} | ${true}
    ${'foo'}   | ${false}
    ${''}      | ${false}
  `('action prop validator returns $isValid for $action', ({ action, isValid }) => {
    const validatorFunc = WikiSidebarToggle.props.action.validator;
    expect(validatorFunc(action)).toBe(isValid);
  });

  it('checks that tooltip is displayed', () => {
    createComponent();

    expect(getBinding(getGlButton().element, 'gl-tooltip')).not.toBe(undefined);
  });
});
