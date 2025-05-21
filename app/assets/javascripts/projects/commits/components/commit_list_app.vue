<script>
import { GlKeysetPagination } from '@gitlab/ui';
import LocalStorageSync from '~/vue_shared/components/local_storage_sync.vue';
import PageSizeSelector from '~/vue_shared/components/page_size_selector.vue';
import CommitHeader from './commit_header.vue';
import CommitListItem from './commit_list_item.vue';
import { mockCommits } from './mock_data';

export default {
  name: 'CommitListApp',
  components: {
    PageSizeSelector,
    LocalStorageSync,
    CommitHeader,
    CommitListItem,
    GlKeysetPagination,
  },
  inject: ['projectId', 'currentRef', 'refType'],
  data() {
    return {
      commits: mockCommits,
    };
  },
  computed: {},
  methods: {
    fetchCommits() {},
    onRefChange() {},
    handleNextPage() {},
    handlePrevPage() {},
    handlePageSizeChange() {},
  },
};
</script>

<template>
  <!-- eslint-disable @gitlab/vue-require-i18n-strings -->
  <div class="gl-mt-5">
    <commit-header @search="fetchCommits" @ref-change="onRefChange" />
    <commit-list-item v-for="commit in commits" :key="commit.id" :commit="commit" />
    <div class="gl-relative gl-mt-6 gl-flex gl-w-full gl-justify-between md:!gl-justify-center">
      <gl-keyset-pagination has-next-page @next="handleNextPage" @prev="handlePrevPage" />
      <local-storage-sync
        :value="5"
        storage-key="commit_list_page_size"
        @input="handlePageSizeChange"
      >
        <page-size-selector
          :value="20"
          class="gl-relative gl-right-0 md:gl-absolute"
          @input="handlePageSizeChange"
        />
      </local-storage-sync>
    </div>
  </div>
</template>
