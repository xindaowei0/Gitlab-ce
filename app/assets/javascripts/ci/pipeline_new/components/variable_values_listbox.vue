<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import { n__ } from '~/locale';

export default {
  name: 'VariableValuesListbox',
  components: {
    GlCollapsibleListbox,
  },
  props: {
    variable: {
      type: Object,
      required: true,
    },
    valueOptions: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      searchTerm: '',
    };
  },
  computed: {
    searchSummary() {
      return n__(
        'CiVariables|%d value found',
        'CiVariables|%d values found',
        this.filteredOptions.length,
      );
    },
    filteredOptions() {
      return this.valueOptions
        .filter((option) => option.toLowerCase().includes(this.searchTerm))
        .map((option) => {
          return {
            value: option,
            text: option,
          };
        });
    },
  },
  methods: {
    onSearch(searchTerm) {
      this.searchTerm = searchTerm.trim().toLowerCase();
    },
  },
};
</script>
<template>
  <gl-collapsible-listbox
    :items="filteredOptions"
    :toggle-text="variable.value"
    :selected="variable.value"
    :search-placeholder="s__('CiVariables|Search values')"
    :no-results-text="s__('CiVariables|No matching values')"
    searchable
    block
    data-testid="pipeline-form-ci-variable-value-dropdown"
    @search="onSearch"
    @select="$emit('select', $event)"
  >
    <template #search-summary-sr-only>
      {{ searchSummary }}
    </template>
    <template #list-item="{ item: { text } }">
      <span data-testid="ci-variable-value-dropdown-item">
        <p class="gl-m-0">{{ text }}</p>
      </span>
    </template>
  </gl-collapsible-listbox>
</template>
