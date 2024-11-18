import SectionLayout from './section_layout.vue';

export default {
  component: SectionLayout,
  title: 'vue_shared/security_configuration/components/section_layout',
};

const Template = (args, { argTypes }) => ({
  components: { SectionLayout },

  props: Object.keys(argTypes),
  template: '<SectionLayout v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  heading: 'Security testing',
  isLoading: false,
};
