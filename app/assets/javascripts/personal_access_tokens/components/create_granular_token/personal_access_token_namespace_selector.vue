<script>
import { GlButton, GlCollapsibleListbox, GlIcon, GlSprintf } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { MINIMUM_SEARCH_LENGTH, TYPENAME_USER } from '~/graphql_shared/constants';
import { s__, __, n__, sprintf } from '~/locale';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { DEBOUNCE_DELAY } from '~/vue_shared/components/filtered_search_bar/constants';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import searchUserGroupsAndProjects from '../../graphql/search_user_groups_and_projects.query.graphql';

export default {
  name: 'PersonalAcessTokenNamespaceSelector',
  components: {
    GlButton,
    GlCollapsibleListbox,
    CrudComponent,
    GlIcon,
    GlSprintf,
  },
  props: {
    error: {
      type: String,
      required: false,
      default: '',
    },
  },
  emits: ['input'],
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
        return {
          projects: data?.projects?.nodes || [],
          groups: data?.user?.groups?.nodes || [],
        };
      },
      error(error) {
        createAlert({
          message: this.$options.i18n.fetchError,
          captureError: true,
          error,
        });
      },
      debounce: DEBOUNCE_DELAY,
    },
  },
  data() {
    return {
      groupsAndProjects: { groups: [], projects: [] },
      search: '',
      selectedIds: [],
      selectedItems: [],
    };
  },
  computed: {
    isLoading() {
      return this.$apollo.queries.groupsAndProjects.loading;
    },
    projectsById() {
      return Object.fromEntries(
        this.groupsAndProjects.projects.map((p) => [p.id, { ...p, type: 'project' }]),
      );
    },
    groupsById() {
      return Object.fromEntries(
        this.groupsAndProjects.groups.map((g) => [g.id, { ...g, type: 'group' }]),
      );
    },
    itemsById() {
      return { ...this.projectsById, ...this.groupsById };
    },
    listboxItems() {
      const projectItems = this.groupsAndProjects.projects.map((p) => ({
        value: p.id,
        text: p.fullPath,
      }));

      const groupItems = this.groupsAndProjects.groups.map((g) => ({
        value: g.id,
        text: g.fullPath,
      }));

      return [
        {
          text: __('Groups'),
          options: groupItems,
        },
        {
          text: __('Projects'),
          options: projectItems,
        },
      ];
    },
    headerText() {
      return sprintf(this.$options.i18n.selected, { count: this.selectedIds.length });
    },
  },
  watch: {
    selectedIds(newIds, oldIds) {
      // to be able to render a list of selectedObjects,
      // update selectedObjects whenever selectedIds is updated
      const addedIds = newIds.filter((id) => !oldIds.includes(id));

      // Add new objects to selectedObjects
      addedIds.forEach((id) => {
        const obj = this.itemsById[id];
        if (obj && !this.selectedItems.find((item) => item.id === id)) {
          this.selectedItems.push(obj);
        }
      });

      // Remove objects that are no longer selected
      this.selectedItems = this.selectedItems.filter((obj) => newIds.includes(obj.id));
    },
  },
  methods: {
    onSearch(search) {
      this.search = search;
    },
    removeNamespace(namespaceId) {
      this.selectedIds = this.selectedIds.filter((item) => item !== namespaceId);

      this.$emit('input', this.selectedIds);
    },
  },
  i18n: {
    selected: __('%{count} selected'),
    noMatches: __('No matches found'),
    noNamespaces: s__('AccessTokens|No groups or projects added.'),
    searchPlaceholder: __('Search groups or projects'),
    addButton: s__('AccessTokens|Add group or project'),
    subGroupCount: n__('%{count} subgroup', '%{count} subgroup, '),
    projectCount: n__('%{count} project', '%{count} projects'),
    fetchError: s__('AccessTokens|An error occurred while fetching groups and projects.'),
  },
};
</script>

<template>
  <div>
    <crud-component class="gl-mt-0">
      <template #title>
        <gl-collapsible-listbox
          v-model="selectedIds"
          :items="listboxItems"
          :multiple="true"
          :header-text="headerText"
          :no-results-text="$options.i18n.noMatches"
          :searchable="true"
          :search-placeholder="$options.i18n.searchPlaceholder"
          :searching="isLoading"
          :toggle-text="$options.i18n.addButton"
          @search="onSearch"
          @select="$emit('input', $event)"
        />
      </template>

      <ul v-if="selectedIds.length" class="gl-flex gl-list-none gl-flex-col gl-gap-3 gl-pl-2">
        <li v-for="item in selectedItems" :key="item.id" class="gl-mb-2 gl-flex gl-items-center">
          <gl-icon :name="item.type" />
          <div class="gl-ml-3">
            {{ item.fullPath }}

            <div v-if="item.type === 'group'" class="gl-mt-2 gl-text-sm gl-text-subtle">
              <gl-sprintf :message="$options.i18n.subGroupCount">
                <template #count>{{ item.descendantGroupsCount }}</template>
              </gl-sprintf>

              <gl-sprintf :message="$options.i18n.projectCount">
                <template #count>{{ item.projectsCount }}</template>
              </gl-sprintf>
            </div>
          </div>
          <gl-button
            icon="close"
            category="tertiary"
            class="gl-ml-auto"
            @click="removeNamespace(item.id)"
          />
        </li>
      </ul>
      <div v-else class="gl-text-center">
        {{ $options.i18n.noNamespaces }}
      </div>
    </crud-component>

    <div class="gl-font-sm gl-mt-2 gl-text-red-500">
      {{ error }}
    </div>
  </div>
</template>
