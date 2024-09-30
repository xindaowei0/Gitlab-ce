import SidebarAssignees from '~/vue_shared/alert_details/components/sidebar/sidebar_assignees.vue';

export default {
  component: SidebarAssignees,
  title: 'vue_shared/alert_details/sidebar/sidebar_assignees',
};

const Template = (args, { argTypes }) => ({
  components: { SidebarAssignees },
  props: Object.keys(argTypes),
  template: '<sidebar-assignees v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  projectId: '1',
  projectPath: 'test-project',
  alert: {
    iid: 1,
    assignees: {
      nodes: [],
    },
  },
  sidebarCollapsed: false,
};