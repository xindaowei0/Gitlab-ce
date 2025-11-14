<script>
import { GlSearchBoxByType } from '@gitlab/ui';
import xor from 'lodash/xor';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import PermissionCategory from './permission_category.vue';
import SelectedResource from './selected_resource.vue';
import { CATEGORY_NAMES, RESOURCES } from './constants';

export default {
  name: 'PermissionsSelector',
  components: {
    GlSearchBoxByType,
    PermissionCategory,
    CrudComponent,
    SelectedResource,
  },
  props: {
    // TODO: resourceTitle, permissionTitle and permissionDescription are awkward because the parent
    //  component needs to pass in 3 separate strings. Maybe there's a better way of doing this.
    resourceTitle: {
      type: String,
      required: true,
    },
    permissionTitle: {
      type: String,
      required: true,
    },
    permissionDescription: {
      type: String,
      required: true,
    },
    permissions: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      searchTerm: '',
      selectedResources: [],
    };
  },
  computed: {
    categories() {
      const categories = {};

      this.permissions.forEach((permission) => {
        const { category, resource } = permission;

        categories[category] = categories[category] || {};
        categories[category][resource] = categories[category][resource] || [];
        categories[category][resource].push(permission);
      });

      return Object.entries(categories).map(([categoryValue, resource]) => ({
        value: categoryValue,
        name: CATEGORY_NAMES[categoryValue] || categoryValue,
        resources: Object.entries(resource).map(([resourceValue, permissions]) => ({
          value: `${categoryValue}:${resourceValue}`,
          name: RESOURCES[resourceValue]?.name || resourceValue,
          description: RESOURCES[resourceValue]?.description,
          permissions,
        })),
      }));
    },
    // The same tree as categories, but filtered to only categories where at least one resource is
    // selected, and then only the resources that are selected.
    selectedCategories() {
      const selected = new Set(this.selectedResources); // O(1) lookups

      return this.categories
        .map((category) => {
          const resources = category.resources.filter((resource) => selected.has(resource));
          return resources.length ? { ...category, resources } : null;
        })
        .filter(Boolean); // remove nulls
    },
  },
  methods: {
    toggleResource(resource) {
      // xor() removes the key if it's already in the array, and adds it in if it's not.
      this.selectedResources = xor(this.selectedResources, [resource]);
    },
  },
};
</script>

<template>
  <div class="gl-mt-8 gl-flex gl-items-start gl-gap-5">
    <div
      class="gl-w-3/10 gl-min-w-max gl-border-1 gl-border-solid gl-border-default gl-px-3 gl-py-5"
    >
      <h3 class="gl-heading-5">{{ resourceTitle }}</h3>
      <gl-search-box-by-type
        v-model="searchTerm"
        :placeholder="s__('AccessTokens|Search for resources to add')"
        class="gl-mb-6"
      />

      <ul class="gl-m-0 gl-flex gl-list-none gl-flex-col gl-gap-4 gl-pl-3">
        <permission-category
          v-for="category in categories"
          :key="category.name"
          :category="category"
          :selected="selectedResources"
          @select="toggleResource"
        />
      </ul>
    </div>

    <crud-component
      :title="permissionTitle"
      :description="permissionDescription"
      class="gl-flex-1"
      body-class="!gl-mx-0"
    >
      <template v-if="!Object.keys(selectedResources).length" #empty>
        <div class="gl-text-center">
          {{ s__('AccessTokens|No resources selected.') }}
        </div>
      </template>

      <div
        v-for="category in selectedCategories"
        :key="category.value"
        class="gl-border-b-1 gl-border-default gl-px-5 gl-border-b-solid"
      >
        <label>{{ category.name }}</label>
        <ul class="gl-mt-3 gl-list-none gl-pl-0">
          <selected-resource
            v-for="resource in category.resources"
            :key="resource.value"
            :resource="resource"
          />
        </ul>
      </div>
    </crud-component>
  </div>
</template>
