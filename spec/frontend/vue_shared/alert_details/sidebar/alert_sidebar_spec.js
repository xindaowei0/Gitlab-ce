import { mount } from '@vue/test-utils';
import MockAdapter from 'axios-mock-adapter';
import axios from '~/lib/utils/axios_utils';
import AlertSidebar from '~/vue_shared/alert_details/components/alert_sidebar.vue';
import WorkItemSidebarDropdownWidget from '~/work_items/components/shared/work_item_sidebar_dropdown_widget.vue';
import SidebarStatus from '~/vue_shared/alert_details/components/sidebar/sidebar_status.vue';
import mockAlerts from '../mocks/alerts.json';

const mockAlert = mockAlerts[0];

describe('Alert Details Sidebar', () => {
  let wrapper;
  let mock;

  const mountComponent = (options = {}) => {
    mock = new MockAdapter(axios);

    wrapper = mount(AlertSidebar, {
      propsData: {
        alert: mockAlert,
        ...options.props,
      },
      provide: {
        projectPath: 'projectPath',
        projectId: '1',
        currentUser: {
          id: 1,
          name: 'Test User',
          username: 'testuser',
          avatarUrl: '/avatar.jpg',
        },
        ...options.provide,
      },
      mocks: {
        $apollo: {
          queries: {
            sidebarStatus: { loading: false },
            users: { loading: false },
          },
        },
      },
    });
    return wrapper;
  };

  afterEach(() => {
    mock.restore();
  });

  describe('the sidebar renders', () => {
    it('opens as default', () => {
      wrapper = mountComponent();
      expect(wrapper.classes('right-sidebar-expanded')).toBe(true);
    });

    it('renders WorkItemSidebarDropdownWidget', () => {
      wrapper = mountComponent();
      expect(wrapper.findComponent(WorkItemSidebarDropdownWidget).exists()).toBe(true);
    });

    it('should render side bar assignee dropdown', () => {
      wrapper = mountComponent();
      expect(wrapper.findComponent(WorkItemSidebarDropdownWidget).exists()).toBe(true);
    });

    it('should render side bar status dropdown', () => {
      wrapper = mountComponent();
      expect(wrapper.findComponent(SidebarStatus).exists()).toBe(true);
    });
  });
});
