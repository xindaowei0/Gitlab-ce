import { GlAlert } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import App from '~/projects/new_v2/components/app.vue';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

describe('New project creation app', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(App, {
      propsData: {
        rootPath: '/',
        projectsUrl: '/dashboard/projects',
        userNamespaceId: '1',
        userProjectLimit: 1,
        ...props,
      },
    });
  };

  const findMultyStepForm = () => wrapper.findComponent(MultiStepFormTemplate);
  const findAlert = () => wrapper.findComponent(GlAlert);

  it('renders a form', () => {
    createComponent();

    expect(findMultyStepForm().exists()).toBe(true);
  });

  describe('personal namespace project', () => {
    it('starts with personal namespace when no namespaceId provided', () => {
      createComponent();

      expect(wrapper.findByTestId('personal-namespace-button').props('selected')).toBe(true);
      expect(wrapper.findByTestId('group-namespace-button').props('selected')).toBe(false);
    });

    it('does not renders a group select', () => {
      createComponent();

      expect(wrapper.findByTestId('group-selector').exists()).toBe(false);
    });

    it('renders error when user reached a limit of projects', () => {
      createComponent({ canCreateProject: false });

      expect(findAlert().text()).toBe("You've reached your limit of 1 projects created. Contact your GitLab administrator.");
    });

    it('renders error when user can not create personal projects', () => {
      createComponent({ userProjectLimit: 0, canCreateProject: false });

      expect(findAlert().text()).toBe("You cannot create projects in your personal namespace. Contact your GitLab administrator.");
    });
  });
});
