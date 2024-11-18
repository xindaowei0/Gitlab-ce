import DismissibleContainer from './dismissible_container.vue';

export default {
  component: DismissibleContainer,
  title: 'vue_shared/components/dismissible_container',
};

const Template = (args, { argTypes }) => ({
  components: { DismissibleContainer },

  props: Object.keys(argTypes),
  template: '<DismissibleContainer v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  path: '/-/users/callouts',
  featureId: 'suggest_pipeline',
};
