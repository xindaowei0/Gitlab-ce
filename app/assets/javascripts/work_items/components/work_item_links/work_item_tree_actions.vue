<script>
import {
  GlDisclosureDropdown,
  GlTooltipDirective,
  GlDisclosureDropdownItem,
  GlToggle,
  GlLink,
} from '@gitlab/ui';
import { s__ } from '~/locale';
import { workItemRoadmapPath } from '../../utils';
import { WORK_ITEM_TYPE_ENUM_EPIC, I18N_WORK_ITEM_SHOW_LABELS } from '../../constants';

export default {
  i18n: {
    moreActions: s__('WorkItem|More actions'),
    showLabelsLabel: I18N_WORK_ITEM_SHOW_LABELS,
  },
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlToggle,
    GlLink,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    workItemIid: {
      type: String,
      required: true,
    },
    fullPath: {
      type: String,
      required: true,
    },
    workItemType: {
      type: String,
      required: true,
    },
    showLabels: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      isDropdownVisible: false,
    };
  },
  computed: {
    tooltipText() {
      return !this.isDropdownVisible ? this.$options.i18n.moreActions : '';
    },
    workItemRoadmapPathHref() {
      return workItemRoadmapPath(this.fullPath, this.workItemIid);
    },
    /**
     * Based on the type of work item, should the actions menu be rendered?
     *
     * Currently only renders on `epic` work items
     */
    shouldShowViewRoadMapAction() {
      return this.workItemType.toUpperCase() === WORK_ITEM_TYPE_ENUM_EPIC;
    },
  },
  methods: {
    showDropdown() {
      this.isDropdownVisible = true;
    },
    hideDropdown() {
      this.isDropdownVisible = false;
    },
  },
};
</script>
<template>
  <div>
    <gl-disclosure-dropdown
      ref="workItemsMoreActions"
      v-gl-tooltip="tooltipText"
      icon="ellipsis_v"
      text-sr-only
      :toggle-text="$options.i18n.moreActions"
      size="small"
      category="tertiary"
      no-caret
      placement="bottom-end"
      :auto-close="false"
      @shown="showDropdown"
      @hidden="hideDropdown"
    >
      <gl-disclosure-dropdown-item
        class="work-item-dropdown-toggle"
        data-testid="work-items-dropdown-show-labels"
        tabindex="-1"
        @action="$emit('toggle-show-labels')"
      >
        <template #list-item>
          <gl-toggle
            :value="showLabels"
            :label="$options.i18n.showLabelsLabel"
            data-testid="work-items-toggle-show-labels"
            label-position="left"
            class="gl-display-flex gl-justify-between gl-w-full"
          />
        </template>
      </gl-disclosure-dropdown-item>

      <gl-disclosure-dropdown-item
        v-if="shouldShowViewRoadMapAction"
        class="work-item-dropdown-toggle"
        tabindex="-1"
      >
        <template #list-item>
          <gl-link
            :href="workItemRoadmapPathHref"
            class="!gl-no-underline gl-text-gray-900! gl-display-flex gl-justify-content-start gl-w-full"
          >
            {{ s__('WorkItem|View on a roadmap') }}
          </gl-link>
        </template>
      </gl-disclosure-dropdown-item>
    </gl-disclosure-dropdown>
  </div>
</template>
