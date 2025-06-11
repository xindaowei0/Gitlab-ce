<script>
import { GlTooltipDirective } from '@gitlab/ui';
import {
  destroyUserCountsManager,
  createUserCountsManager,
  userCounts,
} from '~/super_sidebar/user_counts_manager';
import { __ } from '~/locale';
import Counter from './counter.vue';
import MergeRequestMenu from './merge_request_menu.vue';

export default {
  i18n: {
    issues: __('Assigned issues'),
    mergeRequests: __('Merge requests'),
    todoList: __('To-Do List'),
  },
  components: {
    Counter,
    MergeRequestMenu,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    data: {
      required: true,
      type: Object,
    },
  },
  data() {
    return {
      mrMenuShown: false,
      userCounts,
    };
  },
  computed: {
    mergeRequestMenuComponent() {
      return this.data.merge_request_menu ? 'merge-request-menu' : 'div';
    },
  },
  created() {
    Object.assign(userCounts, this.data.user_counts);
    createUserCountsManager();
  },
  beforeDestroy() {
    destroyUserCountsManager();
  },
};
</script>

<template>
  <div class="gl-mx-4 gl-flex gl-justify-between gl-gap-2">
    <div v-if="data.is_logged_in" class="gl-flex gl-justify-between gl-gap-4">
      <counter
        v-gl-tooltip.bottom="$options.i18n.issues"
        class="dashboard-shortcuts-issues gl-basis-1/3"
        icon="issues"
        :count="userCounts.assigned_issues"
        :href="data.issues_dashboard_path"
        :label="$options.i18n.issues"
        data-testid="issues-shortcut-button"
        data-track-action="click_link"
        data-track-label="issues_link"
        data-track-property="nav_core_menu"
      />
      <component
        :is="mergeRequestMenuComponent"
        class="!gl-block gl-basis-1/3"
        :items="data.merge_request_menu"
        @shown="mrMenuShown = true"
        @hidden="mrMenuShown = false"
      >
        <counter
          v-gl-tooltip.bottom="mrMenuShown ? '' : $options.i18n.mergeRequests"
          class="gl-w-full"
          :class="{
            'js-merge-request-dashboard-shortcut': !data.merge_request_menu,
          }"
          icon="merge-request"
          :href="data.merge_request_dashboard_path"
          :count="userCounts.total_merge_requests"
          :label="$options.i18n.mergeRequests"
          data-testid="merge-requests-shortcut-button"
          data-track-action="click_dropdown"
          data-track-label="merge_requests_menu"
          data-track-property="nav_core_menu"
        />
      </component>
      <counter
        v-gl-tooltip.bottom="$options.i18n.todoList"
        class="shortcuts-todos js-todos-count gl-basis-1/3"
        icon="todo-done"
        :count="userCounts.todos"
        :href="data.todos_dashboard_path"
        :label="$options.i18n.todoList"
        data-testid="todos-shortcut-button"
        data-track-action="click_link"
        data-track-label="todos_link"
        data-track-property="nav_core_menu"
      />
    </div>
  </div>
</template>
