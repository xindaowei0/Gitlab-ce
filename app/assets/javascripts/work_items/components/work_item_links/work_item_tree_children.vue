<script>
import { GlButton, GlLoadingIcon } from '@gitlab/ui';

export default {
  components: {
    GlButton,
    GlLoadingIcon,
    WorkItemLinkChild: () => import('./work_item_link_child.vue'),
  },
  props: {
    workItemType: {
      type: String,
      required: true,
    },
    workItemId: {
      type: String,
      required: true,
    },
    workItemIid: {
      type: String,
      required: true,
    },
    children: {
      type: Array,
      required: false,
      default: () => [],
    },
    canUpdate: {
      type: Boolean,
      required: false,
      default: false,
    },
    showLabels: {
      type: Boolean,
      required: false,
      default: true,
    },
    hasNextPage: {
      type: Boolean,
      required: false,
      default: false,
    },
    fetchNextPageInProgress: {
      type: Boolean,
      required: false,
      default: false,
    },
    workItemFullPath: {
      type: String,
      required: false,
      default: '',
    },
  },
  methods: {
    onClick(event, child) {
      // To avoid incorrect work item to be bubbled up
      // Assign the correct child item
      if (!event.childItem) {
        Object.assign(event, { childItem: child });
      }
      this.$emit('click', event);
    },
  },
};
</script>

<template>
  <div class="gl-ml-6" data-testid="tree-children">
    <work-item-link-child
      v-for="child in children"
      :key="child.id"
      :can-update="canUpdate"
      :issuable-gid="workItemId"
      :child-item="child"
      :work-item-type="workItemType"
      :show-labels="showLabels"
      :work-item-iid="workItemIid"
      :work-item-full-path="workItemFullPath"
      @removeChild="$emit('removeChild', $event)"
      @click="onClick($event, child)"
    />
    <div v-if="hasNextPage" class="!gl-pt-0 !gl-pb-0 gl-flex gl-justify-center">
      <gl-button
        v-if="!fetchNextPageInProgress"
        category="tertiary"
        variant="confirm"
        @click="$emit('fetchNextPage', workItemIid)"
        >{{ s__('WorkItem|Load more') }}</gl-button
      >
      <gl-loading-icon v-else size="md" />
    </div>
  </div>
</template>
