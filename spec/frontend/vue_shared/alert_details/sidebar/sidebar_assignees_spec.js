import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import { GlAvatar } from '@gitlab/ui';
import MockAdapter from 'axios-mock-adapter';
import axios from '~/lib/utils/axios_utils';
import WorkItemSidebarDropdownWidget from '~/work_items/components/shared/work_item_sidebar_dropdown_widget.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import { HTTP_STATUS_OK } from '~/lib/utils/http_status';
import SidebarAssignees from '~/vue_shared/alert_details/components/sidebar/sidebar_assignees.vue';
import AlertSetAssignees from '~/vue_shared/alert_details/graphql/mutations/alert_set_assignees.mutation.graphql';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import mockAlerts from '../mocks/alerts.json';

const mockAlert = mockAlerts[0];

describe('Alert Details Sidebar Assignees', () => {
  let wrapper;
  let requestHandlers;
  let mock;

  const mockPath = '/-/autocomplete/users.json';
  const mockUrlRoot = '/gitlab';
  const expectedUrl = `${mockUrlRoot}${mockPath}`;

  const mockUsers = [
    {
      avatar_url:
        'https://www.gravatar.com/avatar/e64c7d89f26bd1972efa854d13d7dd61?s=80&d=identicon',
      id: 1,
      name: 'User 1',
      username: 'root',
      webUrl: 'https://gitlab:3443/root',
    },
    {
      avatar_url:
        'https://www.gravatar.com/avatar/e64c7d89f26bd1972efa854d13d7dd61?s=80&d=identicon',
      id: 2,
      name: 'User 2',
      username: 'not-root',
      webUrl: 'https://gitlab:3443/non-root',
    },
  ];

  const findAssigned = () => wrapper.findByTestId('assigned-users');
  const findSidebarDropdownWidget = () => wrapper.findComponent(WorkItemSidebarDropdownWidget);
  const findSidebarIcon = () => wrapper.findByTestId('assignees-icon');

  const showDropdown = () => {
    findSidebarDropdownWidget().vm.$emit('dropdownShown');
  };

  const mockDefaultHandler = (errors = []) =>
    jest.fn().mockResolvedValue({
      data: {
        issuableSetAssignees: {
          errors,
          issuable: {
            id: 'id',
            iid: 'iid',
            assignees: {
              nodes: [],
            },
            notes: {
              nodes: [],
            },
          },
        },
      },
    });
  const createMockApolloProvider = (handlers) => {
    Vue.use(VueApollo);
    requestHandlers = handlers;

    return createMockApollo([[AlertSetAssignees, handlers]]);
  };

  function mountComponent({
    props,
    sidebarCollapsed = true,
    handlers = mockDefaultHandler(),
  } = {}) {
    wrapper = shallowMountExtended(SidebarAssignees, {
      apolloProvider: createMockApolloProvider(handlers),
      propsData: {
        alert: { ...mockAlert },
        ...props,
        sidebarCollapsed,
        projectPath: 'projectPath',
        projectId: '1',
      },
    });
  }

  describe('sidebar expanded', () => {
    beforeEach(() => {
      mock = new MockAdapter(axios);
      window.gon = {
        relative_url_root: mockUrlRoot,
      };

      mock.onGet(expectedUrl).reply(HTTP_STATUS_OK, mockUsers);
      mountComponent({
        props: { alert: mockAlert },
        sidebarCollapsed: false,
      });
    });

    it('does not display the collapsed sidebar icon', () => {
      expect(findSidebarIcon().exists()).toBe(false);
    });

    it('calls `AlertSetAssignees` mutation and variables containing `iid`, `assigneeUsernames`, & `projectPath`', async () => {
      mountComponent({
        props: {
          alert: {
            ...mockAlert,
            assignees: {
              nodes: mockUsers.map((user) => ({
                id: user.id,
                username: user.username,
                name: user.name,
                avatarUrl: user.avatar_url,
              })),
            },
          },
          users: mockUsers,
        },
        sidebarCollapsed: false,
      });

      showDropdown();
      await waitForPromises();

      findSidebarDropdownWidget().vm.$emit('updateValue', [1]);
      await nextTick();

      expect(requestHandlers).toHaveBeenCalledWith({
        iid: '1527542',
        assigneeUsernames: ['root'],
        fullPath: 'projectPath',
      });
    });

    it('emits an error when request contains error messages', async () => {
      const graphQLError = 'Validation failed';
      mountComponent({
        sidebarCollapsed: false,
        handlers: mockDefaultHandler([graphQLError]),
        props: {
          alert: {
            ...mockAlert,
            assignees: {
              nodes: mockUsers.map((user) => ({
                id: user.id,
                username: user.username,
              })),
            },
          },
          users: mockUsers,
        },
      });

      showDropdown();
      await waitForPromises();

      findSidebarDropdownWidget().vm.$emit('updateValue', [1]);
      await waitForPromises();

      expect(wrapper.emitted('alert-error')).toEqual([
        [`${wrapper.vm.$options.i18n.UPDATE_ALERT_ASSIGNEES_GRAPHQL_ERROR} ${graphQLError}`],
      ]);
    });

    it('shows a user avatar, username and full name when a user is set', async () => {
      mountComponent({
        props: {
          alert: {
            ...mockAlert,
            assignees: {
              nodes: [
                {
                  avatarUrl: '/url',
                  name: 'root',
                  username: 'root',
                },
              ],
            },
          },
        },
        sidebarCollapsed: false,
      });

      await waitForPromises();

      expect(findAssigned().findComponent(GlAvatar).props('src')).toBe('/url');
      expect(findAssigned().find('.dropdown-menu-user-full-name').text()).toBe('root');
      expect(findAssigned().find('.dropdown-menu-user-username').text()).toBe('@root');
    });
  });

  describe('sidebar collapsed', () => {
    beforeEach(() => {
      mock = new MockAdapter(axios);

      mock.onGet(expectedUrl).replyOnce(HTTP_STATUS_OK, mockUsers);

      mountComponent({
        props: { alert: mockAlert },
      });
    });
    it('does not display the status dropdown', () => {
      expect(findSidebarDropdownWidget().exists()).toBe(false);
    });

    it('does display the collapsed sidebar icon', () => {
      expect(findSidebarIcon().exists()).toBe(true);
    });
  });
});
