import { shallowMount } from '@vue/test-utils';
import { GlTooltip } from '@gitlab/ui';
import UserTooltip from '~/vue_shared/components/user_tooltip.vue';

describe('UserTooltip', () => {
  const defaultProps = {
    target: jest.fn(),
    name: 'John Doe',
    username: 'johndoe',
  };

  const createWrapper = (props = {}) => {
    return shallowMount(UserTooltip, {
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  };

  it('renders the component', () => {
    const wrapper = createWrapper();
    expect(wrapper.exists()).toBe(true);
  });

  it('passes target prop to GlTooltip', () => {
    const mockTarget = jest.fn();
    const wrapper = createWrapper({ target: mockTarget });

    expect(wrapper.findComponent(GlTooltip).props('target')).toBe(mockTarget);
  });

  it('uses default placement when not provided', () => {
    const wrapper = createWrapper();
    expect(wrapper.findComponent(GlTooltip).props('placement')).toBe('top');
  });

  it('uses custom placement when provided', () => {
    const wrapper = createWrapper({ placement: 'bottom' });
    expect(wrapper.findComponent(GlTooltip).props('placement')).toBe('bottom');
  });

  it('renders name and username', () => {
    const wrapper = createWrapper();

    expect(wrapper.text()).toContain('John Doe');
    expect(wrapper.text()).toContain('@johndoe');
  });

  it('renders label when provided', () => {
    const wrapper = createWrapper({ label: 'Team Lead' });

    expect(wrapper.text()).toContain('Team Lead');
    expect(wrapper.find('.gl-font-bold').text()).toBe('Team Lead');
  });

  it('does not render label when not provided', () => {
    const wrapper = createWrapper();

    expect(wrapper.find('.gl-font-bold').exists()).toBe(false);
  });
});
