<script>
import { mapState } from 'pinia';
import { MountingPortal } from 'portal-vue';
import { GlDrawer } from '@gitlab/ui';
import DiffsFileTree from '~/diffs/components/diffs_file_tree.vue';
import { useDiffsList } from '~/rapid_diffs/stores/diffs_list';
import { useFileBrowser } from '~/diffs/stores/file_browser';
import { useDiffsView } from '~/rapid_diffs/stores/diffs_view';
import { useLegacyDiffs } from '~/diffs/stores/legacy_diffs';

export default {
  name: 'FileBrowserDrawer',
  components: {
    MountingPortal,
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
  data() {
    return {
      openedOnce: false,
    };
  },
  computed: {
    ...mapState(useDiffsView, ['totalFilesCount']),
    ...mapState(useDiffsList, ['loadedFiles']),
    ...mapState(useFileBrowser, ['fileBrowserDrawerVisible']),
  },
  watch: {
    fileBrowserDrawerVisible() {
      this.openedOnce = true;
    },
  },
  methods: {
    clickFile(file) {
      this.$emit('clickFile', file);
      this.close();
    },
    toggleFolder(path) {
      useLegacyDiffs().toggleTreeOpen(path);
    },
    close() {
      useFileBrowser().setFileBrowserDrawerVisibility(false);
    },
  },
};
</script>

<template>
  <mounting-portal append mount-to="#js-drawer-container">
    <gl-drawer v-show="fileBrowserDrawerVisible" :open="openedOnce" :z-index="9999" @close="close">
      <diffs-file-tree
        class="diffs-tree-drawer"
        :loaded-files="loadedFiles"
        :total-files-count="totalFilesCount"
        :group-blobs-list-items="groupBlobsListItems"
        @clickFile="clickFile"
        @toggleFolder="toggleFolder"
      />
    </gl-drawer>
  </mounting-portal>
</template>
