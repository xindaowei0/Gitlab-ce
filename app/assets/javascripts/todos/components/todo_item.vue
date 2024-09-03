<script>
import { GlLink } from '@gitlab/ui';
import { TODO_STATE_DONE, TODO_STATE_PENDING } from '../constants';
import TodoItemTitle from './todo_item_title.vue';
import TodoItemBody from './todo_item_body.vue';
import TodoItemTimestamp from './todo_item_timestamp.vue';
import TodoItemActions from './todo_item_actions.vue';

export default {
  components: {
    GlLink,
    TodoItemTitle,
    TodoItemBody,
    TodoItemTimestamp,
    TodoItemActions,
  },
  props: {
    currentUserId: {
      type: String,
      required: true,
    },
    todo: {
      type: Object,
      required: true,
    },
  },
  computed: {
    isDone() {
      return this.todo.state === TODO_STATE_DONE;
    },
    isPending() {
      return this.todo.state === TODO_STATE_PENDING;
    },
    targetPath() {
      return this.todo.targetPath;
    },
  },
};
</script>

<template>
  <li
    class="todo gl-relative hover:gl-cursor-pointer hover:gl-border-blue-200 hover:gl-bg-blue-50"
    :class="{
      'todo-pending': isPending,
      'todo-done gl-border-gray-50 gl-bg-gray-10': isDone,
    }"
  >
    <gl-link
      :href="targetPath"
      class="gl-flex gl-flex-col !gl-text-gray-900 !gl-no-underline !gl-outline-none sm:gl-flex-row sm:gl-items-center"
    >
      <div class="gl-w-full gl-self-center gl-overflow-hidden gl-overflow-x-auto">
        <todo-item-title :todo="todo" />
        <todo-item-body :todo="todo" :current-user-id="currentUserId" />
      </div>

      <todo-item-timestamp :todo="todo" />
      <todo-item-actions :todo="todo" />
    </gl-link>
  </li>
</template>
