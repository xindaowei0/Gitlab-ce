import { shallowMount } from '@vue/test-utils';
import App from '~/work_items/components/app.vue';
import { ROUTES } from '~/work_items/constants';

describe('Work Items Application', () => {
  let wrapper;

  const findRouterView = () => wrapper.find('[data-testid="work-item-router-view"]');

  const DEFAULT_ROUTE_MOCK = {
    path: '/',
    name: ROUTES.index,
    params: {},
  };

  const createComponent = (routeMock = DEFAULT_ROUTE_MOCK) => {
    wrapper = shallowMount(App, {
      stubs: {
        'router-view': true,
      },
      mocks: {
        $route: routeMock,
      },
    });
  };

  it('renders a component', () => {
    createComponent();

    expect(wrapper.exists()).toBe(true);
  });

  it('provides the route name as key to the router-view', () => {
    createComponent();

    // eslint-disable-next-line no-underscore-dangle
    expect(findRouterView().vm._vnode.key).toBe(ROUTES.index);
  });

  it('provides the item iid as key to the router-view when available', () => {
    createComponent({ path: '/:iid', name: ROUTES.workItem, params: { iid: '123' } });

    // eslint-disable-next-line no-underscore-dangle
    expect(findRouterView().vm._vnode.key).toBe('123');
  });
});
