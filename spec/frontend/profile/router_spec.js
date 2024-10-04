import Vue, { nextTick } from 'vue';
import VueRouter from 'vue-router';
import UserProfileApp from '~/profile/components/app.vue';
import { createRouter } from '~/profile/router';
import { USER_PROFILE_ROUTE_NAME_OVERVIEW } from '~/profile/constants';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import ProfileTabs from '~/profile/components/profile_tabs.vue';
import { describeSkipVue3, SkipReason } from 'helpers/vue3_conditional';

jest.mock('~/profile/components/profile_tabs.vue', () => ({
  name: 'ProfileTabs',
  render() {},
}));

Vue.use(VueRouter);

const skipReason = new SkipReason({
  name: 'User Profile Router',
  reason: 'Inconsistent jest router-view behavior between Vue2 and Vue3',
  issue: 'https://gitlab.com/gitlab-org/gitlab/-/issues/497749',
});

describeSkipVue3(skipReason, () => {
  let wrapper;

  const router = createRouter();

  const createComponent = async ({
    route = { name: USER_PROFILE_ROUTE_NAME_OVERVIEW, params: { user: 'root' } },
  } = {}) => {
    wrapper = mountExtended(UserProfileApp, { router });

    if (router.currentRoute.name !== route.name) router.push(route);

    await nextTick();
  };

  describe.each`
    routeName                           | expectedComponent
    ${USER_PROFILE_ROUTE_NAME_OVERVIEW} | ${ProfileTabs}
  `('when route name is `$routeName`', ({ routeName, expectedComponent }) => {
    it(`renders \`${expectedComponent.name}\` component`, async () => {
      await createComponent({ route: { name: routeName, params: { user: 'root' } } });

      expect(wrapper.findComponent(expectedComponent).exists()).toBe(true);
    });
  });
});
