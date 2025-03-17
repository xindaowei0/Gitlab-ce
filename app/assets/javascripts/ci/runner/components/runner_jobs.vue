<script>
import { GlSkeletonLoader } from '@gitlab/ui';
import { createAlert } from '~/alert';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import runnerJobsQuery from '../graphql/show/runner_jobs.query.graphql';
import { I18N_FETCH_ERROR, I18N_NO_JOBS_FOUND, RUNNER_DETAILS_JOBS_PAGE_SIZE } from '../constants';
import { captureException } from '../sentry_utils';
import { getPaginationVariables } from '../utils';
import RunnerJobsTable from './runner_jobs_table.vue';
import RunnerPagination from './runner_pagination.vue';
import RunnerJobsEmptyState from './runner_jobs_empty_state.vue';

export default {
  name: 'RunnerJobs',
  components: {
    GlSkeletonLoader,
    RunnerJobsTable,
    RunnerPagination,
    RunnerJobsEmptyState,
    CrudComponent,
  },

  props: {
    runner: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      jobs: {
        items: [],
        pageInfo: {},
      },
      pagination: {},
    };
  },
  apollo: {
    jobs: {
      query: runnerJobsQuery,
      variables() {
        return this.variables;
      },
      update({ runner }) {
        return {
          items: runner?.jobs?.nodes || [],
          pageInfo: runner?.jobs?.pageInfo || {},
        };
      },
      error(error) {
        createAlert({ message: I18N_FETCH_ERROR });
        captureException({ error, component: this.$options.name });
      },
    },
  },
  computed: {
    variables() {
      const { id } = this.runner;
      return {
        id,
        ...getPaginationVariables(this.pagination, RUNNER_DETAILS_JOBS_PAGE_SIZE),
      };
    },
    loading() {
      return this.$apollo.queries.jobs.loading;
    },
  },
  methods: {
    onPaginationInput(value) {
      this.pagination = value;
    },
  },
  I18N_NO_JOBS_FOUND,
};
</script>

<template>
  <div>
    <div v-if="loading" class="gl-py-5">
      <gl-skeleton-loader />
    </div>
    <crud-component v-else :title="s__('Runner|Jobs')" :count="jobs.items.length">
      <runner-jobs-table :jobs="jobs.items" />

      <template v-if="jobs.items.length === 0" #empty>
        <runner-jobs-empty-state />
      </template>

      <template #pagination>
        <runner-pagination
          :disabled="loading"
          :page-info="jobs.pageInfo"
          @input="onPaginationInput"
        />
      </template>
    </crud-component>
  </div>
</template>
