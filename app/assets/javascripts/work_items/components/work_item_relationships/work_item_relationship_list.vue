<script>
import DraggableList from 'vuedraggable';

import { isLoggedIn } from '~/lib/utils/common_utils';
import { ESC_KEY_CODE } from '~/lib/utils/keycodes';
import { defaultSortableOptions, DRAG_DELAY } from '~/sortable/constants';

import WorkItemLinkChildContents from '../shared/work_item_link_child_contents.vue';

import UpdateMixin from './mixins/update_mixin';

export default {
  components: {
    DraggableList,
    WorkItemLinkChildContents,
  },
  mixins: [UpdateMixin],
  props: {
    parentWorkItemId: {
      type: String,
      required: true,
    },
    parentWorkItemIid: {
      type: String,
      required: true,
    },
    linkedItems: {
      type: Array,
      required: false,
      default: () => [],
    },
    relationshipType: {
      type: String,
      required: true,
    },
    heading: {
      type: String,
      required: true,
    },
    canUpdate: {
      type: Boolean,
      required: true,
    },
    showLabels: {
      type: Boolean,
      required: false,
      default: true,
    },
    workItemFullPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      dragCancelled: false,
      updateInProgress: false,
    };
  },
  computed: {
    canReorder() {
      return isLoggedIn() && this.canUpdate;
    },
    listRootComponent() {
      return this.canReorder ? DraggableList : 'ul';
    },
    listOptions() {
      return {
        ...defaultSortableOptions,
        fallbackOnBody: false,
        group: 'work-item-linked-items',
        tag: 'ul',
        value: this.linkedItems,
        delay: DRAG_DELAY,
        delayOnTouchOnly: true,
        'data-relationship-type': this.relationshipType,
      };
    },
  },
  methods: {
    handleKeyUp(e) {
      if (e.keyCode === ESC_KEY_CODE) {
        this.dragCancelled = true;
        // Sortable.js internally listens for `mouseup` event on document
        // to register drop event, see https://github.com/SortableJS/Sortable/blob/master/src/Sortable.js#L625
        // We need to manually trigger it to simulate cancel behaviour as VueDraggable doesn't
        // natively support it, see https://github.com/SortableJS/Vue.Draggable/issues/968.
        document.dispatchEvent(new Event('mouseup'));
      }
    },
    handleDragStart({ to }) {
      document.body.classList.add('is-dragging');
      this.dragCancelled = false;

      // Attach listener to detect `ESC` key press to cancel drag.
      document.addEventListener('keyup', this.handleKeyUp.bind(this));

      // Ignore click events originating from anchor elements on the next event loop
      // Firefox fires a click event on anchor elements inside the draggable item.
      const ignoreClickEvent = (event) => event.preventDefault();
      to.addEventListener('click', ignoreClickEvent, { capture: true, once: true });

      setTimeout(() => to.removeEventListener('click', ignoreClickEvent), 1);
    },
    /**
     * Prevent dropping an item in between the list as reordering is not supported.
     */
    handleMove({ from, to, related, willInsertAfter }) {
      if (from.dataset.relationshipType !== to.dataset.relationshipType) {
        return related === to.children[0] && !willInsertAfter;
      }
      return false;
    },
    async handleDragEnd({ from, to, item }) {
      const fromRelationshipType = from.dataset.relationshipType;
      const toRelationshipType = to.dataset.relationshipType;
      const { workItemId } = item.dataset;

      document.body.classList.remove('is-dragging');

      // Detach listener as soon as drag ends.
      document.removeEventListener('keyup', this.handleKeyUp.bind(this));
      // Drag was cancelled, prevent moving.
      if (this.dragCancelled) return;
      // Relationship type didn't change, prevent moving.
      if (fromRelationshipType === toRelationshipType) return;

      // TODO run `removeLinkedItemsMutation` and then run `addLinkedItemsMutation`
      // We can replace these two requests with `updateLinkedItemMutation` in future.
      try {
        await this.removeLinkedItem({
          isRelationshipTypeChange: true,
          parentId: this.parentWorkItemId,
          parentIid: this.parentWorkItemIid,
          workItemFullPath: this.workItemFullPath,
          workItemId,
        });
        await this.addLinkedItem({
          isRelationshipTypeChange: true,
          relationshipType: toRelationshipType,
          parentId: this.parentWorkItemId,
          parentIid: this.parentWorkItemIid,
          workItemFullPath: this.workItemFullPath,
          workItemId,
        });
      } catch (e) {
        // eslint-disable-next-line no-console
        console.error(e);
      }
    },
  },
};
</script>
<template>
  <div data-testid="work-item-linked-items-list">
    <h3
      v-if="heading"
      data-testid="work-items-list-heading"
      class="gl-mx-5 gl-mb-2 gl-mt-4 gl-text-sm gl-font-semibold gl-text-subtle"
    >
      {{ heading }}
    </h3>
    <div class="work-items-list-body">
      <component
        :is="listRootComponent"
        v-bind="listOptions"
        ref="list"
        class="work-items-list content-list"
        :class="{
          'sortable-container gl-cursor-grab': canReorder,
          'disabled-content': updateInProgress,
        }"
        :sort="false"
        :move="handleMove"
        @start="handleDragStart"
        @end="handleDragEnd"
      >
        <li
          v-for="linkedItem in linkedItems"
          :key="linkedItem.workItem.id"
          :data-work-item-id="linkedItem.workItem.id"
          class="linked-item !-gl-mx-3 !gl-border-b-0 !gl-py-0"
        >
          <work-item-link-child-contents
            :child-item="linkedItem.workItem"
            :can-update="canUpdate"
            :show-labels="showLabels"
            :work-item-full-path="workItemFullPath"
            @click="$emit('showModal', { event: $event, child: linkedItem.workItem })"
            @removeChild="$emit('removeLinkedItem', linkedItem.workItem)"
          />
        </li>
      </component>
    </div>
  </div>
</template>
