<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { cloneDeep } from 'lodash';
// import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { __, s__ } from '~/locale';
import { isScopedLabel } from '~/lib/utils/common_utils';
import { createAlert } from '~/alert';
import updateWorkItemMutation from '../../graphql/update_work_item.mutation.graphql';
import {
  STATE_OPEN,
  WIDGET_TYPE_HIERARCHY,
  WORK_ITEM_TYPE_VALUE_OBJECTIVE,
  WORK_ITEM_TYPE_VALUE_TASK,
} from '../../constants';
import getWorkItemTreeQuery from '../../graphql/work_item_tree.query.graphql';
import WorkItemLinkChildContents from '../shared/work_item_link_child_contents.vue';

export default {
  name: 'WorkItemLinkChild',
  components: {
    GlButton,
    WorkItemChildrenWrapper: () => import('./work_item_children_wrapper.vue'),
    WorkItemLinkChildContents,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    canUpdate: {
      type: Boolean,
      required: true,
    },
    issuableGid: {
      type: String,
      required: true,
    },
    childItem: {
      type: Object,
      required: true,
    },
    hasIndirectChildren: {
      type: Boolean,
      required: false,
      default: true,
    },
    workItemType: {
      type: String,
      required: false,
      default: '',
    },
    showLabels: {
      type: Boolean,
      required: false,
      default: true,
    },
    workItemFullPath: {
      type: String,
      required: false,
      default: '',
    },
    isTopLevel: {
      type: Boolean,
      required: false,
      default: false,
    },
    allowedChildTypes: {
      type: Array,
      required: false,
      default: () => [],
    },
    rootWorkItemId: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      isExpanded: false,
      children: [],
      isLoadingChildren: false,
      activeToast: null,
      childrenBeforeRemoval: [],
      hasChildren: false,
    };
  },
  computed: {
    canHaveChildren() {
      return this.workItemType === WORK_ITEM_TYPE_VALUE_OBJECTIVE;
    },
    isItemOpen() {
      return this.childItem.state === STATE_OPEN;
    },
    childItemType() {
      return this.childItem.workItemType.name;
    },
    iconClass() {
      if (this.childItemType === WORK_ITEM_TYPE_VALUE_TASK) {
        return this.isItemOpen ? 'gl-text-green-500' : 'gl-text-blue-500';
      }
      return '';
    },
    stateTimestamp() {
      return this.isItemOpen ? this.childItem.createdAt : this.childItem.closedAt;
    },
    stateTimestampTypeText() {
      return this.isItemOpen ? __('Created') : __('Closed');
    },
    chevronType() {
      return this.isExpanded ? 'chevron-down' : 'chevron-right';
    },
    chevronTooltip() {
      return this.isExpanded ? __('Collapse') : __('Expand');
    },
    childItemClass() {
      return {
        'gl-ml-5': !this.hasChildren,
        'gl-ml-0!': this.hasChildren || (!this.hasIndirectChildren && this.isTopLevel),
      };
    },
    showChildrenDropzone() {
      return !this.hasChildren && this.allowedChildTypes.length > 0;
    },
  },
  watch: {
    childItem: {
      handler(val) {
        this.hasChildren = this.getWidgetByType(val, WIDGET_TYPE_HIERARCHY)?.hasChildren;
      },
      immediate: true,
    },
    children(val) {
      this.hasChildren = val?.length > 0;
    },
  },
  methods: {
    toggleItem() {
      this.isExpanded = !this.isExpanded;
      if (this.children.length === 0 && this.hasChildren) {
        this.fetchChildren();
      }
    },
    getWidgetByType(workItem, widgetType) {
      return workItem?.widgets?.find((widget) => widget.type === widgetType);
    },
    async fetchChildren() {
      this.isLoadingChildren = true;
      this.$apollo.addSmartQuery('children', {
        query: getWorkItemTreeQuery,
        variables: {
          id: this.childItem.id,
        },
        update: (data) =>
          this.getWidgetByType(data?.workItem, WIDGET_TYPE_HIERARCHY).children.nodes,
        error(error) {
          this.isExpanded = !this.isExpanded;
          createAlert({
            message: s__('Hierarchy|Something went wrong while fetching children.'),
            captureError: true,
            error,
          });
        },
        result() {
          this.isLoadingChildren = false;
        },
      });
    },
    showScopedLabel(label) {
      return isScopedLabel(label) && this.allowsScopedLabels;
    },
    // async removeChild({ id }) {
    //   this.cloneChildren();
    //   this.isLoadingChildren = true;

    //   try {
    //     const { data } = await this.updateWorkItem(id, null);
    //     if (!data?.workItemUpdate?.errors?.length) {
    //       this.filterRemovedChild(id);

    //       this.activeToast = this.$toast.show(s__('WorkItem|Child removed'), {
    //         action: {
    //           text: s__('WorkItem|Undo'),
    //           onClick: this.undoChildRemoval.bind(this, id),
    //         },
    //       });
    //     }
    //   } catch (error) {
    //     this.showAlert(s__('WorkItem|Something went wrong while removing child.'), error);
    //     Sentry.captureException(error);
    //     this.restoreChildren();
    //   } finally {
    //     this.isLoadingChildren = false;
    //   }
    // },
    // async undoChildRemoval(childId) {
    //   this.isLoadingChildren = true;
    //   try {
    //     const { data } = await this.updateWorkItem(childId, this.childItem.id);
    //     if (!data?.workItemUpdate?.errors?.length) {
    //       this.activeToast?.hide();
    //       this.restoreChildren();
    //     }
    //   } catch (error) {
    //     this.showAlert(s__('WorkItem|Something went wrong while undoing child removal.'), error);
    //     Sentry.captureException(error);
    //   } finally {
    //     this.activeToast?.hide();
    //     this.childrenBeforeRemoval = [];
    //     this.isLoadingChildren = false;
    //   }
    // },
    async updateWorkItem(childId, parentId) {
      return this.$apollo.mutate({
        mutation: updateWorkItemMutation,
        variables: { input: { id: childId, hierarchyWidget: { parentId } } },
      });
    },
    cloneChildren() {
      this.childrenBeforeRemoval = cloneDeep(this.children);
    },
    filterRemovedChild(childId) {
      this.children = this.children.filter(({ id }) => id !== childId);
    },
    restoreChildren() {
      this.children = [...this.childrenBeforeRemoval];
    },
    showAlert(message, error) {
      createAlert({
        message,
        captureError: true,
        error,
      });
    },
  },
};
</script>

<template>
  <li class="tree-item gl-p-0! gl-border-bottom-0!">
    <div class="gl-display-flex gl-align-items-flex-start">
      <gl-button
        v-if="hasChildren"
        v-gl-tooltip.hover
        :title="chevronTooltip"
        :aria-label="chevronTooltip"
        :icon="chevronType"
        category="tertiary"
        size="small"
        :loading="isLoadingChildren"
        class="gl-px-0! gl-py-3!"
        data-testid="expand-child"
        @click="toggleItem"
      />
      <work-item-link-child-contents
        :child-item="childItem"
        :can-update="canUpdate"
        :class="childItemClass"
        :parent-work-item-id="issuableGid"
        :work-item-type="workItemType"
        :show-labels="showLabels"
        :work-item-full-path="workItemFullPath"
        @click="$emit('click', $event)"
        @removeChild="$emit('removeChild', childItem)"
      />
      <div>
        <span>{{ childItem.id }}</span>
        <span>{{ childItem.iid }}</span>
      </div>
    </div>
    <work-item-children-wrapper
      v-if="isExpanded || showChildrenDropzone"
      class="!gl-ml-6"
      data-testid="tree-children"
      :can-update="canUpdate"
      :work-item-id="issuableGid"
      :work-item-iid="childItem.iid"
      :work-item-type="workItemType"
      :children="children"
      :show-labels="showLabels"
      :full-path="workItemFullPath"
      :is-top-level="false"
      :root-work-item-id="rootWorkItemId"
      @removeChild="$emit('removeChild', childItem)"
      @click="$emit('click', $event)"
    />
  </li>
</template>
