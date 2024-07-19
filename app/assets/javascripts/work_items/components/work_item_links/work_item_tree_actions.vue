<script>
import {
  GlDisclosureDropdown,
  GlDisclosureDropdownItem,
  GlTooltipDirective,
  GlLink,
  GlToggle,
} from '@gitlab/ui';
import { s__ } from '~/locale';
import { workItemRoadmapPath } from '../../utils';
import { I18N_WORK_ITEM_SHOW_LABELS, I18N_WORK_ITEM_SHOW_CLOSED_ITEMS } from '../../constants';

export default {
  i18n: {
    moreActions: s__('WorkItem|More actions'),
    showLabelsLabel: I18N_WORK_ITEM_SHOW_LABELS,
    toggleClosedItemsLabel: I18N_WORK_ITEM_SHOW_CLOSED_ITEMS,
  },
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlLink,
    GlToggle,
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
    showLabels: {
      type: Boolean,
      required: true,
    },
    isShowingClosedItems: {
      type: Boolean,
      required: true,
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
    workItemRoadmapHref() {
      return workItemRoadmapPath(this.fullPath, this.workItemIid);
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
      @shown="showDropdown"
      @hidden="hideDropdown"
    >
      <gl-disclosure-dropdown-item>
        <template #list-item>
          <gl-toggle
            :value="showLabels"
            :label="$options.i18n.showLabelsLabel"
            data-testid="work-items-toggle-show-labels"
            class="work-item-dropdown-toggle"
            label-position="left"
            @change="$emit('toggle-show-labels', $event)"
          />
        </template>
      </gl-disclosure-dropdown-item>

      <gl-disclosure-dropdown-item>
        <template #list-item>
          <gl-toggle
            :value="isShowingClosedItems"
            :label="$options.i18n.toggleClosedItemsLabel"
            data-testid="work-items-toggle-closed-items"
            class="work-item-dropdown-toggle"
            label-position="left"
            @change="$emit('toggle-closed-items')"
          />
        </template>
      </gl-disclosure-dropdown-item>

      <gl-disclosure-dropdown-item>
        <template #list-item>
          <gl-link :href="workItemRoadmapHref">
            {{ s__('WorkItem|View on a roadmap') }}
          </gl-link>
        </template>
      </gl-disclosure-dropdown-item>
    </gl-disclosure-dropdown>
  </div>
</template>
