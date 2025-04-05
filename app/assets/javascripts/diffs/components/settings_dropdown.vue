<script>
import {
  GlCollapsibleListbox,
  GlFormCheckbox,
  GlTooltip,
  GlBadge,
  GlTooltipDirective,
} from '@gitlab/ui';
import { __ } from '~/locale';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { PARALLEL_DIFF_VIEW_TYPE, INLINE_DIFF_VIEW_TYPE } from '../constants';
import { SETTINGS_DROPDOWN } from '../i18n';

export default {
  i18n: SETTINGS_DROPDOWN,
  toggleId: 'js-show-diff-settings',
  components: {
    GlCollapsibleListbox,
    GlFormCheckbox,
    GlTooltip,
    GlBadge,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [glFeatureFlagsMixin()],
  props: {
    showWhitespace: {
      type: Boolean,
      required: true,
    },
    diffViewType: {
      type: String,
      required: true,
    },
    viewDiffsFileByFile: {
      type: Boolean,
      required: true,
    },
    rapidDiffsEnabled: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  methods: {
    tooltipTarget() {
      return document.querySelector(`.${this.$options.toggleId}`);
    },
  },
  diffViewTypeOptions: [
    {
      text: __('Side-by-side'),
      value: PARALLEL_DIFF_VIEW_TYPE,
    },
    {
      text: __('Inline'),
      value: INLINE_DIFF_VIEW_TYPE,
    },
  ],
};
</script>

<template>
  <div>
    <gl-collapsible-listbox
      :selected="diffViewType"
      :toggle-class="$options.toggleId"
      icon="preferences"
      :text="$options.i18n.preferences"
      text-sr-only
      :aria-label="$options.i18n.preferences"
      :header-text="__('Compare changes')"
      :items="$options.diffViewTypeOptions"
      @select="$emit('updateDiffViewType', $event)"
    >
      <template #footer>
        <div class="gl-border-t gl-px-4 gl-pb-2 gl-pt-4">
          <gl-form-checkbox
            data-testid="show-whitespace"
            class="gl-mb-2"
            :checked="showWhitespace"
            @input="$emit('toggleWhitespace', $event)"
          >
            {{ $options.i18n.whitespace }}
          </gl-form-checkbox>
          <gl-form-checkbox
            data-testid="file-by-file"
            class="gl-mb-0"
            :checked="viewDiffsFileByFile"
            @input="$emit('toggleFileByFile', $event)"
          >
            {{ $options.i18n.fileByFile }}
          </gl-form-checkbox>
          <gl-form-checkbox
            v-if="glFeatures.rapidDiffs"
            data-testid="rapid-diffs-toggle"
            class="gl-mt-2"
            :checked="rapidDiffsEnabled"
            @input="$emit('toggleRapidDiffs')"
          >
            <span class="-gl-mt-2 gl-inline-flex gl-items-center">
              {{ $options.i18n.rapidDiffs }}
              <gl-badge
                v-gl-tooltip="$options.i18n.rapidDiffsTitle"
                class="gl-ml-2"
                variant="info"
                >{{ $options.i18n.new }}</gl-badge
              >
            </span>
          </gl-form-checkbox>
        </div>
      </template>
    </gl-collapsible-listbox>
    <gl-tooltip :target="tooltipTarget" triggers="hover">
      {{ $options.i18n.preferences }}
    </gl-tooltip>
  </div>
</template>
