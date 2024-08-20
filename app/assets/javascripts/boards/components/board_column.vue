<script>
import BoardListHeader from 'ee_else_ce/boards/components/board_list_header.vue';
import BoardAddNewColumn from 'ee_else_ce/boards/components/board_add_new_column.vue';
import { isListDraggable } from '../boards_util';
import BoardList from './board_list.vue';
import BoardAddNewColumnBetween from './board_add_new_column_between.vue';

export default {
  components: {
    BoardAddNewColumn,
    BoardAddNewColumnBetween,
    BoardListHeader,
    BoardList,
  },
  props: {
    list: {
      type: Object,
      default: () => ({}),
      required: false,
    },
    boardId: {
      type: String,
      required: true,
    },
    filters: {
      type: Object,
      required: true,
    },
    highlightedLists: {
      type: Array,
      required: false,
      default: () => [],
    },
    last: {
      type: Boolean,
      required: false,
      default: false,
    },
    listQueryVariables: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    lists: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    highlightList: {
      type: Function,
      required: false,
      default: () => {},
    },
    canAdminList: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      showNewForm: false,
      showNewListForm: false,
    };
  },
  computed: {
    highlighted() {
      return this.highlightedLists.includes(this.list.id);
    },
    isListDraggable() {
      return isListDraggable(this.list);
    },
    showAddNewListBetween() {
      return this.canAdminList && !this.last && !this.showNewListForm;
    },
  },
  watch: {
    highlighted: {
      handler(highlighted) {
        if (highlighted) {
          this.$nextTick(() => {
            this.$el.scrollIntoView({ behavior: 'smooth', block: 'start' });
          });
        }
      },
      immediate: true,
    },
  },
  methods: {
    toggleNewForm() {
      this.showNewForm = !this.showNewForm;
    },
    setShowNewListAfter(value) {
      this.showNewListForm = value;
    },
  },
};
</script>

<template>
  <div class="gl-inline-flex gl-h-full gl-align-top">
    <div
      :class="{
        'is-draggable': isListDraggable,
        'is-collapsed gl-w-10': list.collapsed,
        'board-type-assignee': list.listType === 'assignee',
      }"
      :data-list-id="list.id"
      class="board gl-display-inline-block gl-h-full gl-px-3 gl-align-top gl-whitespace-normal is-expandable gl-relative"
      data-testid="board-list"
    >
      <div
        class="gl-display-flex gl-flex-direction-column gl-relative gl-h-full gl-rounded-base gl-bg-gray-50"
        :class="{ 'board-column-highlighted': highlighted }"
      >
        <board-list-header
          :list="list"
          :filter-params="filters"
          :board-id="boardId"
          @toggleNewForm="toggleNewForm"
          @setActiveList="$emit('setActiveList', $event)"
        />
        <board-list
          ref="board-list"
          :board-id="boardId"
          :list="list"
          :filter-params="filters"
          :show-new-form="showNewForm"
          @toggleNewForm="toggleNewForm"
          @setFilters="$emit('setFilters', $event)"
        />
      </div>
      <div
        v-if="showAddNewListBetween"
        class="gl-absolute gl-right-0 gl-top-0 gl-bottom-0 gl-translate-x-1/2 gl-z-9999"
      >
        <board-add-new-column-between @setAddColumnFormVisibility="setShowNewListAfter" />
      </div>
    </div>
    <div v-if="showNewListForm" class="gl-pl-2 gl-pr-3">
      <board-add-new-column
        :board-id="boardId"
        :list-query-variables="listQueryVariables"
        :lists="lists"
        @setAddColumnFormVisibility="setShowNewListAfter"
        @highlight-list="highlightList"
      />
    </div>
  </div>
</template>
