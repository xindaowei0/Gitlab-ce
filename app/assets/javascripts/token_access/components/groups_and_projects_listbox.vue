<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import { __ } from '~/locale';
import ProjectAvatar from '~/vue_shared/components/project_avatar.vue';
import getGroupsAndProjectsQuery from '../graphql/queries/get_groups_and_projects.query.graphql';

export default {
  components: {
    GlCollapsibleListbox,
    ProjectAvatar,
  },
  props: {
    placeholder: {
      type: String,
      required: false,
      default: '',
    },
    isValid: {
      type: Boolean,
      required: false,
      default: true,
    },
    value: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      groupsAndProjects: { groups: [], projects: [] },
      search: '',
    };
  },
  apollo: {
    groupsAndProjects: {
      query: getGroupsAndProjectsQuery,
      variables() {
        return { search: this.search };
      },
      update(data) {
        return {
          groups: data?.groups?.nodes,
          projects: data?.projects?.nodes,
        };
      },
    },
  },
  computed: {
    listboxItems() {
      return [
        { text: __('Groups'), options: this.groupsAndProjects.groups },
        { text: __('Projects'), options: this.groupsAndProjects.projects },
      ];
    },
    loading() {
      return this.$apollo.queries.groupsAndProjects.loading;
    },
    toggleText() {
      return this.value || this.placeholder;
    },
  },
};
</script>

<template>
  <gl-collapsible-listbox
    :items="listboxItems"
    :selected="value"
    :toggle-text="toggleText"
    fluid-width
    block
    searchable
    is-check-centered
    :searching="loading"
    :toggle-class="{ '!gl-text-gray-500': !value }"
    category="secondary"
    :variant="isValid ? 'default' : 'danger'"
    @select="$emit('input', $event)"
    @search="search = $event"
  >
    <template #list-item="{ item: { id, name, avatarUrl, value: fullPath } }">
      <div class="gl-flex gl-items-center">
        <project-avatar
          :alt="name"
          :project-avatar-url="avatarUrl"
          :project-id="id"
          :project-name="name"
          class="gl-mr-3"
        />
        {{ fullPath }}
      </div>
    </template>
  </gl-collapsible-listbox>
</template>
