<script>
import { GlBadge, GlLink, GlLoadingIcon } from '@gitlab/ui';
import { __ } from '~/locale';
import SafeHtml from '~/vue_shared/directives/safe_html';
import HelpPopover from '~/vue_shared/components/help_popover.vue';
import StatusIcon from '~/vue_merge_request_widget/components/widget/status_icon.vue';
import ActionButtons from '~/vue_merge_request_widget/components/widget/action_buttons.vue';
import { EXTENSION_ICONS } from '~/vue_merge_request_widget/constants';

export default {
  name: 'Report',
  components: {
    GlBadge,
    GlLink,
    GlLoadingIcon,
    HelpPopover,
    StatusIcon,
    ActionButtons,
  },
  directives: {
    SafeHtml,
  },
  props: {
    summary: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    statusIconName: {
      type: String,
      required: false,
      default: 'neutral',
      validator: (value) => Object.keys(EXTENSION_ICONS).includes(value),
    },
    sections: {
      type: Array,
      required: false,
      default: () => [],
    },
    content: {
      type: Array,
      required: false,
      default: () => [],
    },
    actionButtons: {
      type: Array,
      required: false,
      default: () => [],
    },
    helpPopover: {
      type: Object,
      required: false,
      default: null,
    },
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
    loadingText: {
      type: String,
      required: false,
      default: __('Loading'),
    },
    summaryError: {
      type: String,
      required: false,
      default: null,
    },
    contentError: {
      type: String,
      required: false,
      default: null,
    },
  },
  computed: {
    hasActionButtons() {
      return this.actionButtons.length > 0;
    },
    hasSummaryError() {
      return Boolean(this.summaryError);
    },
    hasContentError() {
      return Boolean(this.contentError);
    },
    displayStatusIcon() {
      if (this.hasSummaryError) {
        return EXTENSION_ICONS.failed;
      }
      return this.statusIconName;
    },
    hasSections() {
      return this.sections.length > 0;
    },
    hasContent() {
      return this.content.length > 0;
    },
  },
  i18n: {
    learnMore: __('Learn more'),
  },
  EXTENSION_ICONS,
};
</script>

<template>
  <section class="media-section" data-testid="report">
    <!-- Header -->
    <div class="gl-flex gl-px-5 gl-py-4">
      <status-icon
        :level="1"
        :icon-name="displayStatusIcon"
        :is-loading="isLoading"
        name="Report"
      />
      <div class="media-body gl-flex !gl-flex-row gl-self-center">
        <div class="gl-grow">
          <span v-if="hasSummaryError">{{ summaryError }}</span>
          <span v-else-if="summary.title" v-safe-html="summary.title"></span>
        </div>
        <div class="gl-flex">
          <help-popover
            v-if="helpPopover"
            icon="information-o"
            :options="helpPopover.options"
            :class="{ 'gl-mr-3': hasActionButtons }"
          >
            <template v-if="helpPopover.content">
              <p
                v-if="helpPopover.content.text"
                v-safe-html="helpPopover.content.text"
                class="gl-mb-0"
              ></p>
              <gl-link
                v-if="helpPopover.content.learnMorePath"
                :href="helpPopover.content.learnMorePath"
                target="_blank"
                class="gl-text-sm"
              >{{ $options.i18n.learnMore }}</gl-link>
            </template>
          </help-popover>
          <action-buttons
            v-if="hasActionButtons"
            :tertiary-buttons="actionButtons"
          />
        </div>
      </div>
    </div>

    <!-- Loading state -->
    <div v-if="isLoading" class="gl-border-t gl-border-t-section gl-p-5 gl-text-center">
      <gl-loading-icon size="sm" inline /> {{ loadingText }}
    </div>

    <!-- Content error state -->
    <div v-else-if="hasContentError" class="gl-border-t gl-border-t-section gl-py-3 gl-pl-7">
      <div class="gl-flex gl-items-baseline">
        <status-icon
          :level="2"
          :icon-name="$options.EXTENSION_ICONS.failed"
          name="ReportContentError"
        />
        <span>{{ contentError }}</span>
      </div>
    </div>

    <!-- Content sections (for License Compliance style - grouped with headers) -->
    <div v-else-if="!hasSummaryError && hasSections" class="gl-border-t gl-border-t-section">
      <div v-for="section in sections" :key="section.header" class="gl-flex gl-border-t gl-border-t-section gl-py-3 gl-pl-7">
        <div class="gl-w-full gl-min-w-0">
          <!-- Section header -->
          <div class="gl-mb-2">
            <strong class="gl-block">{{ section.header }}</strong>
            <span v-if="section.text" class="gl-block gl-text-secondary">{{ section.text }}</span>
          </div>

          <!-- Section items -->
          <div
            v-for="(item, index) in section.children"
            :key="item.id || item.link?.text || index"
            class="gl-flex gl-items-baseline gl-border-t gl-border-t-section gl-py-3"
            :class="{ 'gl-border-t-0': index === 0 }"
          >
            <status-icon
              v-if="item.icon"
              :level="2"
              :icon-name="item.icon.name"
              name="ReportItem"
            />
            <div class="gl-flex gl-grow gl-items-baseline">
              <div>
                <gl-link v-if="item.link" :href="item.link.href">{{ item.link.text }}</gl-link>
                <p
                  v-if="item.supportingText"
                  v-safe-html="item.supportingText"
                  class="gl-mb-0 gl-text-secondary"
                ></p>
              </div>
            </div>
            <action-buttons
              v-if="item.actions?.length"
              :tertiary-buttons="item.actions"
              class="gl-ml-auto gl-pl-3"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Flat content (for Code Quality style - no section headers) -->
    <div v-else-if="!hasSummaryError && hasContent" class="gl-border-t gl-border-t-section">
      <div
        v-for="(item, index) in content"
        :key="item.id || index"
        class="gl-flex gl-items-baseline gl-border-t gl-border-t-section gl-py-3 gl-pl-7"
        :class="{ 'gl-border-t-0': index === 0 }"
      >
        <status-icon
          v-if="item.icon"
          :level="2"
          :icon-name="item.icon.name"
          name="ReportItem"
        />
        <div class="gl-flex gl-grow gl-items-baseline">
          <div>
            <span v-if="item.text" v-safe-html="item.text" class="gl-mr-1"></span>
            <gl-link v-if="item.link" :href="item.link.href">{{ item.link.text }}</gl-link>
            <p
              v-if="item.supportingText"
              v-safe-html="item.supportingText"
              class="gl-mb-0 gl-text-secondary"
            ></p>
          </div>
          <gl-badge
            v-if="item.badge"
            :variant="item.badge.variant || 'neutral'"
            class="gl-ml-2"
          >{{ item.badge.text }}</gl-badge>
        </div>
        <action-buttons
          v-if="item.actions?.length"
          :tertiary-buttons="item.actions"
          class="gl-ml-auto gl-pl-3"
        />
      </div>
    </div>
  </section>
</template>
