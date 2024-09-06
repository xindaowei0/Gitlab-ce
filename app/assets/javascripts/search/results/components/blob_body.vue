<script>
import BlobChunks from '~/search/results/components/blob_chunks.vue';
import { DEFAULT_SHOW_CHUNKS } from '~/search/results/constants';
import eventHub from '../event_hub';

export default {
  name: 'ZoektBlobResultsChunks',
  components: {
    BlobChunks,
  },
  props: {
    file: {
      type: Object,
      required: true,
    },
    position: {
      type: Number,
      required: true,
    },
  },
  data() {
    return {
      showMore: false,
    };
  },
  computed: {
    projectPathAndFilePath() {
      return `${this.file.projectPath}:${this.file.path}`;
    },
    codeTheme() {
      return gon.user_color_scheme || 'white';
    },
    dividerTheme() {
      switch (this.codeTheme) {
        case 'white':
          return 'gl-border-subtle';
        case 'black':
          return 'gl-border-alpha-light-36';
        case 'solarized-light':
          return 'gl-border-alpha-dark-36';
        case 'solarized-dark':
          return 'gl-border-alpha-light-8';
        case 'monokai':
          return 'gl-border-alpha-light-16';
        default:
          return 'gl-border-subtle';
      }
    },
  },
  mounted() {
    eventHub.$on('showMore', this.toggleShowMore);
  },
  destroyed() {
    eventHub.$off('showMore', this.toggleShowMore);
  },
  methods: {
    toggleShowMore({ id, state }) {
      if (id === this.projectPathAndFilePath) {
        this.showMore = state;
      }
    },
    chunksToShow(file) {
      if (this.showMore) {
        return file.chunks;
      }

      return file.chunks.slice(0, DEFAULT_SHOW_CHUNKS);
    },
  },
};
</script>

<template>
  <div>
    <div
      v-for="(chunk, index) in chunksToShow(file)"
      :key="`chunk${index}`"
      class="chunks-block code gl-border-b gl-rounded-none last:gl-border-0"
      :class="[codeTheme, dividerTheme]"
    >
      <blob-chunks
        :chunk="chunk"
        :blame-link="file.blameUrl"
        :file-url="file.fileUrl"
        :position="position"
      />
    </div>
  </div>
</template>
