<script>
import { GlModal, GlTooltipDirective, GlDisclosureDropdown } from '@gitlab/ui';
import { formatDate, nMonthsBefore, nYearsBefore } from '~/lib/utils/datetime_utility';
import { s__, __, sprintf } from '~/locale';
import bulkDeleteDoneTodos from './mutations/bulk_delete_done_todos.mutation.graphql';

export default {
  components: { GlModal, GlDisclosureDropdown },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  data() {
    return {
      olderThan: null,
    };
  },
  computed: {
    items() {
      return [
        {
          name: this.$options.i18n.title,
          items: [
            {
              text: __('1 month'),
              action: () => {
                this.olderThan = nMonthsBefore(new Date(), 1);
                this.$refs.tddc.show();
              },
            },
            {
              text: __('1 year'),
              action: () => {
                this.olderThan = nYearsBefore(new Date(), 1);
                this.$refs.tddc.show();
              },
            },
          ],
        },
      ];
    },
    confirmText() {
      return sprintf(s__('Todos|This will delete all done todos older than %{date}.'), {
        date: formatDate(this.olderThan, 'mmm d, yyyy'),
      });
    },
  },
  methods: {
    async deleteOlderThan() {
      await this.$apollo.mutate({
        mutation: bulkDeleteDoneTodos,
        variables: {
          // updatedBefore: this.olderThan,
        },
      });
      // TODO: Error handling & emit for refetch
    },
  },
  i18n: {
    title: s__('Todos|Delete done todos older than...'),
    confirm: {
      title: __('Are you sure?'),
    },
  },
  modal: {
    actionPrimary: {
      text: s__('Todos|Delete done todos'),
      attributes: {
        variant: 'danger',
      },
    },
  },
};
</script>

<template>
  <div>
    <gl-disclosure-dropdown
      v-gl-tooltip.hover
      category="secondary"
      variant="danger"
      icon="fire"
      no-caret
      :items="items"
      :title="$options.i18n.title"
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

    <gl-modal
      ref="tddc"
      modal-id="asdf"
      :title="$options.i18n.confirm.title"
      :action-primary="$options.modal.actionPrimary"
      size="sm"
      @primary="deleteOlderThan"
    >
      {{ confirmText }}
      <br />
      <strong>{{ __('This action cannot be undone.') }}</strong>
    </gl-modal>
  </div>
</template>
