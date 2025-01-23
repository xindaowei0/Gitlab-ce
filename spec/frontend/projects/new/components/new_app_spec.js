import { GlBreadcrumb } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import NewApp from '~/projects/new/components/new_app.vue';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

describe('Experimental new project creation app', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(NewApp, {
      propsData: {
        rootPath: '/',
        projectsUrl: '/dashboard/projects',
        userNamespaceId: '1',
        ...props,
      },
    });
  };

  const findMultyStepForm = () => wrapper.findComponent(MultiStepFormTemplate);

  it('renders a form', () => {
    createComponent();

    expect(findMultyStepForm().exists()).toBe(true);
  });

  describe('personal namespace project', () => {
    beforeEach(() => {
      createComponent();
    });

    it('starts with personal namespace when no namespaceId provided', () => {
      expect(wrapper.findByTestId('personal-namespace-button').props('selected')).toBe(true);
      expect(wrapper.findByTestId('group-namespace-button').props('selected')).toBe(false);
    });

    it('does not renders a group select', () => {
      expect(wrapper.findByTestId('group-selector').exists()).toBe(false);
    });
  });

  describe('breadcrumbs', () => {
    it('creates correct breadcrumbs for top-level projects', () => {
      createComponent();

      expect(wrapper.findComponent(GlBreadcrumb).props('items')).toEqual([
        { href: '/', text: 'Your work' },
        { href: '/dashboard/projects', text: 'Projects' },
        { href: '#', text: 'New project' },
      ]);
    });

    it('creates correct breadcrumbs for projects within groups', () => {
      createComponent({ parentGroupUrl: '/parent-group', parentGroupName: 'Parent Group' });

      expect(wrapper.findComponent(GlBreadcrumb).props('items')).toEqual([
        { href: '/parent-group', text: 'Parent Group' },
        { href: '#', text: 'New project' },
      ]);
    });
  });
});
