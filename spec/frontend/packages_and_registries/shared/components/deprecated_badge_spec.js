import { GlBadge } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import DeprecatedBadge from '~/packages_and_registries/shared/components/deprecated_badge.vue';

describe('container registry metadata database alert', () => {
  let wrapper;

  const mountComponent = () => {
    wrapper = shallowMount(DeprecatedBadge);
  };

  const findBadge = () => wrapper.findComponent(GlBadge);

  beforeEach(() => {
    mountComponent();
  });

  it('renders GlBadge component', () => {
    expect(findBadge().props('variant')).toBe('warning');
  });

  it('renders the text `deprecated`', () => {
    expect(findBadge().text()).toBe('deprecated');
  });
});
