<script>
import { GlSprintf, GlLink } from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapState, mapGetters, mapActions } from 'vuex';
import { s__ } from '~/locale';
import RefSelector from '~/ref/components/ref_selector.vue';
import { REF_FIELD_NAME } from '~/search/results/constants';
import { getBaseURL, setUrlParams, visitUrl } from '~/lib/utils/url_utility';

export default {
  name: 'GlobalSearchStatusBar',
  i18n: {
    statusSimple: s__(
      'GlobalSearch|Showing %{filesFrom} - %{filesTo} of %{filesTotal} files with total of %{resultsTotal} code results for %{term}',
    ),
    statusGroup: s__(
      'GlobalSearch|Showing %{filesFrom} - %{filesTo} of %{filesTotal} files with total of %{resultsTotal} code results for %{term} in group %{groupNameLink}',
    ),
    statusProject: s__(
      'GlobalSearch|Showing %{filesFrom} - %{filesTo} of %{filesTotal} files with total of %{resultsTotal} code results for %{term} in %{branchDropdown} of %{ProjectWithGroupPathLink}',
    ),
  },
  components: {
    GlSprintf,
    GlLink,
    RefSelector,
  },
  props: {
    blobSearch: {
      type: Object,
      required: true,
    },
    hasError: {
      type: Boolean,
      required: true,
    },
    hasResults: {
      type: Boolean,
      required: true,
    },
    isLoading: {
      type: Boolean,
      required: true,
    },
  },
  computed: {
    ...mapState(['query', 'groupInitialJson', 'projectInitialJson', 'repositoryRef']),
    ...mapGetters(['currentScope']),
    currentPage() {
      return this.query.page ? parseInt(this.query.page, 10) : 1;
    },
    filesPerPage() {
      return this.blobSearch.perPage;
    },
    allFilesResults() {
      return this.blobSearch.fileCount;
    },
    showingFilesFrom() {
      return this.filesPerPage * (this.currentPage - 1) + 1;
    },
    showingFilesTo() {
      return Math.min(this.filesPerPage * this.currentPage, this.allFilesResults);
    },
    resultsTotal() {
      return this.blobSearch.matchCount;
    },
    showBar() {
      return this.hasResults && !this.hasError && !this.isLoading;
    },
    getBaseURL() {
      return getBaseURL();
    },
  },
  methods: {
    ...mapActions(['setQuery']),
    handleInput(selected) {
      visitUrl(setUrlParams({ ...this.query, [REF_FIELD_NAME]: selected }));
    },
  },
};
</script>

<template>
  <div
    v-if="showBar"
    class="search-results-status sm:gl-flex gl-items-center gl-items-start gl-my-4"
  >
    <gl-sprintf v-if="!query.project_id && !query.group_id" :message="$options.i18n.statusSimple">
      <template #filesFrom> {{ showingFilesFrom }} </template>
      <template #filesTo> {{ showingFilesTo }} </template>
      <template #filesTotal> {{ allFilesResults }} </template>
      <template #term
        >&nbsp;<code>{{ query.search }}</code
        >&nbsp;</template
      >
      <template #resultsTotal> {{ resultsTotal }} </template>
    </gl-sprintf>

    <gl-sprintf v-if="!query.project_id && query.group_id" :message="$options.i18n.statusGroup">
      <template #filesFrom> {{ showingFilesFrom }} </template>
      <template #filesTo> {{ showingFilesTo }} </template>
      <template #filesTotal> {{ allFilesResults }} </template>
      <template #term
        >&nbsp;<code>{{ query.search }}</code
        >&nbsp;</template
      >
      <template #resultsTotal> {{ resultsTotal }} </template>
      <template #groupNameLink
        >&nbsp;<gl-link :href="`${getBaseURL}/${groupInitialJson.name}`">{{
          groupInitialJson.full_name
        }}</gl-link
        >&nbsp;</template
      >
    </gl-sprintf>

    <gl-sprintf v-if="query.project_id" :message="$options.i18n.statusProject">
      <template #filesFrom> {{ showingFilesFrom }} </template>
      <template #filesTo> {{ showingFilesTo }} </template>
      <template #filesTotal> {{ allFilesResults }} </template>
      <template #term
        >&nbsp;<code>{{ query.search }}</code
        >&nbsp;</template
      >
      <template #resultsTotal> {{ resultsTotal }} </template>
      <template #branchDropdown
        >&nbsp;<ref-selector
          :project-id="projectInitialJson.id"
          :value="repositoryRef"
          @input="handleInput"
        />&nbsp;</template
      >
      <template #ProjectWithGroupPathLink
        >&nbsp;<gl-link
          :href="`${getBaseURL}/${groupInitialJson.name}/${projectInitialJson.name}`"
          >{{ projectInitialJson.name_with_namespace }}</gl-link
        >&nbsp;</template
      >
    </gl-sprintf>

    <!-- Showing 1 - 20 of 1074 code results for  test  -->
  </div>
</template>
