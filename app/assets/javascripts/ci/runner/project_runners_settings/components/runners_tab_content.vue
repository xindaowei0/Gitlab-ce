<script>
import { GlLink } from '@gitlab/ui';
import allRunnersCountQuery from 'ee_else_ce/ci/runner/graphql/list/all_runners_count.query.graphql';
import RunnerList from '~/ci/runner/components/runner_list.vue';
import RunnerName from '~/ci/runner/components/runner_name.vue';
import RunnerActionsCell from './runner_actions_cell.vue';

export default {
  components: {
    GlLink,
    RunnerList,
    RunnerName,
    RunnerActionsCell,
  },
  inject: ['projectRunnersActions'],
  props: {
    items: {
      type: Array,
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
    onToggledPaused() {
      // When a runner becomes Paused, the tab count can
      // become stale, refetch outdated counts.
      this.refetchCounts();
    },
    onDeleted({ message }) {
      this.refetchCounts();
      this.$root.$toast?.show(message);
    },
    refetchCounts() {
      this.$apollo.getClient().refetchQueries({ include: [allRunnersCountQuery] });
    },
  },
};
</script>
<template>
  <div>
    <div v-if="$scopedSlots.message" class="gl-mt-3 gl-px-5">
      <slot name="message"></slot>
    </div>

    <div v-if="$scopedSlots.settings" class="gl-mb-5">
      <slot name="settings"></slot>
    </div>

    <div :class="{ 'gl-border-t': $scopedSlots.message || $scopedSlots.settings }">
      <p
        v-if="$scopedSlots.empty && !isLoading && count === 0"
        class="gl-px-5 gl-pt-6 gl-text-subtle"
      >
        <slot name="empty"></slot>
      </p>

      <runner-list v-if="count > 0" :runners="items" :loading="isLoading">
        <template #runner-name="{ runner }">
          <gl-link
            v-if="getActionsForRunner(runner.id)"
            :href="getActionsForRunner(runner.id).projectUrl"
          >
            <runner-name :runner="runner" />
          </gl-link>
          <runner-name v-else :runner="runner" />
        </template>

        <template #runner-actions-cell="{ runner }">
          <runner-actions-cell
            v-if="getActionsForRunner(runner.id)"
            :runner="runner"
            :actions="getActionsForRunner(runner.id)"
            @toggledPaused="onToggledPaused"
            @deleted="onDeleted"
          />
        </template>
      </runner-list>
    </div>
  </div>
</template>
