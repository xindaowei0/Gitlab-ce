<script>
import { GlFormCheckboxGroup, GlFormCheckbox, GlLoadingIcon } from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapActions, mapGetters } from 'vuex';
import {
  WORK_ITEM_TYPE_FILTER_PARAM,
  WORK_ITEM_TYPE_FILTER_HEADER,
  LABEL_DEFAULT_CLASSES,
} from '~/search/sidebar/constants';

export default {
  name: 'TypeFilter',
  components: {
    GlFormCheckboxGroup,
    GlFormCheckbox,
    GlLoadingIcon,
  },
  i18n: {
    header: WORK_ITEM_TYPE_FILTER_HEADER,
  },
  data() {
    return {
      selectedTypes: [],
    };
  },
  computed: {
    ...mapGetters([
      'queryWorkItemTypeFilters',
      'workItemTypes',
      'workItemTypesFetching',
      'workItemTypesError',
    ]),
    workItemTypesArray() {
      // Return dynamically loaded types from backend
      return this.workItemTypes;
    },
    selectedTypesModel: {
      get() {
        return this.selectedTypes;
      },
      set(value) {
        this.selectedTypes = value;
        this.updateFilter();
      },
    },
  },
  created() {
    // Initialize from Vuex store state
    this.selectedTypes = this.queryWorkItemTypeFilters;
    // Fetch work item types from backend
    this.fetchWorkItemTypes();
  },
  methods: {
    ...mapActions(['setQuery', 'fetchWorkItemTypes']),
    updateFilter() {
      this.setQuery({ key: WORK_ITEM_TYPE_FILTER_PARAM, value: this.selectedTypes });
    },
  },
  WORK_ITEM_TYPE_FILTER_PARAM,
  LABEL_DEFAULT_CLASSES,
};
</script>

<template>
  <div class="type-filter-checkbox">
    <div class="gl-mb-2 gl-text-sm gl-font-bold">
      {{ $options.i18n.header }}
    </div>
    <gl-loading-icon v-if="workItemTypesFetching" size="sm" class="gl-my-3" />
    <gl-form-checkbox-group v-else-if="!workItemTypesError" v-model="selectedTypesModel">
      <gl-form-checkbox
        v-for="type in workItemTypesArray"
        :key="type.value"
        :value="type.value"
        class="gl-w-full gl-grow gl-justify-between"
        :class="$options.LABEL_DEFAULT_CLASSES"
      >
        <span class="gl-inline-flex gl-w-full gl-grow gl-justify-between">
          <span data-testid="label">
            {{ type.label }}
          </span>
        </span>
      </gl-form-checkbox>
    </gl-form-checkbox-group>
  </div>
</template>
