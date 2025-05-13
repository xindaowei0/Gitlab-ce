import { GlButton } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import ExploreGroupsButton from '~/groups/components/explore_groups_button.vue';

describe('ExploreGroupsButton', () => {
  let wrapper;

  const defaultProvide = {
    exploreGroupsPath: '',
  };

  function createComponent({ provide = {}, props = {} } = {}) {
    wrapper = shallowMount(ExploreGroupsButton, {
      provide: {
        ...defaultProvide,
        ...provide,
      },
      propsData: props,
    });
  }

  const findGlButton = () => wrapper.findComponent(GlButton);

  describe('when exploreGroupsPath is not provided', () => {
    beforeEach(createComponent);

    it('does not render button', () => {
      expect(findGlButton().exists()).toBe(false);
    });
  });

  describe('when exploreGroupsPath is provided', () => {
    beforeEach(() => {
      createComponent({ provide: { exploreGroupsPath: '/explore' } });
    });

    it('renders button', () => {
      expect(findGlButton().exists()).toBe(true);
    });
  });
});
