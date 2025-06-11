<script>
import { GlModalDirective, GlIcon, GlButton } from '@gitlab/ui';
import { s__ } from '~/locale';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { InternalEvents } from '~/tracking';
import {
  isNarrowScreen,
  isNarrowScreenAddListener,
  isNarrowScreenRemoveListener,
} from '~/lib/utils/css_utils';
import { SEARCH_MODAL_ID } from '../constants';
import SearchModal from './global_search.vue';

const trackingMixin = InternalEvents.mixin();

export default {
  SEARCH_MODAL_ID,
  components: {
    GlIcon,
    SearchModal,
    GlButton,
  },
  i18n: {
    searchKbdHelp: s__('GlobalSearch|Search or go to… (or use the / keyboard shortcut)'),
    searchBtnText: s__('GlobalSearch|Search...'),
  },
  directives: {
    GlModal: GlModalDirective,
  },
  mixins: [glFeatureFlagsMixin(), trackingMixin],
  data() {
    return {
      isNarrowScreen: false,
    };
  },
  mounted() {
    this.isNarrowScreen = isNarrowScreen();
    isNarrowScreenAddListener(this.handleNarrowScreenChange);
  },
  beforeDestroy() {
    isNarrowScreenRemoveListener(this.handleNarrowScreenChange);
  },
  methods: {
    handleNarrowScreenChange({ matches }) {
      this.isNarrowScreen = matches;
    },
  },
};
</script>

<template>
  <div class="gl-grow">
    <gl-button
      id="super-sidebar-search"
      v-gl-modal="$options.SEARCH_MODAL_ID"
      class="user-bar-button gl-w-full !gl-rounded-lg !gl-px-3 !gl-py-1"
      button-text-classes="gl-flex gl-gap-3 gl-w-full !gl-py-3"
      :aria-label="$options.i18n.searchKbdHelp"
      data-testid="super-sidebar-search-button"
      @click="trackEvent('click_search_button_to_activate_command_palette', { label: 'top_right' })"
    >
      <gl-icon name="search" class="gl-text-subtle" />
      <span class="gl-grow gl-text-left gl-text-subtle">{{ $options.i18n.searchBtnText }}</span>
      <gl-icon name="quick-actions" class="gl-text-subtle" />
    </gl-button>
    <search-modal />
  </div>
</template>
