<script>
import { GlBreadcrumb } from '@gitlab/ui';
import { joinPaths } from '~/lib/utils/url_utility';
import RefSelector from '~/ref/components/ref_selector.vue';
import FilteredSearchBar from '~/vue_shared/components/filtered_search_bar/filtered_search_bar_root.vue';
import { mockCrumbs, mockTokens } from './mock_data';

export default {
  name: 'CommitHeader',
  components: {
    FilteredSearchBar,
    RefSelector,
    GlBreadcrumb,
  },
  inject: ['projectId', 'projectPath', 'currentRef', 'refType', 'currentPath', 'sortOptions'],
  data() {
    return {
      initialFilterValue: [],
      initialSortBy: 'CREATED_DATE_DESC',
    };
  },
  computed: {
    refSelectorQueryParams() {
      return {
        sort: 'updated_desc',
      };
    },
    refSelectorValue() {
      return this.refType ? joinPaths('refs', this.refType, this.currentRef) : this.currentRef;
    },
    directoryName() {
      return this.currentPath
        ? this.currentPath.split('/').pop()
        : this.projectPath.split('/').pop();
    },
    crumbs() {
      return mockCrumbs;
    },
    currentDirectoryPath() {
      const splitPath = this.currentPath.split('/').filter((p) => p);
      return joinPaths(...splitPath);
    },
    tokens() {
      return mockTokens;
    },
  },
  methods: {
    onRefChange(selectedRef) {
      this.$emit('ref-change', selectedRef);
    },
    handleFilter(value) {
      this.$emit('search', value);
    },
    handleSort() {},
  },
};
</script>

<template>
  <div>
    <div class="gl-mb-2 gl-flex gl-flex-wrap gl-gap-5">
      <div class="gl-mr-2">
        <ref-selector
          data-testid="ref-dropdown-container"
          :project-id="projectId"
          :value="refSelectorValue"
          use-symbolic-ref-names
          :query-params="refSelectorQueryParams"
          @input="onRefChange"
        />
      </div>

      <gl-breadcrumb :items="crumbs" :data-current-path="currentDirectoryPath" size="md" />
    </div>

    <div class="gl-my-5">
      <h1 class="gl-text-size-h1">{{ directoryName }}</h1>
    </div>

    <div class="gl-my-5">
      <filtered-search-bar
        namespace="commits"
        :tokens="tokens"
        recent-searches-storage-key="commits"
        search-input-placeholder="Search or filter commits..."
        :initial-filter-value="initialFilterValue"
        :initial-sort-by="initialSortBy"
        :sort-options="sortOptions"
        @onFilter="handleFilter"
        @onSort="handleSort"
      />
    </div>
  </div>
</template>
