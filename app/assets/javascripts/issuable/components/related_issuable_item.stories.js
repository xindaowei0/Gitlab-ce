import RelatedIssuableItem from './related_issuable_item.vue';

export default {
  component: RelatedIssuableItem,
  title: 'issuable/RelatedIssuableItem',
};

const Template = (args, { argTypes }) => ({
  components: { RelatedIssuableItem },
  provide: {
    reportAbusePath: '/report/abuse/path',
  },
  props: Object.keys(argTypes),
  template: '<related-issuable-item v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {};
