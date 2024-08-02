<script>
// eslint-disable-next-line no-restricted-imports
import { mapActions, mapGetters, mapState } from 'vuex';
import { setUrlParams, visitUrl } from '~/lib/utils/url_utility';
import PreviewItem from './preview_item.vue';

export default {
  components: {
    PreviewItem,
  },
  computed: {
    ...mapState('diffs', ['viewDiffsFileByFile']),
    ...mapGetters('batchComments', ['draftsCount', 'sortedDrafts']),
    ...mapGetters(['getNoteableData']),
    listItems() {
      const sortedDraftCount = this.sortedDrafts.length - 1;
      return this.sortedDrafts.map((item, index) => ({
        last: index === sortedDraftCount,
        ...item,
      }));
    },
  },
  methods: {
    ...mapActions('diffs', ['goToFile']),
    ...mapActions('batchComments', ['scrollToDraft']),
    isOnLatestDiff(draft) {
      return draft.position?.head_sha === this.getNoteableData.diff_head_sha;
    },
    async onClickDraft(draft) {
      if (this.viewDiffsFileByFile) {
        await this.goToFile({ path: draft.file_path });
      }

      if (draft.position && !this.isOnLatestDiff(draft)) {
        const url = new URL(setUrlParams({ commit_id: draft.position.head_sha }));
        url.hash = `note_${draft.id}`;
        visitUrl(url.toString());
      } else {
        await this.scrollToDraft(draft);
      }
    },
  },
};
</script>

<template>
  <div class="!gl-py-0">
    <h5 class="gl-mt-0 gl-mb-3 gl-leading-24">
      {{ n__('%d pending comment', '%d pending comments', listItems.length) }}
    </h5>
    <preview-item
      v-for="item in listItems"
      :key="item.id"
      :draft="item"
      :is-last="item.last"
      @click="onClickDraft"
    />
  </div>
</template>
