<script>
import { GlSearchBoxByType, GlSkeletonLoader } from '@gitlab/ui';
import xor from 'lodash/xor';
import union from 'lodash/union';
import difference from 'lodash/difference';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import ResourceGroup from './resource_group.vue';
import { RESOURCE_GROUP_NAMES, RESOURCES } from './constants';
import SelectedResource from './selected_resource.vue';

export default {
  name: 'PermissionsSelector',
  components: {
    GlSearchBoxByType,
    ResourceGroup,
    CrudComponent,
    GlSkeletonLoader,
    SelectedResource,
  },
  props: {
    // TODO: The parent component needs to pass in resourceListTitle, resourceSelectionTitle, and
    // resourceSelectionDescription. Maybe there's a better way of doing this, like passing in a
    // single config object.
    resourceListTitle: {
      type: String,
      required: true,
    },
    resourceSelectionTitle: {
      type: String,
      required: true,
    },
    resourceSelectionDescription: {
      type: String,
      required: true,
    },
    permissions: {
      type: Array,
      required: true,
    },
    loading: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      searchTerm: '',
      selectedPermissions: {},
      selectedResources: [],
    };
  },
  computed: {
    filteredResourcesTree() {
      const filtered = this.permissions.filter((permission) => {
        const resource = RESOURCES[permission.resource];

        return (
          this.containsSearchTerm(resource?.name) ||
          this.containsSearchTerm(resource?.description) ||
          this.containsSearchTerm(RESOURCE_GROUP_NAMES[permission.category])
        );
      });

      return this.createResourceTree(filtered);
    },
    selectedResourcesTree() {
      const set = new Set(this.selectedResources);
      const selected = this.permissions.filter((permission) => set.has(permission.resource));

      return this.createResourceTree(selected);
    },
  },
  watch: {
    selectedPermissions: {
      deep: true,
      handler() {
        const permissions = Object.values(this.selectedPermissions).flatMap((p) => p);
        this.$emit('input', permissions);
      },
    },
    selectedResources(newResources, oldResources) {
      const removedResources = difference(oldResources, newResources);
      // Remove any selected permissions for a removed resource.
      removedResources.forEach((resource) => {
        this.selectedPermissions[resource] = [];
      });
    },
  },
  methods: {
    containsSearchTerm(string) {
      // Case-insensitive substring search.
      return string?.toLowerCase().includes(this.searchTerm) || false;
    },
    createResourceTree(permissions) {
      const tree = {};
      // Permissions is a flat list, but each permission has a category and a resource. We use them
      // to build out a tree. First, we'll create a lookup object that looks like this:
      // {
      //   category_1: {
      //     resource_1: [{ name: 'Permission 1' }, { name: 'Permission 2' }],
      //     resource_2: [{ name: 'Permission 3' }, { name: 'Permission 4' }],
      //   }, {
      //   category_2: {
      //     resource_3: [{ name: 'Permission 5' }, [{ name: 'Permission 6' }]
      //   }
      // }
      permissions.forEach((permission) => {
        const { category, resource } = permission;

        tree[category] = tree[category] || {};
        tree[category][resource] = tree[category][resource] || [];
        tree[category][resource].push(permission);
      });
      // Then we take the lookup object and convert it to an array tree:
      // [{
      //     name: 'Resource Group 1',
      //     resources: [
      //       { name: 'Resource 1', description: 'Desc 1', permissions: [{ name: 'Permission 1' }, { name: 'Permission 2' }] },
      //       { name: 'Resource 2', description: 'Desc 2', permissions: [{ name: 'Permission 3' }, { name: 'Permission 4' }] },
      //     ],
      //   }, {
      //     name: 'Resource Group 1'',
      //     resources: [
      //       { name: 'Resource 3', description: 'Desc 3', permissions: [{ name: 'Permission 5' }, { name: 'Permission 6' }] },
      //     ],
      //  }
      // }]
      return Object.entries(tree).map(([groupValue, resource]) => ({
        name: RESOURCE_GROUP_NAMES[groupValue] || groupValue,
        resources: Object.entries(resource).map(([resourceValue, resourcePermissions]) => ({
          value: resourceValue,
          name: RESOURCES[resourceValue]?.name || resourceValue,
          description: RESOURCES[resourceValue]?.description,
          permissions: resourcePermissions,
        })),
      }));
    },
    toggleResource(resource) {
      // xor() removes the resource value if it's already in the array, and adds it in if it's not.
      this.selectedResources = xor(this.selectedResources, [resource.value]);
    },
    selectGroupResources(group) {
      const resourceValues = group.resources.map((r) => r.value);
      this.selectedResources = union(this.selectedResources, resourceValues);
    },
    deselectGroupResources(group) {
      const resourceValues = group.resources.map((r) => r.value);
      this.selectedResources = difference(this.selectedResources, resourceValues);
    },
    removeResource(resource) {
      this.toggleResource(resource);
      this.$emit('input', difference(this.selectedPermissions, resource.permissions));
    },
  },
};
</script>

<template>
  <div class="gl-mt-8 gl-flex gl-items-start gl-gap-5">
    <div
      class="gl-w-3/10 gl-min-w-max gl-border-1 gl-border-solid gl-border-default gl-px-3 gl-py-5"
    >
      <h3 class="gl-heading-5">{{ resourceListTitle }}</h3>
      <gl-search-box-by-type
        v-model="searchTerm"
        :placeholder="s__('AccessTokens|Search for resources to add')"
        class="gl-mb-6"
      />
      <gl-skeleton-loader v-if="loading" />
      <ul v-else class="gl-m-0 gl-flex gl-list-none gl-flex-col gl-gap-4 gl-pl-3">
        <resource-group
          v-for="group in filteredResourcesTree"
          :key="group.name"
          :group="group"
          :selected-resources="selectedResources"
          @select="toggleResource"
          @select-all="selectGroupResources"
          @deselect-all="deselectGroupResources"
        />
      </ul>
    </div>

    <crud-component
      :title="resourceSelectionTitle"
      :description="resourceSelectionDescription"
      class="gl-flex-1"
      body-class="!gl-m-0 gl-divide-y-1 gl-divide-x-0 gl-divide-solid gl-divide-default"
    >
      <template v-if="!Object.keys(selectedResources).length" #empty>
        <div class="gl-my-4 gl-text-center">
          {{ s__('AccessTokens|No resources selected.') }}
        </div>
      </template>

      <div v-for="group in selectedResourcesTree" :key="group.name" class="gl-p-5 gl-pr-2">
        <label class="gl-mb-5">{{ group.name }}</label>
        <ul class="gl-mb-0 gl-flex gl-list-none gl-flex-col gl-gap-5 gl-pl-0">
          <selected-resource
            v-for="resource in group.resources"
            :key="resource.value"
            v-model="selectedPermissions[resource.value]"
            :resource="resource"
            @remove="removeResource"
          />
        </ul>
      </div>
    </crud-component>
  </div>
</template>
