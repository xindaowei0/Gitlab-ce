import { toISOStringWithoutMilliseconds } from '~/lib/utils/datetime_utility';
import { updateGlobalTodoCount } from '~/sidebar/utils';
import snoozeTodoMutation from './components/mutations/snooze_todo.mutation.graphql';

export function snoozeTodo(apolloClient, todo, until) {
  const snoozedUntilISOString = toISOStringWithoutMilliseconds(until);

  return apolloClient.mutate({
    mutation: snoozeTodoMutation,
    variables: {
      todoId: todo.id,
      snoozeUntil: snoozedUntilISOString,
    },
    optimisticResponse: () => {
      updateGlobalTodoCount(-1);

      return {
        todoSnooze: {
          todo: {
            id: todo.id,
            snoozedUntil: snoozedUntilISOString,
            __typename: 'Todo',
          },
          errors: [],
        },
      };
    },
  });
}
