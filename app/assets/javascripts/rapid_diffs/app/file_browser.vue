<script>
import { mapState } from 'pinia';
import DiffsFileTree from '~/diffs/components/diffs_file_tree.vue';
import { DIFF_FILE_MOUNTED } from '~/rapid_diffs/dom_events';
import { useFileBrowser } from '~/diffs/stores/file_browser';

export default {
  name: 'FileBrowser',
  components: {
    DiffsFileTree,
  },
  props: {
    loadedFiles: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      currentLoadedFiles: { ...this.loadedFiles },
    };
  },
  computed: {
    ...mapState(useFileBrowser, ['fileBrowserVisible']),
  },
  created() {
    document.addEventListener(DIFF_FILE_MOUNTED, this.addLoadedFile);
  },
  beforeDestroy() {
    document.removeEventListener(DIFF_FILE_MOUNTED, this.addLoadedFile);
  },
  methods: {
    addLoadedFile({ target }) {
      this.currentLoadedFiles = { ...this.currentLoadedFiles, [target.id]: true };
    },
    clickFile(file) {
      this.$emit('clickFile', file);
    },
  },
};
</script>

<template>
  <diffs-file-tree
    v-if="fileBrowserVisible"
    :loaded-files="currentLoadedFiles"
    @clickFile="clickFile"
  />
</template>
