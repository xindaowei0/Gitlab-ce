<script>
import { GlAlert, GlModal } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import removeAutopopulatedEntriesMutation from '../graphql/mutations/remove_autopopulated_entries.mutation.graphql';

export default {
  name: 'RemoveAutopopulatedEntriesModal',
  components: {
    GlAlert,
    GlModal,
  },
  inject: ['fullPath'],
  props: {
    showModal: {
      type: Boolean,
      required: true,
    },
  },
  apollo: {},
  data() {
    return {
      hasError: false,
      isRemovingEntries: false,
    };
  },
  computed: {
    modalOptions() {
      return {
        actionPrimary: {
          text: __('Remove entries'),
          attributes: {
            variant: 'danger',
            loading: this.isRemovingEntries,
          },
        },
        actionSecondary: {
          text: __('Cancel'),
          attributes: {
            variant: 'default',
            disabled: this.isRemovingEntries,
          },
        },
      };
    },
  },
  methods: {
    async removeEntries(e) {
      e.preventDefault();
      this.isRemovingEntries = true;
      this.hasError = false;

      try {
        const {
          data: {
            ciJobTokenScopeClearAllowlistAutopopulations: { errors },
          },
        } = await this.$apollo.mutate({
          mutation: removeAutopopulatedEntriesMutation,
          variables: {
            projectPath: this.fullPath,
          },
        });

        if (errors.length) {
          throw new Error();
        }

        this.$emit('refetch-allowlist');
        this.hideModal();
        this.$toast.show(
          s__('CICD|Authentication log entries were successfully removed to the allowlist.'),
        );
      } catch (error) {
        this.hasError = true;
      } finally {
        this.isRemovingEntries = false;
      }
    },
    hideModal() {
      this.hasError = false;
      this.$emit('hide');
    },
  },
};
</script>

<template>
  <gl-modal
    :visible="showModal"
    :title="s__('CICD|Remove all auto-added allowlist entries')"
    :action-primary="modalOptions.actionPrimary"
    :action-secondary="modalOptions.actionSecondary"
    modal-id="autopopulate-allowlist-modal"
    @primary="removeEntries"
    @secondary="hideModal"
    @canceled="hideModal"
  >
    <gl-alert v-if="hasError" variant="danger" class="gl-mb-3 gl-pb-0" :dismissible="false">
      <p>
        {{
          s__(
            'CICD|An error occurred while removing the authentication log entries. Please try again.',
          )
        }}
      </p>
    </gl-alert>
    <p>
      {{
        s__(
          'CICD|This action removes all groups and projects that were auto-added from the authentication log.',
        )
      }}
    </p>
    <p>
      {{
        s__('CICD|Removing these entries could cause authentication failures or disrupt pipelines.')
      }}
    </p>
  </gl-modal>
</template>
