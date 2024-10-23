<script>
import { useQuery } from '@vue/apollo-composable';
import { GlLoadingIcon, GlKeysetPagination } from '@gitlab/ui';
import { computed, inject, defineComponent } from 'vue';
import { get } from 'lodash';
import ProjectsList from '~/vue_shared/components/projects_list/projects_list.vue';
import { DEFAULT_PER_PAGE } from '~/api';
import { __ } from '~/locale';
import { formatGraphQLProjects } from '~/vue_shared/components/projects_list/utils';
import { TIMESTAMP_TYPE_UPDATED_AT } from '~/vue_shared/components/resource_lists/constants';
import { FILTERED_SEARCH_TERM_KEY } from '~/projects/filtered_search_and_sort/constants';
import { ACCESS_LEVELS_INTEGER_TO_STRING } from '~/access_level/constants';
import {
  FILTERED_SEARCH_TOKEN_LANGUAGE,
  FILTERED_SEARCH_TOKEN_MIN_ACCESS_LEVEL,
} from '../constants';

export default defineComponent({
  name: 'YourWorkProjectsTabView',
  TIMESTAMP_TYPE_UPDATED_AT,
  i18n: {
    errorMessage: __(
      'An error occurred loading the projects. Please refresh the page to try again.',
    ),
  },
  components: {
    GlLoadingIcon,
    GlKeysetPagination,
    ProjectsList,
  },
  props: {
    tab: {
      required: true,
      type: Object,
    },
    startCursor: {
      type: String,
      required: false,
      default: null,
    },
    endCursor: {
      type: String,
      required: false,
      default: null,
    },
    sort: {
      type: String,
      required: true,
    },
    filters: {
      type: Object,
      required: true,
    },
  },
  setup(props, { emit }) {
    const programmingLanguages = inject('programmingLanguages');

    const search = computed(() => {
      return props.filters[FILTERED_SEARCH_TERM_KEY];
    });
    const minAccessLevel = computed(() => {
      const { [FILTERED_SEARCH_TOKEN_MIN_ACCESS_LEVEL]: minAccessLevelInteger } = props.filters;

      return minAccessLevelInteger && ACCESS_LEVELS_INTEGER_TO_STRING[minAccessLevelInteger];
    });
    const programmingLanguageName = computed(() => {
      const { [FILTERED_SEARCH_TOKEN_LANGUAGE]: programmingLanguageId } = props.filters;

      return (
        programmingLanguageId &&
        programmingLanguages.find(({ id }) => id === parseInt(programmingLanguageId, 10))?.name
      );
    });
    const pagination = computed(() => {
      if (!props.startCursor && !props.endCursor) {
        return {
          first: DEFAULT_PER_PAGE,
          after: null,
          last: null,
          before: null,
        };
      }

      return {
        first: props.endCursor && DEFAULT_PER_PAGE,
        after: props.endCursor,
        last: props.startCursor && DEFAULT_PER_PAGE,
        before: props.startCursor,
      };
    });

    const apolloVariables = computed(() => {
      const { transformVariables } = props.tab;

      const variables = {
        ...pagination.value,
        ...props.tab.variables,
        sort: props.sort,
        programmingLanguageName: programmingLanguageName.value,
        minAccessLevel: minAccessLevel.value,
        search: search.value,
      };
      return transformVariables ? transformVariables(variables) : variables;
    });

    const { result, loading, refetch } = useQuery(props.tab.query, () => apolloVariables.value);

    const projects = computed(() => {
      const { nodes, pageInfo } = get(result.value, props.tab.queryPath);

      return {
        nodes: formatGraphQLProjects(nodes),
        pageInfo,
      };
    });

    const nodes = computed(() => projects.value.nodes || []);
    const pageInfo = computed(() => projects.value.pageInfo || {});

    const onDeleteComplete = () => {
      refetch();
    };

    const onNext = () => {
      emit('page-change', {
        endCursor: props.endCursor,
        startCursor: null,
      });
    };

    const onPrev = () => {
      emit('page-change', {
        endCursor: null,
        startCursor: props.startCursor,
      });
    };

    return { projects, nodes, pageInfo, loading, onDeleteComplete, onNext, onPrev };
  },
});
</script>

<template>
  <gl-loading-icon v-if="loading" class="gl-mt-5" size="md" />
  <div v-else-if="nodes.length">
    <projects-list
      :projects="nodes"
      show-project-icon
      list-item-class="gl-px-5"
      :timestamp-type="$options.TIMESTAMP_TYPE_UPDATED_AT"
      @delete-complete="onDeleteComplete"
    />
    <div v-if="pageInfo.hasNextPage || pageInfo.hasPreviousPage" class="gl-mt-5 gl-text-center">
      <gl-keyset-pagination v-bind="pageInfo" @prev="onPrev" @next="onNext" />
    </div>
  </div>
</template>
