<script>
import { GlDisclosureDropdown, GlDisclosureDropdownItem, GlToggle } from '@gitlab/ui';
import currentUserPreferencesQuery from '../queries/current_user_preferences.query.graphql';
import updatePreferencesMutation from '../queries/update_preferences.mutation.graphql';

export default {
  apollo: {
    currentUser: {
      query: currentUserPreferencesQuery,
      update: (data) => data.currentUser,
    },
  },
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlToggle,
  },
  inject: ['showLabels'],
  data() {
    return {
      currentUser: {},
    };
  },
  computed: {
    preferences() {
      return this.currentUser.mergeRequestDashboardPreferences ?? { showLabels: this.showLabels };
    },
  },
  methods: {
    setShowLabels(showLabels) {
      this.$apollo.mutate({
        mutation: updatePreferencesMutation,
        variables: {
          showLabels,
        },
        optimisticResponse: {
          currentUserUpdateMergeRequestDashboardPreferences: {
            __typename: 'CurrentUserUpdateMergeRequestDashboardPreferencesPayload',
            currentUser: {
              ...this.currentUser,
              mergeRequestDashboardPreferences: {
                showLabels,
                __typename: 'MergeRequestDashboardPreferences',
              },
            },
          },
        },
      });
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    icon="preferences"
    no-caret
    text-sr-only
    :toggle-text="__('Preferences')"
    placement="bottom-end"
  >
    <gl-disclosure-dropdown-item @action="setShowLabels(!preferences.showLabels)">
      <div class="gl-new-dropdown-item-content">
        <div class="gl-new-dropdown-item-text-wrapper">
          <gl-toggle
            :label="__('Show labels')"
            label-position="left"
            :value="preferences.showLabels"
          />
        </div>
      </div>
    </gl-disclosure-dropdown-item>
  </gl-disclosure-dropdown>
</template>
