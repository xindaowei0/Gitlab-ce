import NewNamespacePage from './new_namespace_page.vue';

export default {
  component: NewNamespacePage,
  title: 'vue_shared/new_namespace/new_namespace_page',
};

const Template = (args, { argTypes }) => ({
  components: { NewNamespacePage },

  provide: {
    identityVerificationRequired: 'identityVerificationRequired',
    identityVerificationPath: '#',
  },
  props: Object.keys(argTypes),
  template: '<NewNamespacePage v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  title: 'Create new project',
  initialBreadcrumbs: [
    {
      text: 'qa-test-2024-11-18-18-33-01-f3393372178b83ec',
      href: 'http://127.0.0.1:3000/qa-sandbox-56dcc3cf9253/qa-test-2024-11-18-18-33-01-f3393372178b83ec',
    },
    {
      text: 'New project',
      href: '#',
    },
  ],
  panels: [
    {
      key: 'blank',
      name: 'blank_project',
      selector: '#blank-project-pane',
      title: 'Create blank project',
      description:
        'Create a blank project to store your files, plan your work, and collaborate on code, among other things.',
      imageSrc:
        '/vite-dev/@fs/Users/jamesrushford/Documents/gitlab-development-kit/gitlab/node_modules/@gitlab/svgs/dist/illustrations/project-create-new-sm.svg',
    },
    {
      key: 'template',
      name: 'create_from_template',
      selector: '#create-from-template-pane',
      title: 'Create from template',
      description:
        'Create a project pre-populated with the necessary files to get you started quickly.',
      imageSrc:
        '/vite-dev/@fs/Users/jamesrushford/Documents/gitlab-development-kit/gitlab/node_modules/@gitlab/svgs/dist/illustrations/project-create-from-template-sm.svg',
    },
  ],
  jumpToLastPersistedPanel: false,
  persistenceKey: 'new_project_last_active_tab',
  isSaas: false,
};
