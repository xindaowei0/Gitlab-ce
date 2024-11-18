import LegacyContainer from './legacy_container.vue';

export default {
  component: LegacyContainer,
  title: 'vue_shared/new_namespace/components/legacy_container',
};

const Template = (args, { argTypes }) => ({
  components: { LegacyContainer },

  props: Object.keys(argTypes),
  template: '<LegacyContainer v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  selector: '#blank-project-pane',
};
