<script>
import { GlDisclosureDropdown, GlTooltipDirective } from '@gitlab/ui';
import dateFormat from '~/lib/dateformat';
import { s__, sprintf } from '~/locale';
import { nHoursAfter } from '~/lib/utils/datetime_utility';
import { reportToSentry } from '~/ci/utils';
import snoozeTodoMutation from './mutations/snooze_todo.mutation.graphql';

export default {
  components: {
    GlDisclosureDropdown,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: ['currentTime'],
  props: {
    todo: {
      type: Object,
      required: true,
    },
  },
  computed: {
    dropdownOptions() {
      const forAnHour = nHoursAfter(this.currentTime, 1);
      const untilLaterToday = nHoursAfter(this.currentTime, 4);
      const untilTomorrow = new Date(
        this.currentTime.getFullYear(),
        this.currentTime.getMonth(),
        this.currentTime.getDate() + 1,
        8,
      );

      return [
        {
          name: s__('Todos|Snooze'),
          items: [
            {
              text: s__('Todos|For one hour'),
              formattedDate: sprintf(s__('Todos|%{day}, %{time}'), {
                day: dateFormat(forAnHour, 'DDDD'),
                time: forAnHour.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
              }),
              action: () => this.snooze(forAnHour),
            },
            {
              text: s__('Todos|Until later today'),
              formattedDate: sprintf(s__('Todos|%{day}, %{time}'), {
                day: dateFormat(untilLaterToday, 'DDDD'),
                time: untilLaterToday.toLocaleTimeString([], {
                  hour: '2-digit',
                  minute: '2-digit',
                }),
              }),
              action: () => this.snooze(untilLaterToday),
            },
            {
              text: s__('Todos|Until tomorrow'),
              formattedDate: sprintf(s__('Todos|%{day}, %{time}'), {
                day: dateFormat(untilTomorrow, 'DDDD'),
                time: untilTomorrow.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
              }),
              action: () => {
                this.snooze(untilTomorrow);
              },
            },
          ],
        },
      ];
    },
  },
  methods: {
    async snooze(until) {
      try {
        const { data } = await this.$apollo.mutate({
          mutation: snoozeTodoMutation,
          variables: {
            todoId: this.todo.id,
            snoozeUntil: until,
          },
          optimisticResponse: {
            todoSnooze: {
              todo: {
                id: this.todo.id,
                snoozedUntil: until,
                __typename: 'Todo',
              },
              errors: [],
            },
          },
        });

        if (data.errors?.length) {
          throw new Error(data.errors.join(', '));
        }
      } catch (error) {
        reportToSentry(this.$options.name, error);
        this.showError();
      }
    },
    showError() {
      this.$toast.show(s__('Todos|Failed to snooze todo. Try again later.'), {
        variant: 'danger',
      });
    },
  },
  i18n: {
    snooze: s__('Todos|Snooze'),
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    v-gl-tooltip.hover.focus.top="{
      title: $options.i18n.snooze,
    }"
    :items="dropdownOptions"
    icon="clock"
    placement="bottom-end"
    no-caret
    fluid-width
    right
  >
    <template #list-item="{ item }">
      <div class="gl-flex gl-justify-between gl-gap-5 gl-whitespace-nowrap">
        <div>
          {{ item.text }}
        </div>
        <div class="gl-text-right gl-text-secondary">{{ item.formattedDate }}</div>
      </div>
    </template>
  </gl-disclosure-dropdown>
</template>
