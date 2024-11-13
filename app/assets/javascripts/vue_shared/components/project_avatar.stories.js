import ProjectAvatar from './project_avatar.vue';

export default {
  component: ProjectAvatar,
  title: 'vue_shared/components/project_avatar',
};

const Template = (args, { argTypes }) => ({
  components: { ProjectAvatar },

  props: Object.keys(argTypes),
  template: '<ProjectAvatar v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  projectId: 'gid://gitlab/Group/155',
  projectName: 'qa-test-2024-11-12-14-10-54-12b16d3f38886cb6',
  projectAvatarUrl: null,
  size: 32,
};
