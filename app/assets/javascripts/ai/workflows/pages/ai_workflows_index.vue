<script>
import { GlSkeletonLoader } from '@gitlab/ui';
import duoWorkflowsQuery from '../graphql/duo_workflows.query.graphql';

export default {
  name: 'AiWorkflowsIndex',
  components: {
    GlSkeletonLoader,
  },
  apollo: {
    duoWorkflows: {
      query: duoWorkflowsQuery,
      update: (data) => data.duoWorkflowWorkflows.nodes,
    },
  },
  data() {
    return {
      duoWorkflows: [],
    };
  },
  computed: {
    isLoading() {
      return this.$apollo.queries.duoWorkflows.loading;
    },
  },
};
</script>
<template>
  <div>
    <h1>{{ s__('AI|AI Workflows Catalog') }}</h1>
    <div v-if="isLoading">
      <gl-skeleton-loader />
    </div>
    <div v-else>
      <div v-for="workflow in duoWorkflows" :key="workflow.id">
        <p>{{ workflow.goal }}</p>
      </div>
    </div>
  </div>
</template>
