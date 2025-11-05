<script>
import { GlLoadingIcon, GlTableLite } from '@gitlab/ui';
import { __, s__ } from '~/locale';

export default {
  name: 'JobAnalyticsTable',
  components: {
    GlLoadingIcon,
    GlTableLite,
  },
  props: {
    aggregate: {
      type: Array,
      required: false,
      default: () => [],
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  fields: [
    {
      key: 'name',
      label: __('Job'),
    },
    {
      key: 'meanDurationInSeconds',
      label: s__('Job|Mean Duration'),
    },
    {
      key: 'p95DurationInSeconds',
      label: s__('Job|P95 Duration'),
    },
    {
      key: 'rateOfFailed',
      label: s__('Job|Failure Rate (%)'),
    },
    {
      key: 'rateOfSuccess',
      label: s__('Job|Success Rate (%)'),
    },
  ],
};
</script>

<template>
  <div class="gl-border gl-border-default gl-p-5">
    <h3 class="gl-heading-4">{{ s__('CICD|Jobs') }}</h3>
    <gl-loading-icon v-if="loading" size="xl" class="gl-mb-5" />
    <gl-table-lite :fields="$options.fields" :items="aggregate" />
  </div>
</template>
