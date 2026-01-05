import emptyStateProjectsSvgPath from '@gitlab/svgs/dist/illustrations/empty-state/empty-projects-md.svg?url';
import { __, s__ } from '~/locale';
import ProjectsList from '~/vue_shared/components/projects_list/projects_list.vue';
import ResourceListsEmptyState, {
  TYPES,
} from '~/vue_shared/components/resource_lists/empty_state.vue';
import { formatGraphQLProjects } from '~/vue_shared/components/projects_list/formatter';
import { PAGINATION_TYPE_KEYSET } from '~/groups_projects/constants';
import {
  SORT_OPTION_STARS,
  SORT_OPTION_UPDATED,
  SORT_OPTIONS,
} from '~/projects/filtered_search_and_sort/constants';
import projectsQuery from '~/explore/projects/graphql/queries/projects.query.graphql';

const baseTab = {
  paginationType: PAGINATION_TYPE_KEYSET,
  listComponent: ProjectsList,
  listComponentProps: {
    listItemClass: 'gl-px-5',
    showProjectIcon: true,
  },
  emptyStateComponent: ResourceListsEmptyState,
  emptyStateComponentProps: {
    title: s__('Projects|No projects found.'),
    svgPath: emptyStateProjectsSvgPath,
    searchMinimumLength: 3,
    type: TYPES.filter,
  },
  formatter: formatGraphQLProjects,
  queryErrorMessage: __("Projects couldn't be loaded. Refresh the page to try again."),
  sortOptions: SORT_OPTIONS,
  defaultSortOption: SORT_OPTION_UPDATED,
  query: projectsQuery,
  queryPath: 'projects',
};

export const ACTIVE_TAB = {
  ...baseTab,
  text: __('Active'),
  value: 'active',
  variables: { active: true },
};

export const INACTIVE_TAB = {
  ...baseTab,
  text: __('Inactive'),
  value: 'inactive',
  variables: { active: false },
  emptyStateComponentProps: {
    ...baseTab.emptyStateComponentProps,
    title: s__('Projects|No inactive projects found.'),
    description: s__('Projects|Projects that are archived or pending deletion will appear here.'),
  },
};

export const MOST_STARRED_TAB = {
  ...baseTab,
  text: __('Most starred'),
  value: 'starred',
  sortOptions: [SORT_OPTION_STARS],
  defaultSortOption: SORT_OPTION_STARS,
  emptyStateComponentProps: {
    ...baseTab.emptyStateComponentProps,
    title: s__('Projects|No starred projects found.'),
    description: s__('Projects|Projects that has the most stars will appear here.'),
  },
};

export const TRENDING_TAB = {
  ...baseTab,
  text: __('Trending'),
  value: 'trending',
  variables: { trending: true },
  emptyStateComponentProps: {
    ...baseTab.emptyStateComponentProps,
    title: s__('Projects|No trending projects found.'),
    description: s__('Projects|Projects that are trending will appear here.'),
  },
};

export const ALL_TAB = {
  ...baseTab,
  text: __('All'),
  value: 'all',
};

export const EXPLORE_PROJECTS_TABS = [
  ACTIVE_TAB,
  INACTIVE_TAB,
  MOST_STARRED_TAB,
  TRENDING_TAB,
  ALL_TAB,
];

export const FILTERED_SEARCH_NAMESPACE = 'explore';
export const FILTERED_SEARCH_TERM_KEY = 'name';
