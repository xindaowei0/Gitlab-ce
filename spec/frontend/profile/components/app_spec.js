import Vue from 'vue';
import VueRouter from 'vue-router';
import UserProfileApp from '~/profile/components/app.vue';
import { createRouter } from '~/profile';
import {
  USER_PROFILE_ROUTE_NAME_DEFAULT,
  USER_PROFILE_ROUTE_NAME_ACTIVITY,
  USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
  USER_PROFILE_ROUTE_NAME_FOLLOWERS,
} from '~/profile/constants';
import { mountExtended, shallowMountExtended } from 'helpers/vue_test_utils_helper';
import ProfileTabs from '~/profile/components/profile_tabs.vue';
import UserProfileActivity from '~/profile/components/router_views/activity.vue';
import UserProfileFollowers from '~/profile/components/router_views/followers.vue';
import UserProfilePersonalProjects from '~/profile/components/router_views/personal_projects.vue';
import NavItem from '~/super_sidebar/components/nav_item.vue';

Vue.use(VueRouter);

describe('UserProfileApp', () => {
  let wrapper;

  const findNavItems = () =>
    wrapper.findAllComponents(NavItem).wrappers.map((navItem) => navItem.props('item'));

  const createComponent = async ({
    mountFn = shallowMountExtended,
    route = { name: USER_PROFILE_ROUTE_NAME_DEFAULT, params: { user: 'root' } },
  } = {}) => {
    const router = createRouter();

    wrapper = mountFn(UserProfileApp, {
      stubs: {
        MountingPortal: true,
        NavItemRouterLink: true,
        ProfileTabs: true,
        UserProfileFollowers: true,
      },
      provide: {
        followersCount: 1,
      },
      router,
    });

    await router.push(route);
  };

  it('renders nav items in the sidebar', async () => {
    await createComponent();

    expect(findNavItems()).toEqual([
      {
        id: USER_PROFILE_ROUTE_NAME_ACTIVITY,
        title: 'Activity',
        icon: 'history',
        to: { name: USER_PROFILE_ROUTE_NAME_ACTIVITY, params: { user: 'root' } },
      },
      {
        id: USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
        title: 'Personal projects',
        icon: 'project',
        to: { name: USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS, params: { user: 'root' } },
      },
      {
        id: USER_PROFILE_ROUTE_NAME_FOLLOWERS,
        title: 'Followers',
        icon: 'users',
        to: { name: USER_PROFILE_ROUTE_NAME_FOLLOWERS, params: { user: 'root' } },
        pill_count: 1,
      },
    ]);
  });

  describe.each`
    routeName                                    | expectedComponent
    ${USER_PROFILE_ROUTE_NAME_DEFAULT}           | ${ProfileTabs}
    ${USER_PROFILE_ROUTE_NAME_ACTIVITY}          | ${UserProfileActivity}
    ${USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS} | ${UserProfilePersonalProjects}
    ${USER_PROFILE_ROUTE_NAME_FOLLOWERS}         | ${UserProfileFollowers}
  `('when route name is `$routeName`', ({ routeName, expectedComponent }) => {
    it(`renders \`${expectedComponent.name}\` component`, async () => {
      await createComponent({
        mountFn: mountExtended,
        route: { name: routeName, params: { user: 'root' } },
      });

      expect(wrapper.findComponent(expectedComponent).exists()).toBe(true);
    });
  });
});
