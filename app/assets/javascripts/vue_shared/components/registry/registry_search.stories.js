import RegistrySearch from './registry_search.vue';

export default {
  component: RegistrySearch,
  title: 'vue_shared/components/registry/registry_search',
};

const Template = (args, { argTypes }) => ({
  components: { RegistrySearch },

  props: Object.keys(argTypes),
  template: '<RegistrySearch v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  filters: [],
  sorting: {
    orderBy: 'created_at',
    sort: 'desc',
  },
  tokens: [],
  sortableFields: [
    {
      orderBy: 'name',
      label: 'Name',
    },
    {
      orderBy: 'version',
      label: 'Version',
    },
  ],
};
