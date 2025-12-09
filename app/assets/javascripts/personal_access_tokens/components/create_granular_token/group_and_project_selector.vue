<script>
import { GlButton, GlButtonGroup, GlCollapsibleListbox, GlIcon } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { MINIMUM_SEARCH_LENGTH } from '~/graphql_shared/constants';
import { s__ } from '~/locale';
import { convertToGraphQLId, getIdFromGraphQLId } from '~/graphql_shared/utils';
import { TYPENAME_USER } from '~/graphql_shared/constants';
import { DEBOUNCE_DELAY } from '~/vue_shared/components/filtered_search_bar/constants';
import searchUserGroupsAndProjects from '../../graphql/search_user_groups_and_projects.query.graphql';
import CrudComponent from '~/vue_shared/components/crud_component.vue';

export default {
  components: {
    GlButton,
    GlButtonGroup,
    GlCollapsibleListbox,
    CrudComponent,
    GlIcon,
  },
  apollo: {
    groupsAndProjects: {
      query: searchUserGroupsAndProjects,
      variables() {
        return {
          id: convertToGraphQLId(TYPENAME_USER, gon.current_user_id),
          search: this.search,
        };
      },
      skip() {
        const { length } = this.search;
        return length > 0 && length < MINIMUM_SEARCH_LENGTH;
      },
      update(data) {
        this.projects = data?.projects?.nodes || [];
        this.groups = data?.user?.groups?.nodes || [];
      },
      error(error) {
        console.log(error);
        createAlert({
          message: 'Error',
          captureError: true,
          error,
        });
      },
      debounce: DEBOUNCE_DELAY,
    },
  },
  data() {
    return {
      projects: [], 
      groups: [],
      search: '',
      selectedIds: [],
      selectedItems: []
    };
  },
  computed: {
    projectsById() {
      return Object.fromEntries(
        this.projects.map(p => [p.id, { ...p, type: 'project' }])
      );
    },
    groupsById() {
      return Object.fromEntries(
        this.groups.map(g => [g.id, { ...g, type: 'group' }])
      );
    },
    itemsById() {
      return { ...this.projectsById, ...this.groupsById };
    },
    loading() {
      return this.$apollo.queries.groupsAndProjects.loading;
    },
    dropdownText() {
      return 'Add group or project';
    },
    listboxItems() {
      const projectItems = this.projects.map(p => ({
        value: p.id,
        text: p.fullPath,
      }));

      const groupItems = this.groups.map(g => ({
        value: g.id,
        text: g.fullPath,
      }));

      return [
        {
          text: 'Groups',
          options: groupItems,
        },
        {
          text: 'Projects',
          options: projectItems,
        },
      ];
    },
    headerText() {
      const count = this.selectedIds.length;
      return count > 0 ? `${count} selected` : 'Select groups and projects';
    },
  },
  methods: {
    onSearch(search) {
      this.search = search;
    },
  },
  watch: {
    selectedIds(newIds, oldIds) {
      // Find newly added IDs
      const addedIds = newIds.filter(id => !oldIds.includes(id));
      
      // Add new objects to selectedObjects
      addedIds.forEach(id => {
        const obj = this.itemsById[id];
        if (obj && !this.selectedItems.find(item => item.id === id)) {
          this.selectedItems.push(obj);
        }
      });
      
      // Remove objects that are no longer selected
      this.selectedItems = this.selectedItems.filter(obj => 
        newIds.includes(obj.id)
      );
      
    },
  },
};
</script>

<template>
  <crud-component class="gl-mt-0">
    <template #title>
      <gl-collapsible-listbox
        v-model="selectedIds"
        :items="listboxItems"
        :multiple="true"
        :header-text="headerText"
        :no-results-text="__('No matches found')"
        :searchable="true"
        :search-placeholder="__('Search groups or projects')"
        :searching="loading"
        :toggle-text="dropdownText"
        @search="onSearch"
      />
    </template>
    
    <ul v-if="selectedIds.length" class="gl-flex gl-list-none gl-flex-col gl-gap-3 gl-pl-2">
      <li 
        v-for="item in selectedItems"
        :key="item.id"
        class="gl-flex gl-items-center gl-mb-2"
      >
        <gl-icon :name="item.type" />
        <div class="gl-ml-3">
          {{ item.fullPath }}

          <div class="gl-mt-2 gl-text-sm gl-text-subtle" v-if="item.type === 'group'">
            {{ item.descendantGroupsCount }} subgroup, {{ item.projectsCount }} projects
          </div>
        </div>
      </li>
    </ul>
    <div v-else class="gl-text-center">
      {{ s__('AccessTokens|No groups or projects added.') }}
    </div>
    <!-- todo: clear button to remove item -->
  </crud-component>
</template>
