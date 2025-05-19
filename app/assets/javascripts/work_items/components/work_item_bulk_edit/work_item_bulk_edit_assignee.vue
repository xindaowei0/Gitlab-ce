<script>
import { GlCollapsibleListbox, GlFormGroup } from '@gitlab/ui';
import { debounce, unionBy } from 'lodash';
import usersSearchQuery from '~/graphql_shared/queries/workspace_autocomplete_users.query.graphql';
import { DEFAULT_DEBOUNCE_AND_THROTTLE_MS } from '~/lib/utils/constants';
import { __ } from '~/locale';
import SidebarParticipant from '~/sidebar/components/assignees/sidebar_participant.vue';
import { i18n } from '../../constants';
import { formatUserForListbox } from '../../utils';

export default {
  components: {
    GlCollapsibleListbox,
    GlFormGroup,
    SidebarParticipant,
  },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
    isGroup: {
      type: Boolean,
      required: false,
      default: false,
    },
    value: {
      type: String,
      required: false,
      default: undefined,
    },
  },
  data() {
    return {
      searchStarted: false,
      searchTerm: '',
      selectedId: this.value,
      users: [],
      usersCache: [],
    };
  },
  apollo: {
    users: {
      query() {
        return usersSearchQuery;
      },
      variables() {
        return {
          fullPath: this.fullPath,
          search: this.searchTerm,
          isProject: !this.isGroup,
        };
      },
      skip() {
        return !this.searchStarted;
      },
      update(data) {
        return this.isGroup ? data.groupWorkspace?.users : data.workspace?.users ?? [];
      },
      error() {
        this.$emit('error', i18n.fetchError);
      },
    },
  },
  computed: {
    isLoading() {
      return this.$apollo.queries.users.loading;
    },
    listboxItems() {
      const listboxItems = [
        {
          text: __('Unassigned'),
          textSrOnly: true,
          options: [{ text: __('Unassigned'), value: 'unassigned' }],
        },
      ];

      if (this.selectedAssignee) {
        listboxItems.push({
          text: __('Selected'),
          options: [this.selectedAssignee].map(formatUserForListbox),
        });
      }

      listboxItems.push({
        text: __('All'),
        textSrOnly: true,
        options: this.users.filter((user) => user.id !== this.selectedId).map(formatUserForListbox),
      });

      return listboxItems;
    },
    selectedAssignee() {
      return this.usersCache.find((user) => this.selectedId === user.id);
    },
    toggleText() {
      if (this.selectedId === 'unassigned') {
        return __('Unassigned');
      }
      return this.selectedAssignee ? this.selectedAssignee.name : __('Select assignee');
    },
  },
  watch: {
    users(users) {
      this.updateUsersCache(users);
    },
  },
  created() {
    this.setSearchTermDebounced = debounce(this.setSearchTerm, DEFAULT_DEBOUNCE_AND_THROTTLE_MS);
  },
  methods: {
    clearSearch() {
      this.searchTerm = '';
      this.$refs.listbox.$refs.searchBox.clearInput?.();
    },
    handleSelect(item) {
      this.selectedId = item;
      this.clearSearch();
      this.$emit('input', item);
    },
    handleShown() {
      this.searchTerm = '';
      this.searchStarted = true;
    },
    reset() {
      this.handleSelect(undefined);
      this.$refs.listbox.close();
    },
    setSearchTerm(searchTerm) {
      this.searchTerm = searchTerm;
    },
    updateUsersCache(users) {
      // Need to store all labels we encounter so we can show "Selected" labels
      // even if they're not found in the apollo `searchLabels` list
      this.usersCache = unionBy(this.usersCache, users, 'id');
    },
  },
};
</script>

<template>
  <gl-form-group :label="__('Assignee')">
    <gl-collapsible-listbox
      ref="listbox"
      block
      :header-text="__('Select assignee')"
      is-check-centered
      :items="listboxItems"
      :no-results-text="s__('WorkItem|No matching results')"
      :reset-button-label="__('Reset')"
      searchable
      :searching="isLoading"
      :selected="selectedId"
      :toggle-text="toggleText"
      @reset="reset"
      @search="setSearchTermDebounced"
      @select="handleSelect"
      @shown="handleShown"
    >
      <template #list-item="{ item }">
        <template v-if="item.value === 'unassigned'"> {{ item.text }}</template>
        <sidebar-participant v-else-if="item" :user="item" />
      </template>
    </gl-collapsible-listbox>
  </gl-form-group>
</template>
