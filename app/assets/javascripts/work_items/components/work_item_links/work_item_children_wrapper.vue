<script>
import { GlLoadingIcon, GlButton } from '@gitlab/ui';
import produce from 'immer';
import Draggable from 'vuedraggable';
import * as Sentry from '~/sentry/sentry_browser_wrapper';

import { isLoggedIn } from '~/lib/utils/common_utils';
import { DEFAULT_DEBOUNCE_AND_THROTTLE_MS } from '~/lib/utils/constants';
import { s__ } from '~/locale';
import { defaultSortableOptions, DRAG_DELAY } from '~/sortable/constants';

import {
  WORK_ITEM_TYPE_VALUE_OBJECTIVE,
  DEFAULT_PAGE_SIZE_CHILD_ITEMS,
  WORK_ITEMS_TREE_TEXT_MAP,
  WIDGET_TYPE_HIERARCHY,
} from '../../constants';
import { findHierarchyWidgets, findHierarchyWidgetChildren } from '../../utils';
import workItemWidgetHierarchyItems from '../../graphql/work_item_hierarchy.query.graphql';
import reorderWorkItem from '../../graphql/reorder_work_item.mutation.graphql';
import updateWorkItemMutation from '../../graphql/update_work_item.mutation.graphql';
import groupWorkItemByIidQuery from '../../graphql/group_work_item_by_iid.query.graphql';
import workItemByIidQuery from '../../graphql/work_item_by_iid.query.graphql';
import WorkItemLinkChild from './work_item_link_child.vue';

export default {
  WORK_ITEMS_TREE_TEXT_MAP,
  components: {
    GlLoadingIcon,
    GlButton,
    WorkItemLinkChild,
  },
  inject: ['isGroup'],
  props: {
    fullPath: {
      type: String,
      required: true,
    },
    workItemType: {
      type: String,
      required: false,
      default: '',
    },
    workItemId: {
      type: String,
      required: true,
    },
    workItemIid: {
      type: String,
      required: false,
      default: null,
    },
    addFormShown: {
      type: Boolean,
      required: true,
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
    emptyMessage: {
      type: String,
      required: false,
      default: '',
    },
  },
  data() {
    return {
      prefetchedWorkItem: null,
      fetchNextPageInProgress: false,
      hierarchyWidget: {},
    };
  },
  apollo: {
    hierarchyWidget: {
      query: workItemWidgetHierarchyItems,
      variables() {
        return {
          fullPath: this.fullPath,
          iid: this.workItemIid,
          pageSize: DEFAULT_PAGE_SIZE_CHILD_ITEMS,
          endCursor: '',
        };
      },
      skip() {
        return !this.workItemIid;
      },
      update({ workspace = {} }) {
        const { hasChildren, children } =
          workspace.workItem.widgets?.find((widget) => widget.type === WIDGET_TYPE_HIERARCHY) || {};
        return {
          pageInfo: children.pageInfo,
          count: children.count,
          nodes: children.nodes,
          hasChildren,
        };
      },
    },
  },
  computed: {
    canReorder() {
      return isLoggedIn() && this.canUpdate;
    },
    treeRootWrapper() {
      return this.canReorder ? Draggable : 'ul';
    },
    treeRootOptions() {
      const options = {
        ...defaultSortableOptions,
        fallbackOnBody: false,
        group: 'sortable-container',
        tag: 'ul',
        'data-parent-id': this.workItemId,
        value: this.children,
        delay: DRAG_DELAY,
        delayOnTouchOnly: true,
      };

      return this.canReorder ? options : {};
    },
    hasIndirectChildren() {
      return this.children
        .map((child) => findHierarchyWidgets(child.widgets) || {})
        .some((hierarchy) => hierarchy.hasChildren);
    },
    widgetContentsLoading() {
      return this.$apollo.queries.hierarchyWidget.loading;
    },
    children() {
      return this.hierarchyWidget.nodes || [];
    },
    hasNextPage() {
      return Boolean(this.hierarchyWidget.pageInfo?.hasNextPage);
    },
    endCursor() {
      return this.hierarchyWidget.pageInfo?.endCursor || '';
    },
    showEmptyState() {
      return !this.widgetContentsLoading && this.children.length === 0 && !this.addFormShown;
    },
  },
  methods: {
    async removeChild(child) {
      try {
        const { data } = await this.$apollo.mutate({
          mutation: updateWorkItemMutation,
          variables: { input: { id: child.id, hierarchyWidget: { parentId: null } } },
          update: (cache) => {
            const queryArgs = {
              query: workItemWidgetHierarchyItems,
              variables: {
                fullPath: this.fullPath,
                iid: this.workItemIid,
              },
            };
            const sourceData = cache.readQuery(queryArgs);

            if (!sourceData) {
              return;
            }

            cache.writeQuery({
              ...queryArgs,
              data: produce(sourceData, (draftState) => {
                const children = findHierarchyWidgetChildren(draftState.workspace?.workItem);
                const index = children.findIndex((c) => c.id === child.id);
                if (index >= 0) children.splice(index, 1);
              }),
            });
          },
        });

        if (data.workItemUpdate.errors.length) {
          throw new Error(data.workItemUpdate.errors);
        }

        this.$toast.show(s__('WorkItem|Child removed'), {
          action: {
            text: s__('WorkItem|Undo'),
            onClick: (_, toast) => {
              this.undoChildRemoval(child);
              toast.hide();
            },
          },
        });
      } catch (error) {
        this.$emit('error', s__('WorkItem|Something went wrong while removing child.'));
        Sentry.captureException(error);
      }
    },
    async undoChildRemoval(child) {
      try {
        const { data } = await this.$apollo.mutate({
          mutation: updateWorkItemMutation,
          variables: { input: { id: child.id, hierarchyWidget: { parentId: this.workItemId } } },
          update: (cache) => {
            const queryArgs = {
              query: workItemWidgetHierarchyItems,
              variables: { fullPath: this.fullPath, iid: this.workItemIid },
            };
            const sourceData = cache.readQuery(queryArgs);

            if (!sourceData) {
              return;
            }

            cache.writeQuery({
              ...queryArgs,
              data: produce(sourceData, (draftState) => {
                const existingChild = findHierarchyWidgetChildren(
                  draftState.workspace?.workItem,
                ).find((c) => c.id === child?.id);
                if (!existingChild) {
                  findHierarchyWidgetChildren(draftState.workspace?.workItem).push(child);
                }
              }),
            });
          },
        });

        if (data.workItemUpdate.errors.length) {
          throw new Error(data.workItemUpdate.errors);
        }

        this.$toast.show(s__('WorkItem|Child removal reverted'));
      } catch (error) {
        this.$emit('error', s__('WorkItem|Something went wrong while undoing child removal.'));
        Sentry.captureException(error);
      }
    },
    async fetchNextPage() {
      if (this.hasNextPage && !this.fetchNextPageInProgress) {
        this.fetchNextPageInProgress = true;
        try {
          await this.$apollo.queries.hierarchyWidget.fetchMore({
            variables: {
              endCursor: this.endCursor,
            },
          });
        } finally {
          this.fetchNextPageInProgress = false;
        }
      }
    },
    addWorkItemQuery({ iid }) {
      this.$apollo.addSmartQuery('prefetchedWorkItem', {
        query: this.isGroup ? groupWorkItemByIidQuery : workItemByIidQuery,
        variables: {
          fullPath: this.fullPath,
          iid,
        },
        update(data) {
          return data.workspace.workItem;
        },
      });
    },
    prefetchWorkItem({ iid }) {
      if (this.workItemType !== WORK_ITEM_TYPE_VALUE_OBJECTIVE) {
        this.prefetch = setTimeout(
          () => this.addWorkItemQuery({ iid }),
          DEFAULT_DEBOUNCE_AND_THROTTLE_MS,
        );
      }
    },
    clearPrefetching() {
      if (this.prefetch) {
        clearTimeout(this.prefetch);
      }
    },
    getReorderParams({ oldIndex, newIndex }) {
      let relativePosition;

      // adjacentWorkItemId is always the item that's at the position
      // where target was moved.
      const adjacentWorkItemId = this.children[newIndex].id;

      if (newIndex === 0) {
        // If newIndex is `0`, item was moved to the top.
        // Adjacent reference will be the one which is currently at the top,
        // and it's relative position with respect to target's new position is `BEFORE`.
        relativePosition = 'BEFORE';
      } else if (newIndex === this.children.length - 1) {
        // If newIndex is last position in list, item was moved to the bottom.
        // Adjacent reference will be the one which is currently at the bottom,
        // and it's relative position with respect to target's new position is `AFTER`.
        relativePosition = 'AFTER';
      } else if (oldIndex < newIndex) {
        // If newIndex is neither top nor bottom, it was moved somewhere in the middle.
        // Adjacent reference will be the one which is currently at that position,

        // when the item is moved down, the newIndex is after the adjacent reference.
        relativePosition = 'AFTER';
      } else {
        // when the item is moved up, the newIndex is before the adjacent reference.
        relativePosition = 'BEFORE';
      }

      return {
        relativePosition,
        adjacentWorkItemId,
      };
    },
    handleDragOnEnd(params) {
      const { oldIndex, newIndex } = params;

      if (oldIndex === newIndex) return;

      const targetItem = this.children[oldIndex];

      const updatedChildren = this.children.slice();
      updatedChildren.splice(oldIndex, 1);
      updatedChildren.splice(newIndex, 0, targetItem);

      this.$apollo
        .mutate({
          mutation: reorderWorkItem,
          variables: {
            input: {
              id: targetItem.id,
              hierarchyWidget: this.getReorderParams({ oldIndex, newIndex }),
            },
          },
          update: (store) => {
            store.updateQuery(
              {
                query: workItemWidgetHierarchyItems,
                variables: {
                  fullPath: this.fullPath,
                  iid: this.workItemIid,
                },
              },
              (sourceData) =>
                produce(sourceData, (draftData) => {
                  const { widgets } = draftData.workspace.workItem;
                  const hierarchyWidget = findHierarchyWidgets(widgets);
                  hierarchyWidget.children.nodes = updatedChildren;
                }),
            );
          },
          optimisticResponse: {
            workItemUpdate: {
              __typename: 'WorkItemUpdatePayload',
              errors: [],
            },
          },
        })
        .then(
          ({
            data: {
              workItemUpdate: { errors },
            },
          }) => {
            if (errors?.length) {
              throw new Error(errors[0]);
            }
          },
        )
        .catch((error) => {
          this.$emit('error', error.message);
          Sentry.captureException(error);
        });
    },
  },
};
</script>

<template>
  <component
    :is="treeRootWrapper"
    v-bind="treeRootOptions"
    class="content-list"
    :class="{ 'gl-cursor-grab sortable-container': canReorder }"
    @end="handleDragOnEnd"
  >
    <work-item-link-child
      v-for="child in children"
      :key="child.id"
      :can-update="canUpdate"
      :issuable-gid="workItemId"
      :child-item="child"
      :confidential="child.confidential"
      :work-item-iid="workItemIid"
      :work-item-type="workItemType"
      :has-indirect-children="hasIndirectChildren"
      :show-labels="showLabels"
      :work-item-full-path="fullPath"
      is-top-level
      @mouseover="prefetchWorkItem(child)"
      @mouseout="clearPrefetching"
      @removeChild="removeChild"
      @click="$emit('show-modal', { event: $event, child: $event.childItem || child })"
    />
    <div v-if="showEmptyState" data-testid="tree-empty">
      <p class="gl-new-card-empty">
        {{ emptyMessage }}
      </p>
    </div>
    <gl-loading-icon v-if="widgetContentsLoading && !fetchNextPageInProgress" size="md" />
    <div v-if="hasNextPage" class="!gl-pt-0 !gl-pb-0 gl-flex gl-justify-center">
      <gl-button
        v-if="!fetchNextPageInProgress"
        category="tertiary"
        variant="confirm"
        @click="fetchNextPage"
        >{{ s__('WorkItem|Load more') }}</gl-button
      >
      <gl-loading-icon v-else size="md" />
    </div>
  </component>
</template>
