<script>
import { GlPopover, GlLoadingIcon, GlTooltipDirective, GlLink } from '@gitlab/ui';
import { n__, s__, sprintf } from '~/locale';
import WorkItemRelationshipPopoverMetadata from 'ee_else_ce/work_items/components/shared/work_item_relationship_popover_metadata.vue';
import WorkItemTypeIcon from '../work_item_type_icon.vue';

export default {
  components: {
    GlPopover,
    GlLoadingIcon,
    GlLink,
    WorkItemTypeIcon,
    WorkItemRelationshipPopoverMetadata,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    linkedWorkItems: {
      type: Array,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
    target: {
      type: String,
      required: true,
    },
    workItemFullPath: {
      type: String,
      required: true,
    },
    workItemWebUrl: {
      type: String,
      required: true,
    },
    loading: {
      type: Boolean,
      default: false,
      required: false,
    },
  },
  defaultDisplayLimit: 3,
  computed: {
    atLinkedItemsDisplayLimit() {
      return this.linkedWorkItems.length > this.$options.defaultDisplayLimit;
    },
    displayedIssuablesCount() {
      return this.atLinkedItemsDisplayLimit
        ? this.linkedWorkItems.length - this.$options.defaultDisplayLimit
        : this.linkedWorkItems.length;
    },
    moreItemsText() {
      return sprintf(
        n__(
          'WorkItem|+%{count} more item',
          'WorkItem|+%{count} more items',
          this.displayedIssuablesCount,
        ),
        {
          count: this.displayedIssuablesCount,
        },
      );
    },
  },
  cssClasses: ['gl-max-w-sm', 'gl-overflow-hidden'],
};
</script>

<template>
  <gl-popover :target="target" placement="top" triggers="click" :css-classes="$options.cssClasses">
    <template #title>
      <span class="gl-text-secondary">{{ title }}</span>
    </template>
    <template v-if="loading"><gl-loading-icon size="sm" /></template>

    <template v-else>
      <ul class="gl-mb-3 gl-flex gl-list-none gl-flex-col gl-gap-3 gl-p-0">
        <li
          v-for="{ workItem } in linkedWorkItems.slice(0, $options.defaultDisplayLimit)"
          :key="workItem.id"
        >
          <work-item-type-icon
            v-gl-tooltip
            class="gl-mr-1 gl-cursor-help"
            color-class="gl-text-secondary"
            :title="workItem.workItemType.name"
            :work-item-type="workItem.workItemType.name"
          />
          <gl-link
            :href="workItem.webUrl"
            class="gl-link gl-hyphens-auto gl-break-words gl-font-semibold gl-text-primary"
            @click.exact="$emit('click', $event)"
            @mouseover="$emit('mouseover')"
            @mouseout="$emit('mouseout')"
          >
            {{ workItem.title }}
          </gl-link>
          <work-item-relationship-popover-metadata
            :work-item="workItem"
            :work-item-full-path="workItemFullPath"
          />
        </li>
      </ul>
      <gl-link
        v-if="atLinkedItemsDisplayLimit"
        data-testid="more-related-items-link"
        :href="`${workItemWebUrl}#related-issues`"
        class="gl-mt-1 gl-text-sm !gl-text-blue-500"
        >{{ moreItemsText }}</gl-link
      >
    </template>
  </gl-popover>
</template>
