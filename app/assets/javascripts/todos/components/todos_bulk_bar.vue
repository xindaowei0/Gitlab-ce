<script>
import { GlButton, GlSprintf, GlTooltipDirective } from '@gitlab/ui';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { TABS_INDICES, INSTRUMENT_TODO_BULK_CLICK } from '~/todos/constants';
import { n__, s__ } from '~/locale';
import Tracking from '~/tracking';
import bulkResolveTodosMutation from './mutations/bulk_resolve_todos.mutation.graphql';
import bulkRestoreTodosMutation from './mutations/undo_mark_all_as_done.mutation.graphql';

export default {
  components: {
    GlButton,
    GlSprintf,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [Tracking.mixin()],
  props: {
    ids: {
      type: Array,
      required: true,
    },
    tab: {
      type: Number,
      required: true,
    },
  },
  computed: {
    showResolve() {
      return this.tab === TABS_INDICES.pending || this.tab === TABS_INDICES.snoozed;
    },
    showRestore() {
      return this.tab === TABS_INDICES.done;
    },
    showSnooze() {
      return this.tab === TABS_INDICES.pending;
    },
    showUnsnooze() {
      return this.tab === TABS_INDICES.snoozed;
    },
  },
  i18n: {
    snoozeTitle: s__('Todos|Snooze selected items'),
    unsnoozeTitle: s__('Todos|Remove snooze for selected items'),
    resolveTitle: s__('Todos|Mark selected items as done'),
    restoreTitle: s__('Todos|Mark selected items as pending'),
  },
  methods: {
    async performMutation(mutation, failureMessage) {
      this.isLoading = true;

      try {
        const { data } = await mutation();

        if (data.errors?.length > 0) {
          throw new Error(data.errors.join(', '));
        }
      } catch (failure) {
        Sentry.captureException(failure);
        this.showErrorToast(failureMessage);
      } finally {
        this.isLoading = false;
      }
    },

    // eslint-disable-next-line max-params
    async handleMutationWithUndo(
      mutation,
      ids,
      responseKey,
      undoable,
      trackingLabel,
      getMessage,
      undoMethod,
    ) {
      this.track(INSTRUMENT_TODO_BULK_CLICK, { label: trackingLabel });

      return this.performMutation(async () => {
        const resp = await this.$apollo.mutate({
          mutation,
          variables: { todoIDs: ids },
        });

        const data = resp.data[responseKey];

        if (data.todos) {
          if (undoable) {
            const todoIDs = data.todos.map((todo) => todo.id);
            const message = getMessage(todoIDs.length);

            const { hide } = this.$toast.show(message, {
              action: {
                text: s__('Todos|Undo'),
                onClick: () => {
                  hide();
                  this[undoMethod](todoIDs, false);
                },
              },
            });
          }

          this.$emit('change');
        }

        return { data };
      }, s__('Todos|Action failed. Try again later.'));
    },

    async bulkResolve(ids, undoable = true) {
      return this.handleMutationWithUndo(
        bulkResolveTodosMutation,
        ids,
        'bulkResolveTodos',
        undoable,
        'bulk_resolve',
        (count) => n__('Todos|Marked 1 to-do as done', 'Todos|Marked %d to-dos as done', count),
        'bulkRestore',
      );
    },

    async bulkRestore(ids, undoable = true) {
      return this.handleMutationWithUndo(
        bulkRestoreTodosMutation,
        ids,
        'undoMarkAllAsDone',
        undoable,
        'bulk_restore',
        (count) => n__('Todos|Restored 1 to-do', 'Todos|Restored %d to-dos', count),
        'bulkResolve',
      );
    },

    showErrorToast(text) {
      this.$toast.show(text, {
        variant: 'danger',
      });
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-flex-grow gl-flex-row gl-items-baseline gl-justify-between gl-gap-1">
    <span data-testid="selected-count">
      <gl-sprintf :message="n__('Todos|%{count} selected', 'Todos|%{count} selected', ids.length)">
        <template #count>
          <strong>{{ ids.length }}</strong>
        </template>
      </gl-sprintf>
    </span>
    <div>
      <gl-button
        v-if="showSnooze"
        v-gl-tooltip
        data-testid="bulk-action-snooze"
        icon="clock"
        :title="$options.i18n.snoozeTitle"
        :aria-label="$options.i18n.snoozeTitle"
      />
      <gl-button
        v-if="showUnsnooze"
        v-gl-tooltip
        data-testid="bulk-action-unsnooze"
        icon="time-out"
        :title="$options.i18n.unsnoozeTitle"
        :aria-label="$options.i18n.unsnoozeTitle"
      />
      <gl-button
        v-if="showResolve"
        v-gl-tooltip
        data-testid="bulk-action-resolve"
        icon="check"
        :title="$options.i18n.resolveTitle"
        :aria-label="$options.i18n.resolveTitle"
        @click="bulkResolve(ids)"
      />
      <gl-button
        v-if="showRestore"
        v-gl-tooltip
        data-testid="bulk-action-restore"
        icon="redo"
        :title="$options.i18n.restoreTitle"
        :aria-label="$options.i18n.restoreTitle"
        @click="bulkRestore(ids)"
      />
    </div>
  </div>
</template>
