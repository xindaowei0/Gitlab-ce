import SkeletonLoader from './skeleton_loader.vue';

export default {
  component: SkeletonLoader,
  title: 'vue_shared/components/resizable_chart/skeleton_loader',
};

const Template = (args, { argTypes }) => ({
  components: { SkeletonLoader },

  props: Object.keys(argTypes),
  template: '<SkeletonLoader v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  barWidth: 4,
  labelWidth: 3,
  labelHeight: 3,
  rx: 0.4,
};
