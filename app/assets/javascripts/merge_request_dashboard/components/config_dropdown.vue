<script>
import { GlDisclosureDropdown, GlDisclosureDropdownItem, GlToggle } from '@gitlab/ui';
import LocalStorageSync from '~/vue_shared/components/local_storage_sync.vue';
import isShowingLabelsQuery from '~/graphql_shared/client/is_showing_labels.query.graphql';
import setIsShowingLabelsMutation from '~/graphql_shared/client/set_is_showing_labels.mutation.graphql';

export default {
  apollo: {
    isShowingLabels: {
      query: isShowingLabelsQuery,
      update: (data) => data.isShowingLabels,
    },
  },
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlToggle,
    LocalStorageSync,
  },
  data() {
    return {
      isShowingLabels: null,
    };
  },
  methods: {
    setShowLabels(isShowingLabels) {
      this.$apollo.mutate({
        mutation: setIsShowingLabelsMutation,
        variables: {
          isShowingLabels,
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
    <gl-disclosure-dropdown-item @action="setShowLabels(!isShowingLabels)">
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
  </gl-disclosure-dropdown>
</template>
