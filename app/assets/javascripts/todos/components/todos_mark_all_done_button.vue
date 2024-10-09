<script>
import { GlLoadingIcon, GlButton } from '@gitlab/ui';
import { reportToSentry } from '~/ci/utils';
import { s__ } from '~/locale';

import markAllAsDoneMutation from './mutations/mark_all_as_done.mutation.graphql';
import undoMarkAllAsDoneMutation from './mutations/undo_mark_all_as_done.mutation.graphql';

export default {
  components: {
    GlLoadingIcon,
    GlButton,
  },
  data() {
    return {
      isLoading: false,
    };
  },
  methods: {
    async performMutation(mutation, failureMessage) {
      this.isLoading = true;

      try {
        const { data } = await mutation();

        if (data.errors?.length > 0) {
          reportToSentry(this.$options.name, new Error(data.errors.join(', ')));
          this.showErrorToast(failureMessage);
        }
      } catch (failure) {
        reportToSentry(this.$options.name, failure);
        this.showErrorToast(failureMessage);
      } finally {
        this.isLoading = false;
      }
    },
    async markAllAsDone() {
      return this.performMutation(async () => {
        const { data } = await this.$apollo.mutate({
          mutation: markAllAsDoneMutation,
        });

        if (data.markAllAsDone.todos) {
          const todoIDs = data.markAllAsDone.todos.map((todo) => todo.id);
          this.$toast.show(`Marked ${todoIDs.length} to-dos as done.`, {
            action: {
              text: s__('Todos|Undo'),
              onClick: () => this.undoMarkAllAsDone(todoIDs),
            },
          });
        }

        return { data };
      }, s__('Todos|Mark all as done failed. Try again later.'));
    },
    async undoMarkAllAsDone(todoIDs) {
      return this.performMutation(async () => {
        const { data } = await this.$apollo.mutate({
          mutation: undoMarkAllAsDoneMutation,
          variables: {
            todoIDs,
          },
        });

        if (data.undoMarkAllAsDone.todos) {
          this.$toast.show(`Restored ${todoIDs.length} to-dos.`);
        }

        return { data };
      }, s__('Todos|Undo mark all as done failed. Try again later.'));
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
  <gl-loading-icon v-if="isLoading" />
  <gl-button v-else data-testid="btn-mark-all-as-done" @click.prevent="markAllAsDone">
    {{ s__('Todos|Mark all as done') }}
  </gl-button>
</template>
