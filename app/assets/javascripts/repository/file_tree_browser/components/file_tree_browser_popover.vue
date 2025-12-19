<script>
import { GlBadge, GlPopover } from '@gitlab/ui';

const SHOW_DELAY = 500;
const DISMISS_TIMEOUT = 6000;

export default {
  name: 'FileTreeBrowserPopover',
  components: { GlBadge, GlPopover },
  props: {
    targetElement: {
      type: HTMLElement,
      required: true,
    },
    shouldShow: {
      type: Boolean,
      required: true,
    },
  },
  emits: ['dismiss'],
  data() {
    return {
      show: false,
    };
  },
  watch: {
    shouldShow(newVal) {
      if (newVal) {
        this.initializePopover();
      }
    },
  },
  mounted() {
    if (this.shouldShow) {
      this.initializePopover();
    }
  },
  beforeDestroy() {
    if (this.popoverShowTimeout) {
      clearTimeout(this.popoverShowTimeout);
    }
    if (this.popoverDismissTimeout) {
      clearTimeout(this.popoverDismissTimeout);
    }
    this.removeTargetHoverListener();
  },
  methods: {
    initializePopover() {
      this.popoverShowTimeout = setTimeout(() => {
        this.show = true;
      }, SHOW_DELAY);

      this.attachTargetHoverListener();

      this.popoverDismissTimeout = setTimeout(() => {
        this.show = false;
      }, DISMISS_TIMEOUT);
    },
    attachTargetHoverListener() {
      if (this.targetElement) {
        this.onTargetHover = () => {
          this.show = false;
        };
        this.targetElement.addEventListener('mouseenter', this.onTargetHover);
      }
    },
    removeTargetHoverListener() {
      if (this.targetElement && this.onTargetHover) {
        this.targetElement.removeEventListener('mouseenter', this.onTargetHover);
      }
    },
  },
};
</script>

<template>
  <gl-popover
    v-if="shouldShow"
    :show="show"
    :show-close-button="true"
    placement="bottom"
    boundary="viewport"
    :target="targetElement"
    triggers="manual"
    @hidden="$emit('dismiss')"
  >
    <template #title>
      <div class="gl-flex gl-items-center gl-justify-between gl-gap-3">
        {{ __('File tree navigation') }}
        <gl-badge variant="info" size="small" target="_blank">
          {{ __('New') }}
        </gl-badge>
      </div>
    </template>
    <template #default>
      <p class="gl-mb-0">
        {{ __('Browse your repository files and folders with the tree view sidebar.') }}
      </p>
    </template>
  </gl-popover>
</template>
