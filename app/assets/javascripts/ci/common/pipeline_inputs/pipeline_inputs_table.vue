<script>
import { GlTableLite } from '@gitlab/ui';
import { __ } from '~/locale';
import ValueRenderer from './value_renderer.vue';

export default {
  name: 'PipelineInputsTable',
  components: {
    GlTableLite,
    ValueRenderer,
  },
  fields: [
    {
      key: 'name',
      label: __('Name'),
    },
    {
      key: 'description',
      label: __('Description'),
    },
    {
      key: 'type',
      label: __('Type'),
    },
    {
      key: 'value',
      label: __('Value'),
    },
  ],
  props: {
    inputs: {
      type: Array,
      required: true,
    },
  },
  methods: {
    handleUpdate({ item, value }) {
      // Create a new updated input object
      const updatedInput = { ...item, value };

      // Emit the update to the parent component
      this.$emit('update:input', updatedInput);
    },
  },
};
</script>

<template>
  <gl-table-lite class="gl-mb-0" :items="inputs" :fields="$options.fields">
    <template #cell(value)="{ item }">
      <value-renderer :item="item" @update="handleUpdate" />
    </template>
  </gl-table-lite>
</template>
