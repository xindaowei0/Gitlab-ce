import { createLocalVue, mount } from '@vue/test-utils';
import Vuex from 'vuex';
import ProjectDropdown from '~/error_tracking_settings/components/project_dropdown.vue';

const localVue = createLocalVue();
localVue.use(Vuex);

describe('ErrorTrackingSettings', () => {
  let store;
  let wrapper;

  function mountComponent() {
    wrapper = mount(ProjectDropdown, {
      localVue,
      store,
    });
  }

  beforeEach(() => {
    const actions = {};

    const state = {
      token: '',
      projects: null,
      selectedProject: null,
    };

    store = new Vuex.Store({
      actions,
      state,
    });

    mountComponent();
  });

  afterEach(() => {
    if (wrapper) {
      wrapper.destroy();
    }
  });

  describe('Empty project list', () => {
    it('Renders the dropdown', () => {
      expect(wrapper.find('#project_dropdown').exists()).toBeTruthy();
    });

    it('disables the dropdown', () => {
      expect(wrapper.find('#project_dropdown > button').attributes('disabled')).toBeTruthy();
    });

    it('renders the correct content', () => {
      expect(wrapper.find('#project_dropdown > button').text()).toBe('No projects available');
      expect(wrapper.find('[data-qa-id="project_dropdown_label"]').text()).toContain(
        'To enable project selection',
      );

      expect(wrapper.find('[data-qa-id="project_dropdown_error"]').exists()).toBeFalsy();
    });
  });

  describe('Populated project list', () => {
    beforeEach(() => {
      store.replaceState({
        ...store.state,
        projects: [
          {
            id: 'hello',
            name: 'name',
            slug: 'slug',
            organizationName: 'organizationName',
            organizationSlug: 'organizationSlug',
          },
        ],
      });
    });

    it('does not disable the dropdown', () => {
      expect(wrapper.find('#project_dropdown > button').attributes('disabled')).toBeFalsy();
    });
  });
});
