<script>
// eslint-disable-next-line no-restricted-imports
import { mapState } from 'vuex';
import { GlBadge, GlTab, GlTabs } from '@gitlab/ui';
import { s__, sprintf } from '~/locale';

import ReassignedPlaceholdersTable from './reassigned_placeholders_table.vue';
import UnassignedPlaceholdersTable from './unassigned_placeholders_table.vue';

export default {
  name: 'PlaceholdersTabApp',
  components: {
    GlBadge,
    GlTab,
    GlTabs,
    UnassignedPlaceholdersTable,
    ReassignedPlaceholdersTable,
  },
  inject: ['group'],

  data() {
    return {
      selectedTabIndex: 0,
      unassignedCount: null,
      reassignedCount: null,
    };
  },

  computed: {
    ...mapState('placeholder', ['pagination']),
    groupPath() {
      return this.group.path;
    },
  },

  mounted() {
    this.unassignedCount = this.pagination.awaitingReassignmentItems;
    this.reassignedCount = this.pagination.reassignedItems;
  },

  methods: {
    onConfirm(item) {
      this.$toast.show(
        sprintf(s__('UserMapping|Placeholder %{name} (@%{username}) kept as placeholder.'), {
          name: item.placeholderUser.name,
          username: item.placeholderUser.username,
        }),
      );
      this.reassignedCount += 1;
      this.unassignedCount -= 1;
    },
  },
};
</script>

<template>
  <gl-tabs v-model="selectedTabIndex" class="gl-mt-3">
    <gl-tab>
      <template #title>
        <span>{{ s__('UserMapping|Awaiting reassignment') }}</span>
        <gl-badge class="gl-tab-counter-badge">{{ unassignedCount || 0 }}</gl-badge>
      </template>
      <unassigned-placeholders-table :full-path="groupPath" @confirm="onConfirm" />
    </gl-tab>

    <gl-tab>
      <template #title>
        <span>{{ s__('UserMapping|Reassigned') }}</span>
        <gl-badge class="gl-tab-counter-badge">{{ reassignedCount || 0 }}</gl-badge>
      </template>

      <reassigned-placeholders-table :full-path="groupPath" />
    </gl-tab>
  </gl-tabs>
</template>
