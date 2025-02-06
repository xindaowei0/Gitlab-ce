<script>
import { GlTable } from '@gitlab/ui';
import { s__ } from '~/locale';

export default {
  components: {
    GlTable,
  },
  computed: {
    tableFields() {
      return [
        {
          key: 'namespace',
          label: s__('UsageQuota|Namespace'),
          thClass: 'w-40p',
          tdClass: 'table-col d-flex',
        },
        {
          key: 'instanceRunnerDuration',
          label: s__('UsageQuota|Instance runner duration'),
          thClass: 'w-30p',
          tdClass: 'table-col d-flex',
        },
        {
          key: 'computeUsage',
          label: s__('UsageQuota|Compute usage'),
          thClass: 'w-30p',
          tdClass: 'table-col d-flex',
        },
      ];
    },
    namespaceUsage() {
      return [];
    },
  },
};
</script>
<template>
  <gl-table
    thead-class="gl-border-b-solid gl-border-default gl-border-1"
    :fields="tableFields"
    :items="namespaceUsage"
    stacked="md"
    fixed
  >
    <template #cell(namespace)="{ value }">
      {{ value }}
    </template>
    <template #cell(instanceRunnerDuration)="{ value }">
      {{ value }}
    </template>
    <template #cell(computeUsage)="{ value }">
      {{ value }}
    </template>
  </gl-table>
</template>
