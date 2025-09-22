import { shallowMount } from '@vue/test-utils';
import SpaRoot from '~/vue_shared/spa/components/spa_root.vue';

describe('SpaRoot', () => {
  let wrapper;

  const findRouterView = () => wrapper.findComponent({ name: 'router-view' });
  const findRootDiv = () => wrapper.find('#single-page-app');

  const createWrapper = (props = {}) => {
    wrapper = shallowMount(SpaRoot, {
      propsData: { ...props },
      stubs: {
        'router-view': true,
      },
    });
  };

  describe('template structure', () => {
    beforeEach(() => {
      createWrapper();
    });

    it('renders root div with correct id', () => {
      expect(findRootDiv().exists()).toBe(true);
    });

    it('renders router-view component', () => {
      expect(findRouterView().exists()).toBe(true);
    });

    it('renders router-view with scoped slot structure', () => {
      const routerView = findRouterView();
      expect(routerView.exists()).toBe(true);
      // The router-view should have the default scoped slot setup
      expect(routerView.attributes()).toEqual({});
    });
  });
});
