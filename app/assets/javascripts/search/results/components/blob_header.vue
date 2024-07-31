<script>
import { GlLink } from '@gitlab/ui';
import ClipboardButton from '~/vue_shared/components/clipboard_button.vue';
import FileIcon from '~/vue_shared/components/file_icon.vue';
import { s__ } from '~/locale';
import { InternalEvents } from '~/tracking';

import { EVENT_CLICK_CLIPBOARD_BUTTON, EVENT_CLICK_HEADER_LINK } from '~/search/results/tracking';

const trackingMixin = InternalEvents.mixin();

export default {
  name: 'BlobHeader',
  components: {
    FileIcon,
    ClipboardButton,
    GlLink,
  },
  mixins: [trackingMixin],
  props: {
    filePath: {
      type: String,
      required: true,
    },
    projectPath: {
      type: String,
      required: false,
      default: '',
    },
    fileUrl: {
      type: String,
      required: false,
      default: '',
    },
  },
  i18n: {
    fileLink: s__('GlobalSearch|Open file in repository'),
  },
  computed: {
    gfmCopyText() {
      return `\`${this.filePath}\``;
    },
  },
  methods: {
    trackClipboardClick() {
      this.trackEvent(EVENT_CLICK_CLIPBOARD_BUTTON);
    },
    trackHeaderClick() {
      this.trackEvent(EVENT_CLICK_HEADER_LINK);
    },
  },
};
</script>
<template>
  <div class="file-header-content gl-flex gl-align-items-center gl-leading-1">
    <file-icon :file-name="filePath" :size="16" aria-hidden="true" css-classes="gl-mr-3" />

    <gl-link :href="fileUrl" :title="$options.i18n.fileLink" @click="trackHeaderClick">
      <template v-if="projectPath">
        <strong class="project-path-content" data-testid="project-path-content"
          >{{ projectPath }}:
        </strong>
      </template>

      <strong class="file-name-content" data-testid="file-name-content">{{ filePath }}</strong>
    </gl-link>
    <clipboard-button
      :text="filePath"
      :gfm="gfmCopyText"
      :title="__('Copy file path')"
      category="tertiary"
      css-class="gl-mr-2"
      @click="trackClipboardClick"
    />
  </div>
</template>
