<script>
import { TABS_INDICES } from '~/todos/constants';
import TodoItem from '~/todos/components/todo_item.vue';
import getTodosQuery from '~/todos/components/queries/get_todos.query.graphql';

export default {
  components: { TodoItem },
  provide() {
    return {
      currentTab: TABS_INDICES.pending,
      currentTime: new Date(),
    };
  },
  data() {
    return {
      todos: [],
    };
  },
  apollo: {
    todos: {
      query: getTodosQuery,
      fetchPolicy: 'cache-and-network',
      variables() {
        return {
          first: 5,
          state: ['pending'],
        };
      },
      update({ currentUser: { todos: { nodes = [] } } = {} }) {
        return nodes;
      },
      error(error) {
        // this.alert = createAlert({ message: s__('Todos|Something went wrong. Please try again.') });
        // Sentry.captureException(error);
      },
    },
  },
};
</script>

<template>
  <div>
    <h2>Latest to-do items</h2>
    <todo-item
      v-for="todo in todos"
      :key="todo.id"
      :todo="todo"
      :current-user-id="'1'"
      @change="$apollo.queries.todos.refetch()"
    />
    <div class="gl-p-3">
      <a href="/dashboard/todos">All to-do items</a>
    </div>
  </div>
</template>
