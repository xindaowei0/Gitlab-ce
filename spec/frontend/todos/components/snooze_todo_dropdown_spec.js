import { shallowMount } from '@vue/test-utils';
import { GlDisclosureDropdown } from '@gitlab/ui';
import Vue from 'vue';
import VueApollo from 'vue-apollo';
import SnoozeTodoDropdown from '~/todos/components/snooze_todo_dropdown.vue';
import { TODO_STATE_PENDING } from '~/todos/constants';
import createMockApollo from 'helpers/mock_apollo_helper';
import snoozeTodoMutation from '~/todos/components/mutations/snooze_todo.mutation.graphql';
import waitForPromises from 'helpers/wait_for_promises';
import { useFakeDate } from 'helpers/fake_date';

Vue.use(VueApollo);

describe('TodoItemActions', () => {
  let wrapper;
  const mockTodo = {
    id: 'gid://gitlab/Todo/1',
    state: TODO_STATE_PENDING,
  };
  const mockCurrentTime = new Date('2024-12-18T13:24:00');
  const mockForAnHour = new Date('2024-12-18T14:24:00');
  const mockUntilLaterToday = new Date('2024-12-18T17:24:00');
  const mockUntilTomorrow = new Date('2024-12-19T08:00:00');
  const mockToastShow = jest.fn();

  useFakeDate(mockCurrentTime);

  const snoozeTodoMutationSuccessHandler = jest.fn().mockResolvedValue({
    data: {
      todoSnooze: {
        todo: {
          ...mockTodo,
          snoozedUntil: mockCurrentTime,
        },
        errors: [],
      },
    },
  });

  const findGlDisclosureDropdown = () => wrapper.findComponent(GlDisclosureDropdown);

  const createComponent = ({
    snoozeTodoMutationHandler = snoozeTodoMutationSuccessHandler,
  } = {}) => {
    const mockApollo = createMockApollo();

    mockApollo.defaultClient.setRequestHandler(snoozeTodoMutation, snoozeTodoMutationHandler);

    wrapper = shallowMount(SnoozeTodoDropdown, {
      apolloProvider: mockApollo,
      propsData: {
        todo: mockTodo,
      },
      provide: {
        currentTime: mockCurrentTime,
      },
      mocks: {
        $toast: {
          show: mockToastShow,
        },
      },
    });
  };

  beforeEach(() => {
    gon.features = { todosSnoozing: true };
  });

  it('renders the snoozing options', () => {
    createComponent();

    expect(findGlDisclosureDropdown().props('items')).toEqual([
      {
        items: [
          expect.objectContaining({
            formattedDate: `Today, ${mockForAnHour.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}`,
            text: 'For one hour',
          }),
          expect.objectContaining({
            formattedDate: `Today, ${mockUntilLaterToday.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}`,
            text: 'Until later today',
          }),
          expect.objectContaining({
            formattedDate: `Tomorrow, ${mockUntilTomorrow.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}`,
            text: 'Until tomorrow',
          }),
        ],
        name: 'Snooze',
      },
    ]);
  });

  it.each`
    index | expectedDate
    ${0}  | ${'2024-12-18T14:24:00.000Z'}
    ${1}  | ${'2024-12-18T17:24:00.000Z'}
    ${2}  | ${'2024-12-19T08:00:00.000Z'}
  `(
    'triggers the snooze action with snoozeUntil = $expectedDate when clicking option #$index',
    ({ index, expectedDate }) => {
      createComponent();

      findGlDisclosureDropdown().props('items')[0].items[index].action();

      expect(snoozeTodoMutationSuccessHandler).toHaveBeenCalledWith({
        snoozeUntil: new Date(expectedDate),
        todoId: mockTodo.id,
      });
    },
  );

  it('shows an error when it fails to snooze the to-do item', async () => {
    createComponent({
      snoozeTodoMutationHandler: jest.fn().mockRejectedValue(),
    });
    findGlDisclosureDropdown().props('items')[0].items[0].action();
    await waitForPromises();

    expect(mockToastShow).toHaveBeenCalledWith('Failed to snooze todo. Try again later.', {
      variant: 'danger',
    });
  });
});
