import ToolbarButton from './toolbar_button.vue';

export default {
  component: ToolbarButton,
  title: 'vue_shared/components/markdown/toolbar_button',
};

const Template = (args, { argTypes }) => ({
  components: { ToolbarButton },

  provide: {
    tiptapEditor: 'tiptapEditor',
    eventHub: 'eventHub',
  },
  props: Object.keys(argTypes),
  template: '<ToolbarButton v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  buttonTitle: 'Add a numbered list',
  icon: 'list-numbered',
  tag: '1. ',
  tagBlock: '',
  tagSelect: '',
  prepend: true,
  tagContent: '',
  cursorOffset: 0,
  command: '',
  shortcuts: [],
  trackingProperty: 'orderedList',
};
