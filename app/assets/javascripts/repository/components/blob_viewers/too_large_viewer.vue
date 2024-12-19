<script>
import { GlSprintf, GlLink } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  components: { GlSprintf, GlLink },
  props: {
    blob: {
      type: Object,
      required: true,
    },
  },
  i18n: {
    header: __('The file could not be displayed because it is too large.'),
    collapsedDescription: __(
      'You can either %{rawLinkStart}view the raw file%{rawLinkEnd} or %{downloadLinkStart}download it%{downloadLinkEnd}.',
    ),
    tooLargeDescription: __('You can %{linkStart}download it%{linkEnd}.'),
  },
  computed: {
    blobViewer() {
      return this.blob.richViewer || this.blob.simpleViewer;
    },
    isCollapsed() {
      return this.blobViewer?.renderError === 'collapsed';
    },
    isTooLarge() {
      return this.blobViewer?.tooLarge;
    },
    filePath() {
      return this.blob.externalStorageUrl || this.blob.rawPath;
    },
    fileName() {
      return this.blob.name;
    },
    description() {
      return this.isCollapsed
        ? this.$options.i18n.collapsedDescription
        : this.$options.i18n.tooLargeDescription;
    },
  },
};
</script>

<template>
  <div class="text-center p-6">
    {{ $options.i18n.header }}

    <gl-sprintf v-if="isCollapsed" :message="description">
      <template #rawLink="{ content }">
        <gl-link :href="filePath" rel="nofollow" target="_blank">{{ content }}</gl-link>
      </template>
      <template #downloadLink="{ content }">
        <gl-link :href="filePath" rel="nofollow" target="_blank" :download="fileName">{{
          content
        }}</gl-link>
      </template>
    </gl-sprintf>

    <gl-sprintf v-else-if="isTooLarge" :message="description">
      <template #link="{ content }">
        <gl-link :href="filePath" rel="nofollow" :download="fileName" target="_blank">{{
          content
        }}</gl-link>
      </template>
    </gl-sprintf>
  </div>
</template>
