<script>
import { GlLoadingIcon, GlCard } from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapState } from 'vuex';
import { createAlert } from '~/alert';
import { __, s__ } from '~/locale';
import getBlobSearchQuery from '~/search/graphql/blob_search_zoekt.query.graphql';
import BlobHeader from '~/search/results/components/blob_header.vue';
import BlobFooter from '~/search/results/components/blob_footer.vue';
import BlobChunks from '~/search/results/components/blob_chunks.vue';

export default {
  name: 'ZoektBlobResults',
  components: {
    GlLoadingIcon,
    GlCard,
    BlobHeader,
    BlobFooter,
    BlobChunks,
  },
  i18n: {
    headerText: __('Search results'),
    blobDataFetchError: s__(
      'GlobalSearch|Could not load search results. Please refresh the page to try again.',
    ),
  },
  apollo: {
    blobSearch: {
      query() {
        return getBlobSearchQuery
      },
      variables() {
        return {
          search: this.query.search,
          groupId: this.query.group_id && `gid://gitlab/Group/${this.query.group_id}`,
          projectId: this.query.project_id && `gid://gitlab/Project/${this.query.project_id}`
        };
      },
      error(error) {
        createAlert({
          message: this.$options.i18n.blobDataFetchError,
          captureError: true,
          error,
        });
      },
    },
  },
  computed: {
    ...mapState(['query']),
    isLoading() {
      return this.$apollo.queries.blobSearch.loading;
    },
  },
  methods: {
    hasMore(file) {
      return file.matchCountTotal - file.matchCount;
    }
  },
};
</script>

<template>
  <div>
    <gl-loading-icon v-if="isLoading" size="sm" />
    <div v-if="!isLoading" class="gl-relative">
      <gl-card
        v-for="file in blobSearch?.files"
        id="fileHolder"
        :key="file.projectPath + file.path"
        class="file-result-holder gl-my-3 file-holder"
        header-class="gl-new-card-header file-title"
        footer-class="gl-new-card-footer"
        body-class="gl-p-0"
      >
        <template #header>
          <blob-header
            :file-path="file.path"
            :project-path="file.projectPath"
          />
        </template>
        <div v-for="(chunk, index) in file.chunks" :key="`chunk${index}`" class="chunks-block gl-border-slate-400 gl-border-b last:gl-border-0">
          <blob-chunks :chunk="chunk" :blame-link="file.blameUrl" />
        </div>

        <template v-if="hasMore(file)" #footer>
          <blob-footer :match-count-total="file.matchCountTotal" :match-count="file.matchCount" />
        </template>

      </gl-card>
    </div>
  </div>
</template>
