import PaginatedTableWithSearchAndTabs from './paginated_table_with_search_and_tabs.vue';

export default {
  component: PaginatedTableWithSearchAndTabs,
  title:
    'vue_shared/components/paginated_table_with_search_and_tabs/paginated_table_with_search_and_tabs',
};

const Template = (args, { argTypes }) => ({
  components: { PaginatedTableWithSearchAndTabs },

  provide: {
    projectPath: '/link',
  },
  props: Object.keys(argTypes),
  template: '<PaginatedTableWithSearchAndTabs v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  items: [],
  itemsCount: {},
  pageInfo: {},
  statusTabs: [
    {
      title: 'Open',
      status: 'OPENED',
      filters: 'opened',
    },
    {
      title: 'Closed',
      status: 'CLOSED',
      filters: 'closed',
    },
  ],
  showItems: true,
  showErrorMsg: false,
  trackViewsOptions: {
    category: 'Incident Management',
    action: 'view_incidents_list',
  },
  i18n: {
    errorMsg: 'There was an error displaying the incidents.',
    noIncidents: 'No incidents to display.',
    unassigned: 'Unassigned',
    createIncidentBtnLabel: 'Create incident',
    unPublished: 'Unpublished',
    noEscalationStatus: 'None',
    emptyState: {
      title: 'Display your incidents in a dedicated view',
      emptyClosedTabTitle: 'There are no closed incidents',
      description:
        'All alerts promoted to incidents are automatically displayed within the list. You can also create a new incident using the button below.',
      cannotCreateIncidentDescription:
        'All alerts promoted to incidents are automatically displayed within the list.',
    },
  },
  serverErrorMessage: '',
  filterSearchKey: 'incidents',
  filterSearchTokens: ['author', 'assignee'],
};
