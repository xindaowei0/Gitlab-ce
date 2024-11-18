import TablePagination from './table_pagination.vue';

export default {
  component: TablePagination,
  title: 'vue_shared/components/pagination/table_pagination',
};

const Template = (args, { argTypes }) => ({
  components: { TablePagination },

  props: Object.keys(argTypes),
  template: '<TablePagination v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  pageInfo: {
    perPage: 15,
    page: 1,
    total: 0,
    totalPages: 1,
    nextPage: null,
    previousPage: null,
  },
};
