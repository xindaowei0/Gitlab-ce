<script>
import { GlTable, GlLink, GlTooltip, GlBadge } from '@gitlab/ui';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import { s__ } from '~/locale';

export default {
  name: 'CandidatesTable',
  components: {
    GlTable,
    TimeAgoTooltip,
    GlLink,
    GlBadge,
  },
  directives: {
    GlTooltip,
  },
  props: {
    items: {
      type: Array,
      required: true,
    },
  },
  computed: {
    tableFields() {
      return [
        { key: 'eid', label: s__('ModelRegistry|ID'), thClass: 'gl-w-2/8' },
        { key: 'ciJob', label: s__('ModelRegistry|CI Job'), thClass: 'gl-w-1/8' },
        { key: 'createdAt', label: s__('ModelRegistry|Created'), thClass: 'gl-w-1/8' },
        { key: 'status', label: s__('ModelRegistry|Status'), thClass: 'gl-w-1/8' },
      ];
    },
  },
  methods: {
    statusBadge(status) {
      return {
        success: 'success',
        failed: 'danger',
        pending: 'info',
        running: 'info',
        canceled: 'warning',
      }[status];
    },
    hasPipeline(item) {
      return item.ciJob?.pipeline;
    },
  },
};
</script>

<template>
  <gl-table class="fixed" :sticky-header="false" :items="items" :fields="tableFields" stacked="sm">
    <template #cell(eid)="{ item }">
      <gl-link :href="item._links.showPath">
        {{ item.eid }}
      </gl-link>
    </template>
    <template #cell(ciJob)="{ item }">
      <gl-badge v-if="hasPipeline(item)" :variant="statusBadge(item.ciJob.pipeline.status)">
        <gl-link :href="item.ciJob.pipeline.path">
          <span class="gl-text-subtle">{{ item.ciJob.pipeline.status.toLowerCase() }}</span>
        </gl-link>
      </gl-badge>
      <span v-else class="gl-text-subtle">{{ __('-') }}</span>
    </template>
    <template #cell(createdAt)="{ item: { createdAt } }">
      <time-ago-tooltip v-if="createdAt" :time="createdAt" />
    </template>
    <template #cell(status)="{ item }">
      <gl-badge :variant="statusBadge(item.status)">
        <span class="gl-text-subtle">{{ item.status }}</span>
      </gl-badge>
    </template>
  </gl-table>
</template>
