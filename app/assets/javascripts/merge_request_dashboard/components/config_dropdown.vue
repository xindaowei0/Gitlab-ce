<script>
import { GlCollapsibleListbox, GlToggle } from '@gitlab/ui';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { InternalEvents } from '~/tracking';
import { __ } from '~/locale';
import LocalStorageSync from '~/vue_shared/components/local_storage_sync.vue';
import isShowingLabelsQuery from '~/graphql_shared/client/is_showing_labels.query.graphql';
import setIsShowingLabelsMutation from '~/graphql_shared/client/set_is_showing_labels.mutation.graphql';
import currentUserPreferencesQuery from '../queries/current_user_preferences.query.graphql';
import updatePreferencesMutation from '../queries/update_preferences.mutation.graphql';

export default {
  apollo: {
    isShowingLabels: {
      query: isShowingLabelsQuery,
      update: (data) => data.isShowingLabels,
    },
    preferences: {
      query: currentUserPreferencesQuery,
      update: (data) => data.currentUser.userPreferences,
    },
  },
  components: {
    GlCollapsibleListbox,
    GlToggle,
    LocalStorageSync,
  },
  mixins: [InternalEvents.mixin()],
  data() {
    return {
      isShowingLabels: null,
      savingPreferences: false,
      preferences: {},
    };
  },
  computed: {
    listTypeItems() {
      return [
        {
          text: __('Action based'),
          subText: __('Code review workflow lists'),
          value: 'action_based',
        },
        {
          text: __('Role based'),
          subText: __('Reviews and assigned'),
          value: 'role_based',
        },
      ];
    },
  },
  methods: {
    async toggleShowLabels() {
      const isShowingLabels = !this.isShowingLabels;

      try {
        await this.setShowLabels(isShowingLabels);

        this.trackEvent('click_toggle_labels_on_merge_request_dashboard', {
          label: 'show_labels',
          property: isShowingLabels ? 'on' : 'off',
        });
      } catch (error) {
        Sentry.captureException(error);
      }
    },
    setShowLabels(isShowingLabels) {
      return this.$apollo.mutate({
        mutation: setIsShowingLabelsMutation,
        variables: {
          isShowingLabels,
        },
      });
    },
    async updateListType(mergeRequestDashboardListType) {
      this.savingPreferences = true;

      await this.$apollo.mutate({
        mutation: updatePreferencesMutation,
        variables: {
          mergeRequestDashboardListType: mergeRequestDashboardListType.toUpperCase(),
        },
      });

      window.navigation.reload();
    },
  },
};
</script>

<template>
  <gl-collapsible-listbox
    :selected="preferences.listType"
    :items="listTypeItems"
    icon="preferences"
    no-caret
    text-sr-only
    :header-text="__('Display preferences')"
    :toggle-text="__('Display preferences')"
    placement="bottom-end"
    :loading="savingPreferences"
    :toggle-class="{ '!gl-px-3': savingPreferences }"
    @select="updateListType"
  >
    <template #list-item="{ item }">
      <div class="gl-font-bold">{{ item.text }}</div>
      <div class="gl-text-gray-600">{{ item.subText }}</div>
    </template>
    <template #footer>
      <div
        class="gl-flex gl-flex-col gl-border-t-1 gl-border-t-dropdown-divider gl-px-4 gl-py-3 gl-border-t-solid"
      >
        <local-storage-sync
          :value="isShowingLabels"
          storage-key="gl-show-merge-request-labels"
          @input="setShowLabels"
        />
        <gl-toggle
          :label="__('Show labels')"
          label-position="left"
          :value="isShowingLabels"
          @change="toggleShowLabels"
        />
      </div>
    </template>
  </gl-collapsible-listbox>
  <!-- <gl-disclosure-dropdown
    icon="preferences"
    no-caret
    text-sr-only
    :toggle-text="__('Preferences')"
    placement="bottom-end"
  >
    <gl-disclosure-dropdown-group>
      <gl-disclosure-dropdown-item>
        {{ __('Action') }}
      </gl-disclosure-dropdown-item>
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group bordered border-position="top">
      <gl-disclosure-dropdown-item @action="toggleShowLabels">
        <local-storage-sync
          :value="isShowingLabels"
          storage-key="gl-show-merge-request-labels"
          @input="setShowLabels"
        />
        <div class="gl-new-dropdown-item-content">
          <div class="gl-new-dropdown-item-text-wrapper">
            <gl-toggle :label="__('Show labels')" label-position="left" :value="isShowingLabels" />
          </div>
        </div>
      </gl-disclosure-dropdown-item>
    </gl-disclosure-dropdown-group>
  </gl-disclosure-dropdown> -->
</template>
