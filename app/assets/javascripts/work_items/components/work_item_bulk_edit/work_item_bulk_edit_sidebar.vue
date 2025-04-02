<script>
import { GlButton, GlCollapsibleListbox, GlForm, GlFormGroup } from '@gitlab/ui';
import { debounce, difference } from 'lodash';
import { DEFAULT_DEBOUNCE_AND_THROTTLE_MS } from '~/lib/utils/constants';
import { __, n__, s__ } from '~/locale';
import groupLabelsQuery from '~/sidebar/components/labels/labels_select_widget/graphql/group_labels.query.graphql';
import projectLabelsQuery from '~/sidebar/components/labels/labels_select_widget/graphql/project_labels.query.graphql';
import { findLabelsWidget } from '~/work_items/utils';

export default {
  components: {
    GlButton,
    GlCollapsibleListbox,
    GlForm,
    GlFormGroup,
  },
  inject: ['labelsFetchPath', 'labelsManagePath'],
  props: {
    checkedItems: {
      type: Array,
      required: true,
    },
    fullPath: {
      type: String,
      required: true,
    },
    isGroup: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      addLabelIds: [],
      removeLabelIds: [],
      searchLabels: [],
      searchStarted: false,
      searchTerm: '',
    };
  },
  apollo: {
    searchLabels: {
      query() {
        return this.isGroup ? groupLabelsQuery : projectLabelsQuery;
      },
      variables() {
        return {
          fullPath: this.fullPath,
          searchTerm: this.searchTerm,
        };
      },
      skip() {
        return !this.searchStarted;
      },
      update(data) {
        return data.workspace?.labels?.nodes ?? [];
      },
      error() {
        this.$emit(
          'error',
          s__('WorkItem|Something went wrong when fetching labels. Please try again.'),
        );
      },
    },
  },
  computed: {
    checkedItemsLabelIds() {
      const labels = this.checkedItems.flatMap((item) =>
        findLabelsWidget(item)?.labels.nodes.map((label) => label.id),
      );
      return Array.from(new Set(labels));
    },
    toggleText() {
      const count =
        this.checkedItemsLabelIds.length + this.addLabelIds.length - this.removeLabelIds.length;
      return this.checkedItemsLabelIds.length > 0 || this.addLabelIds.length > 0
        ? n__('%d label', '%d labels', count)
        : __('No labels');
    },
    isLoading() {
      return this.$apollo.queries.searchLabels.loading;
    },
    listboxItems() {
      return this.searchLabels.map((label) => ({
        text: label.title,
        value: label.id,
        color: label.color,
      }));
    },
    selectedItems() {
      return [...this.checkedItemsLabelIds, ...this.addLabelIds].filter(
        (x) => !this.removeLabelIds.includes(x),
      );
    },
    manageLabelText() {
      return this.isGroup ? __('Manage group labels') : __('Manage project labels');
    },
  },
  created() {
    this.setSearchTermDebounced = debounce(this.setSearchTerm, DEFAULT_DEBOUNCE_AND_THROTTLE_MS);
  },
  methods: {
    clearSearch() {
      this.setSearchTerm('');
      this.$refs.listbox.$refs.searchBox.clearInput();
    },
    handleFormSubmitted() {
      this.$emit('bulk-update', {
        ids: this.checkedItems.map((item) => item.id),
        addLabelIds: this.addLabelIds,
        removeLabelIds: this.removeLabelIds,
      });
    },
    handleSelect(items) {
      this.addLabelIds = difference(items, this.checkedItemsLabelIds);
      this.removeLabelIds = difference(this.checkedItemsLabelIds, items);
      this.clearSearch();
    },
    handleShown() {
      this.searchTerm = '';
      this.searchStarted = true;
    },
    setSearchTerm(searchTerm) {
      this.searchTerm = searchTerm;
    },
  },
};
</script>

<template>
  <gl-form id="epics-list-bulk-edit" class="gl-p-5" @submit.prevent="handleFormSubmitted">
    <gl-form-group :label="__('Labels')" label-for="bulk-edit-labels">
      <gl-collapsible-listbox
        ref="listbox"
        block
        :header-text="__('Select labels')"
        is-check-centered
        :items="listboxItems"
        multiple
        :no-results-text="s__('WorkItem|No matching results')"
        searchable
        :searching="isLoading"
        :selected="selectedItems"
        toggle-id="bulk-edit-labels"
        :toggle-text="toggleText"
        @search="setSearchTermDebounced"
        @select="handleSelect"
        @shown="handleShown"
      >
        <template #list-item="{ item }">
          <div class="gl-flex gl-items-center gl-gap-3 gl-break-anywhere">
            <span
              :style="{ background: item.color }"
              class="gl-border gl-h-3 gl-w-5 gl-shrink-0 gl-rounded-base gl-border-white"
            ></span>
            {{ item.text }}
          </div>
        </template>
        <template v-if="true" #footer>
          <div class="gl-border-t-1 gl-border-t-dropdown !gl-p-2 gl-border-t-solid">
            <gl-button
              class="!gl-mt-2 !gl-justify-start"
              block
              category="tertiary"
              :href="labelsManagePath"
              data-testid="manage-labels"
            >
              {{ manageLabelText }}
            </gl-button>
          </div>
        </template>
      </gl-collapsible-listbox>
    </gl-form-group>
  </gl-form>
</template>
