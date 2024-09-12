<script>
import { GlModalDirective, GlTooltipDirective, GlIcon } from '@gitlab/ui';
import { __, s__, sprintf } from '~/locale';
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
  },
  i18n: {
    searchBtnText: __('Search or go to…'),
    searchKbdHelp: sprintf(
      s__('GlobalSearch|Type %{kbdOpen}/%{kbdClose} to search'),
      { kbdOpen: '<kbd>', kbdClose: '</kbd>' },
      false,
    ),
  },
  directives: {
    GlTooltip: GlTooltipDirective,
    GlModal: GlModalDirective,
  },
  mixins: [glFeatureFlagsMixin(), trackingMixin],
  data() {
    return {
      searchTooltip: this.$options.i18n.searchKbdHelp,
      isNarrowScreen: false,
    };
  },
  mounted() {
    this.isNarrowScreen = isNarrowScreen(this.$refs.buttonRoot);
    isNarrowScreenAddListener(this.$refs.buttonRoot, this.handleNarrowScreenChange);
  },
  beforeDestroy() {
    isNarrowScreenRemoveListener(this.$refs.buttonRoot, this.handleNarrowScreenChange);
  },
  methods: {
    handleNarrowScreenChange({ matches }) {
      this.isNarrowScreen = matches;
    },
    hideSearchTooltip() {
      this.searchTooltip = '';
    },
    showSearchTooltip() {
      this.searchTooltip = this.$options.i18n.searchKbdHelp;
    },
  },
};
</script>

<template>
  <div v-if="glFeatures.searchButtonTopRight" ref="buttonRoot">
    <button
      id="super-sidebar-search"
      v-gl-tooltip.bottom.html="searchTooltip"
      v-gl-modal="$options.SEARCH_MODAL_ID"
      class="user-bar-button gl-bg-gray-20 gl-w-full gl-rounded-base gl-border-none gl-py-3 gl-leading-1 gl-text-gray-900"
      :class="isNarrowScreen ? 'gl-bg-transparent' : 'gl-bg-gray-20'"
      :aria-label="isNarrowScreen ? $options.i18n.searchBtnText : ''"
      data-testid="super-sidebar-search-button"
      @click="trackEvent('click_search_button_to_activate_command_palette')"
    >
      <gl-icon name="search" />
      <span v-if="!isNarrowScreen">{{ $options.i18n.searchBtnText }}</span>
    </button>
    <search-modal @shown="hideSearchTooltip" @hidden="showSearchTooltip" />
  </div>
</template>
