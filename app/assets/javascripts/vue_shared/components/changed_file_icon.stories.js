import ChangedFileIcon from './changed_file_icon.vue';

export default {
  component: ChangedFileIcon,
  title: 'vue_shared/components/changed_file_icon',
};

const Template = (args, { argTypes }) => ({
  components: { ChangedFileIcon },

  props: Object.keys(argTypes),
  template: '<ChangedFileIcon v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {};
