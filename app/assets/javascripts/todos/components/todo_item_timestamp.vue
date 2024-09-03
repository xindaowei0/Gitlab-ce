<script>
import { isInPast, isToday, newDateAsLocaleTime } from '~/lib/utils/datetime_utility';
import { formatDate } from '~/lib/utils/datetime/date_format_utility';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import { s__, sprintf } from '~/locale';
import { TODO_STATE_DONE } from '../constants';

export default {
  mixins: [timeagoMixin],
  props: {
    todo: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      isLoading: false,
    };
  },
  computed: {
    isDone() {
      return this.todo.state === TODO_STATE_DONE;
    },
    formattedCreatedAt() {
      return this.timeFormatted(this.todo.createdAt);
    },
    formattedDueDate() {
      if (!this.todo.target.dueDate) {
        return '';
      }

      if (isToday(newDateAsLocaleTime(this.todo.target.dueDate))) {
        return s__('Todos|Due today');
      }

      return sprintf(s__('Todos|Due %{when}'), {
        when: formatDate(this.todo.target.dueDate, 'mmm dd, yyyy'),
      });
    },
    showDueDateAsError() {
      return this.todo.target.dueDate && isInPast(newDateAsLocaleTime(this.todo.target.dueDate));
    },
    showDueDateAsWarning() {
      return this.todo.target.dueDate && isToday(newDateAsLocaleTime(this.todo.target.dueDate));
    },
  },
};
</script>

<template>
  <div
    class="gl-sm-my-0 gl-sm-px-0 gl-mb-2 gl-mt-2 gl-whitespace-nowrap gl-px-2 sm:gl-ml-3"
    :class="{
      'gl-opacity-5': isDone,
    }"
  >
    <span class="gl-text-sm gl-text-secondary">
      <span
        v-if="todo.target.dueDate"
        :class="{
          'gl-text-red-500': showDueDateAsError,
          'gl-text-orange-500': showDueDateAsWarning,
        }"
        >{{ formattedDueDate }}</span
      >
      <template v-if="todo.target.dueDate"> &middot; </template>
      {{ formattedCreatedAt }}
    </span>
  </div>
</template>
