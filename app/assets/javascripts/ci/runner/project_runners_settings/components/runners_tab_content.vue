<script>
import { GlLink } from '@gitlab/ui';
import RunnerList from '~/ci/runner/components/runner_list.vue';
import RunnerName from '~/ci/runner/components/runner_name.vue';

export default {
  components: {
    GlLink,
    RunnerList,
    RunnerName,
  },
  inject: ['projectRunnersActions'],
  props: {
    items: {
      type: Object,
      required: true,
    },
    count: {
      type: Number,
      required: false,
      default: 0,
    },
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  methods: {
    getActionsForRunner(id) {
      return this.projectRunnersActions.find((item) => item.id === id) || null;
    },
  },
};
</script>
<template>
  <p v-if="!isLoading && count === 0" class="gl-px-5 gl-pt-5 gl-text-subtle">
    <slot name="empty"></slot>
  </p>
  <runner-list v-else :runners="items" :loading="isLoading">
    <template #runner-name="{ runner }">
      <gl-link
        v-if="getActionsForRunner(runner.id)"
        :href="getActionsForRunner(runner.id).projectUrl"
      >
        <runner-name :runner="runner" />
      </gl-link>
      <runner-name v-else :runner="runner" />
    </template>
  </runner-list>
</template>
