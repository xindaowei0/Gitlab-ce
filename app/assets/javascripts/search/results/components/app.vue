<script>
// eslint-disable-next-line no-restricted-imports
import { mapState, mapGetters } from 'vuex';
import { __, s__ } from '~/locale';
import { createAlert } from '~/alert';
import getBlobSearchQuery from '~/search/graphql/blob_search_zoekt.query.graphql';
import { SCOPE_BLOB, SEARCH_TYPE_ZOEKT } from '~/search/sidebar/constants/index';
import ZoektBlobResults from '~/search/results/components/zoekt_blob_results.vue';
import StatusBar from '~/search/results/components/status_bar.vue';

import { DEFAULT_FETCH_CHUNKS } from '~/search/results/constants';

export default {
  name: 'GlobalSearchResultsApp',
  i18n: {
    headerText: __('Search results'),
    blobDataFetchError: s__(
      'GlobalSearch|Could not load search results. Please refresh the page to try again.',
    ),
  },
  components: {
    ZoektBlobResults,
    StatusBar,
  },
  data() {
    return {
      hasError: false,
      blobSearch: {},
      hasResults: true,
    };
  },
  apollo: {
    blobSearch: {
      query() {
        return getBlobSearchQuery;
      },
      errorPolicy: 'none',
      variables() {
        return {
          search: this.query.search,
          groupId: this.query.group_id && `gid://gitlab/Group/${this.query.group_id}`,
          projectId: this.query.project_id && `gid://gitlab/Project/${this.query.project_id}`,
          page: this.currentPage,
          chunkCount: DEFAULT_FETCH_CHUNKS,
          regex: this.query.regex ? JSON.parse(this.query.regex) : false,
        };
      },
      result({ data }) {
        this.blobSearch = data?.blobSearch;
        this.hasError = false;
        this.hasResults = data?.blobSearch?.files?.length > 0;
      },
      debounce: 500,
      error(error) {
        this.hasError = true;
        this.hasResults = false;
        createAlert({
          message: this.$options.i18n.blobDataFetchError,
          captureError: true,
          error,
        });
      },
    },
  },
  computed: {
    ...mapState(['searchType', 'query']),
    ...mapGetters(['currentScope']),
    currentPage() {
      return this.query?.page ? parseInt(this.query?.page, 10) : 1;
    },
    isBlobScope() {
      return this.currentScope === SCOPE_BLOB;
    },
    isZoektSearch() {
      return this.searchType === SEARCH_TYPE_ZOEKT;
    },
    isLoading() {
      return this.$apollo.queries.blobSearch.loading;
    },
  },
};
</script>

<template>
  <section>
    <status-bar
      v-if="isBlobScope && isZoektSearch"
      :blob-search="blobSearch"
      :has-error="hasError"
      :has-results="hasResults"
      :is-loading="isLoading"
    />
    <zoekt-blob-results
      v-if="isBlobScope && isZoektSearch"
      :blob-search="blobSearch"
      :has-error="hasError"
      :has-results="hasResults"
      :is-loading="isLoading"
    />
  </section>
</template>
