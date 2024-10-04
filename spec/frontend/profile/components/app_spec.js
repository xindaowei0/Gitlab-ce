import Vue from 'vue';
import VueRouter from 'vue-router';
import UserProfileApp from '~/profile/components/app.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

Vue.use(VueRouter);

describe('UserProfileApp', () => {
  let wrapper;

  const findRouterView = () => wrapper.findComponent({ ref: 'router-view' });

  const router = new VueRouter();

  const createComponent = () => {
    wrapper = shallowMountExtended(UserProfileApp, { router });
  };

  it('renders router view', () => {
    createComponent();

    expect(findRouterView().exists()).toBe(true);
  });
});
