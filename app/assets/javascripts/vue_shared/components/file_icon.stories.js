import FileIcon from './file_icon.vue';

export default {
  component: FileIcon,
  title: 'vue_shared/components/file_icon',
};

const Template = (args, { argTypes }) => ({
  components: { FileIcon },

  props: Object.keys(argTypes),
  template: '<FileIcon v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  fileName: 'file-467881a0fb2bb47b.txt',
  fileMode: '100644',
  folder: false,
  submodule: false,
  opened: false,
  loading: false,
  size: 16,
  cssClasses: 'position-relative file-icon',
};
