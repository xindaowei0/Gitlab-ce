import IssuableBulkEditSidebar from './issuable_bulk_edit_sidebar.vue';

export default {
  component: IssuableBulkEditSidebar,
  title: 'vue_shared/issuable/list/components/issuable_bulk_edit_sidebar',
};

const Template = (args, { argTypes }) => ({
  components: { IssuableBulkEditSidebar },

  props: Object.keys(argTypes),
  template: '<IssuableBulkEditSidebar v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  expanded: false,
};
