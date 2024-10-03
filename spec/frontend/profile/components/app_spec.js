import Vue from 'vue';
import VueRouter from 'vue-router';
import { MountingPortal } from 'portal-vue';
import AxiosMockAdapter from 'axios-mock-adapter';
import App from '~/profile/components/app.vue';
import { createRouter } from '~/profile';
import { USER_PROFILE_ROUTE_NAME_OVERVIEW } from '~/profile/constants';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import ProfileTabs from '~/profile/components/profile_tabs.vue';
import { stubComponent } from 'helpers/stub_component';
import { MOCK_NEW_SNIPPET_PATH, MOCK_SNIPPETS_EMPTY_STATE } from 'jest/profile/mock_data';
import axios from '~/lib/utils/axios_utils';

jest.mock('~/alert');
jest.mock('~/rest_api');

Vue.use(VueRouter);

const router = createRouter();

describe('App', () => {
  let wrapper;
  let axiosMock;

  const createComponent = () => {
    wrapper = mountExtended(App, {
      provide: {
        userId: '1',
        userActivityPath: '/users/root/activity.json',
        followeesCount: 3,
        followersCount: 2,
        followEmptyState: '/illustrations/empty-state/empty-friends-md.svg',
        snippetsEmptyState: MOCK_SNIPPETS_EMPTY_STATE,
        newSnippetPath: MOCK_NEW_SNIPPET_PATH,
      },
      stubs: {
        ActivityCalendar: true,
        MountingPortal: stubComponent(MountingPortal),
      },
      router,
    });
  };

  beforeEach(() => {
    axiosMock = new AxiosMockAdapter(axios);
  });

  afterEach(() => {
    axiosMock.restore();
  });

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
