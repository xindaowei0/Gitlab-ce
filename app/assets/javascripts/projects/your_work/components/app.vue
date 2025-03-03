<script>
import { __ } from '~/locale';
import TabsWithList from '~/groups_projects/components/tabs_with_list.vue';
import { PROJECT_DASHBOARD_TABS, CUSTOM_DASHBOARD_ROUTE_NAMES } from '../constants';
import projectCountsQuery from '../graphql/queries/project_counts.query.graphql';
import { formatProjects } from '../utils';

export default {
  name: 'YourWorkProjectsApp',
  PROJECT_DASHBOARD_TABS,
  CUSTOM_DASHBOARD_ROUTE_NAMES,
  projectCountsQuery,
  formatProjects,
  i18n: {
    countsErrorMessage: __('An error occurred loading the project counts.'),
  },
  components: {
    TabsWithList,
  },
  inject: ['initialSort', 'programmingLanguages'],
};
</script>

<template>
  <tabs-with-list
    :tabs="$options.PROJECT_DASHBOARD_TABS"
    :initial-sort="initialSort"
    :programming-languages="programmingLanguages"
    :custom-dashboard-route-names="$options.CUSTOM_DASHBOARD_ROUTE_NAMES"
    :counts-query="$options.projectCountsQuery"
    :counts-error-message="$options.i18n.countsErrorMessage"
    :resource-formatter="$options.formatProjects"
  />
</template>
