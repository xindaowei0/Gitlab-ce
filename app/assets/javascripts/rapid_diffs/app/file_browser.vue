<script>
import { mapState } from 'pinia';
import { GlDrawer } from '@gitlab/ui';
import DiffsFileTree from '~/diffs/components/diffs_file_tree.vue';
import { useDiffsList } from '~/rapid_diffs/stores/diffs_list';
import { useFileBrowser } from '~/diffs/stores/file_browser';
import { useDiffsView } from '~/rapid_diffs/stores/diffs_view';
import { useLegacyDiffs } from '~/diffs/stores/legacy_diffs';
import DiffAppControls from '~/diffs/components/diff_app_controls.vue';

export default {
  name: 'FileBrowser',
  components: {
    DiffAppControls,
    DiffsFileTree,
    GlDrawer,
  },
  props: {
    groupBlobsListItems: {
      type: Boolean,
      required: false,
      default: true,
    },
  },
  computed: {
    ...mapState(useDiffsView, ['totalFilesCount']),
    ...mapState(useDiffsList, ['loadedFiles']),
    ...mapState(useFileBrowser, ['fileBrowserVisible']),
    ...mapState(useDiffsList, ['isLoading', 'isEmpty']),
    ...mapState(useDiffsView, [
      'showWhitespace',
      'viewType',
      'fileByFileMode',
      'singleFileMode',
      'diffsStats',
    ]),
    isMobile() {
      return true;
    },
  },
  methods: {
    clickFile(file) {
      this.$emit('clickFile', file);
      useFileBrowser().setFileBrowserVisibility(false);
    },
    toggleFolder(path) {
      useLegacyDiffs().toggleTreeOpen(path);
    },
    hide() {
      useFileBrowser().setFileBrowserVisibility(false);
    },
  },
};
</script>

<template>
  <gl-drawer v-if="isMobile" :open="fileBrowserVisible" :style="{ zIndex: '999' }" @close="hide">
    <diff-app-controls
      class="gl-fixed gl-right-4 gl-top-4 gl-z-9999 !gl-border-0 !gl-p-0"
      :view-diffs-file-by-file="false"
      :added-lines="diffsStats?.addedLines"
      :removed-lines="diffsStats?.removedLines"
      :diffs-count="diffsStats?.diffsCount"
      :diff-view-type="viewType"
      :show-whitespace="showWhitespace"
      :has-changes="!isEmpty"
      :file-by-file-supported="false"
    />
    <diffs-file-tree
      floating-resize
      :loaded-files="loadedFiles"
      :total-files-count="totalFilesCount"
      :group-blobs-list-items="groupBlobsListItems"
      @clickFile="clickFile"
      @toggleFolder="toggleFolder"
    />
  </gl-drawer>
  <diffs-file-tree
    v-else-if="fileBrowserVisible"
    floating-resize
    :loaded-files="loadedFiles"
    :total-files-count="totalFilesCount"
    :group-blobs-list-items="groupBlobsListItems"
    @clickFile="clickFile"
    @toggleFolder="toggleFolder"
  />
</template>
