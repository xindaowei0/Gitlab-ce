<script>
import { GlTooltipDirective, GlIcon } from '@gitlab/ui';
import GlSafeHtmlDirective from '~/vue_shared/directives/safe_html';

export default {
  name: 'BlobChunks',
  components: {
    GlIcon,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
    SafeHtml: GlSafeHtmlDirective,
  },
  i18n: {
  },
  props: {
    chunk: {
      type: Object,
      required: true,
    },
    blameLink: {
      type: String,
      required: false,
      default: '',
    },
  },
  data() {
    return {
    };
  },
  computed: {
  },
  methods: {
  },
};
</script>

<template>
  <div id="search-blob-content" class="file-content code js-syntax-highlight">
    <div class="blob-content" data-blob-id="" data-path="" data-highlight-line="">
      <div  v-for="line in chunk.lines" :key="line.lineNumber" class="line_holder code-search-line gl-display-flex">
        <div class="line-numbers">
          <div class="gl-display-flex">
            <span class="diff-line-num gl-pl-3">
              <a
                v-gl-tooltip
                :href="`${blameLink}#L${line.lineNumber}`"
                :title="__('View blame')"
                class="js-navigation-open"
                @click="trackClick(line.lineNumber)"
              ><gl-icon name="git" /></a>
            </span>
            <span class="diff-line-num flex-grow-1 gl-pr-3">
              <a :href="`${blameLink}#L${line.lineNumber}`" class="gl-display-flex! gl-align-items-center gl-justify-content-end">{{ line.lineNumber }}</a>
            </span>
          </div>
        </div>
        <pre class="code highlight flex-grow-1">
          <code>
            <span v-safe-html="line.richText" class="line hll"></span>
          </code>
        </pre>
      </div>
    </div>
  </div>
</template>
