<script>
import { GlTable, GlFormInput } from '@gitlab/ui';
import { __ } from '~/locale';
import JsonTableFieldContent from './json_table_field_content.vue';

export default {
  components: {
    GlTable,
    GlFormInput,
    JsonTableFieldContent,
  },
  props: {
    fields: {
      type: Array,
      required: true,
    },
    items: {
      type: Array,
      required: true,
    },
    hasFilter: {
      type: Boolean,
      required: false,
      default: false,
    },
    caption: {
      type: String,
      required: false,
      default: __('Generated with JSON data'),
    },
  },
  data() {
    return {
      filterInput: '',
    };
  },
  computed: {
    cleanedFields() {
      return this.fields.map((field) => {
        if (typeof field === 'string') {
          return field;
        }
        return {
          key: field.key,
          label: field.label,
          sortable: field.sortable || false,
          class: field.class || [],
          markdown: field.markdown,
        };
      });
    },
  },
  methods: {
    cellSlot(field) {
      return `cell(${field.key})`;
    },
  },
};
</script>
<template>
  <div class="gl-inline-block gl-max-w-full">
    <gl-form-input
      v-if="hasFilter"
      v-model="filterInput"
      :placeholder="__('Type to search')"
      class="!gl-mb-2"
    />
    <gl-table
      :fields="cleanedFields"
      :items="items"
      :filter="filterInput"
      show-empty
      class="!gl-mt-0"
    >
      <template v-for="field in cleanedFields" #[cellSlot(field)]="data">
        <json-table-field-content
          :key="field.key"
          :content="data.value"
          :is-markdown="field.markdown"
        />
      </template>
      <template v-if="caption" #table-caption>
        <small>{{ caption }}</small>
      </template>
    </gl-table>
  </div>
</template>
