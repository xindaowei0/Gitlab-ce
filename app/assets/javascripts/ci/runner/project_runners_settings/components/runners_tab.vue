<script>
import { GlLink, GlTab, GlBadge } from '@gitlab/ui';
import RunnerList from '~/ci/runner/components/runner_list.vue';
import RunnerName from '~/ci/runner/components/runner_name.vue';
import RunnerActionsCell from '~/ci/runner/components/cells/runner_actions_cell.vue';
import RunnerPagination from '~/ci/runner/components/runner_pagination.vue';
import { fetchPolicies } from '~/lib/graphql';
import projectRunnersQuery from '~/ci/runner/graphql/list/project_runners.query.graphql';
import { getPaginationVariables } from '../../utils';

export default {
  name: 'RunnersTab',
  components: {
    GlLink,
    GlTab,
    GlBadge,
    RunnerList,
    RunnerName,
    RunnerActionsCell,
    RunnerPagination,
  },
  props: {
    projectFullPath: {
      type: String,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
    runnerType: {
      type: String,
      required: true,
    },
  },
  emits: ['error'],
  data() {
    return {
      loading: 0,
      pagination: {},
      runners: {
        count: null,
        items: [],
        pageInfo: {},
      },
    };
  },
  apollo: {
    runners: {
      query: projectRunnersQuery,
      fetchPolicy: fetchPolicies.NETWORK_ONLY,
      loadingKey: 'loading',
      variables() {
        return this.variables;
      },
      update(data) {
        const { edges = [], pageInfo = {}, count } = data?.project?.runners || {};
        const items = [];

        edges.forEach(({ node, webUrl, editUrl }) => {
          items.push({ ...node, webUrl, editUrl });
        });

        return {
          count,
          items,
          pageInfo,
        };
      },
      error(error) {
        this.$emit('error', error);
      },
    },
  },
  computed: {
    variables() {
      return {
        fullPath: this.projectFullPath,
        type: this.runnerType,
        ...getPaginationVariables(this.pagination),
      };
    },
    isLoading() {
      return Boolean(this.loading);
    },
    isEmpty() {
      return !this.runners.items?.length && !this.loading;
    },
  },
  methods: {
    onDeleted({ message }) {
      this.$root.$toast?.show(message);
    },
    onPaginationInput(value) {
      this.pagination = value;
    },
  },
};
</script>
<template>
  <gl-tab>
    <template #title>
      <div class="gl-flex gl-gap-2">
        {{ title }}
        <gl-badge v-if="runners.count !== null">{{ runners.count }}</gl-badge>
      </div>
    </template>

    <p v-if="isEmpty" class="gl-px-5 gl-pt-5 gl-text-subtle">
      <slot name="empty"></slot>
    </p>
    <runner-list v-else :runners="runners.items" :loading="isLoading">
      <template #runner-name="{ runner }">
        <gl-link :href="runner.webUrl">
          <runner-name :runner="runner" />
        </gl-link>
      </template>
      <template #runner-actions-cell="{ runner }">
        <runner-actions-cell :runner="runner" :edit-url="runner.editUrl" @deleted="onDeleted" />
      </template>
    </runner-list>

    <runner-pagination
      class="gl-mt-3 gl-text-center"
      :disabled="isLoading"
      :page-info="runners.pageInfo"
      @input="onPaginationInput"
    />
  </gl-tab>
</template>
