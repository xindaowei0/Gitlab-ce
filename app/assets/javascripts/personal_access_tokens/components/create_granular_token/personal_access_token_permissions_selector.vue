<script>
import {
  GlSearchBoxByType,
  GlSkeletonLoader,
  GlFormGroup,
  GlFormCheckboxGroup,
  GlFormCheckbox,
  GlIcon,
  GlCollapsibleListbox,
} from '@gitlab/ui';
import { createAlert } from '~/alert';
import { s__ } from '~/locale';
import { uniq, groupBy, map, mapValues } from 'lodash';
import accessTokenPermissionsQuery from '../../graphql/get_access_token_permissions.query.graphql';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { capitalizeFirstCharacter } from '~/lib/utils/text_utility';

export default {
  name: 'PersonalAcessTokenPermissionsSelector',
  components: {
    GlSearchBoxByType,
    GlSkeletonLoader,
    GlFormGroup,
    GlFormCheckboxGroup,
    GlFormCheckbox,
    GlIcon,
    GlCollapsibleListbox,
    CrudComponent,
  },
  data() {
    return {
      permissions: [],
      selectedResources: [],
      selectedPermissions: [],
      searchTerm: '',
    };
  },
  apollo: {
    permissions: {
      query: accessTokenPermissionsQuery,
      update(data) {
        return data?.accessTokenPermissions || [];
      },
      error(error) {
        createAlert({
          message: this.$options.i18n.fetchError,
          captureError: true,
          error,
        });
      },
    },
  },
  computed: {
    isLoading() {
      return Boolean(this.$apollo.queries.permissions.loading);
    },
    permissionsByResource() {
      return groupBy(this.permissions, 'resource');
    },
    resourcesByCategory() {
      return mapValues(groupBy(this.permissions, 'category'), (resources) =>
        uniq(map(resources, 'resource')),
      );
    },
  },
  methods: {
    listboxItems(resource) {
      return this.permissionsByResource[resource];
    },
    formatName(name) {
      const formatted = name.replace(/_/g, ' ');
      return capitalizeFirstCharacter(formatted);
    },
    onCheckboxChange(resource) {
      // if a resource is unchecked, remove any selected permissions
      const exists = this.selectedResources.includes(resource);

      if (!exists) {
        this.selectedPermissions = this.selectedPermissions.filter(
          (perm) => !perm.endsWith(`_${resource}`),
        );

        this.$emit('input', this.selectedPermissions);
      }
    },
    dropdownText(resource) {
      const selectedForResource = this.selectedPermissions
        .filter((perm) => perm.endsWith(`_${resource}`))
        .map((perm) => perm.split('_')[0]);

      if (selectedForResource.length) {
        return selectedForResource.map(capitalizeFirstCharacter).join(', ');
      } else {
        return 'Select permissions';
      }
    },
  },
  i18n: {
    resourceTitle: s__('AccessTokens|Group and project resources'),
    permissionsTitle: s__('AccessTokens|Group and project permissions'),
    permissionsDescription: s__(
      'AccessTokens|Grant permissions only to specific resources in your groups and projects',
    ),
    searchPlaceholder: s__('AccessTokens|Search for resources to add'),
    noResourcesSelected: s__('AccessTokens|No resources selected.'),
    fetchError: s__('AccessTokens|An error occurred while fetching permissions.'),
  },
};
</script>

<template>
  <div class="gl-flex gl-gap-5">
    <div class="gl-border gl-w-1/3 gl-rounded-lg gl-p-4">
      <h3 class="gl-heading-5">{{ $options.i18n.resourceTitle }}</h3>
      <gl-search-box-by-type
        v-model="searchTerm"
        :placeholder="$options.i18n.searchPlaceholder"
        class="gl-mb-6"
      />
      <gl-skeleton-loader v-if="isLoading" />

      <gl-form-checkbox-group v-model="selectedResources">
        <div v-for="(resources, category) in resourcesByCategory" :key="category" class="gl-mb-4">
          <div class="gl-flex">
            <gl-icon name="chevron-right" class="gl-mr-3" />
            <div class="gl-font-bold">
              {{ formatName(category) }}
            </div>
          </div>

          <gl-form-checkbox
            v-for="resource in resources"
            :key="resource"
            :value="resource"
            class="gl-ml-6 gl-mt-4"
            @change="onCheckboxChange(resource)"
          >
            {{ formatName(resource) }}
          </gl-form-checkbox>
        </div>
      </gl-form-checkbox-group>
    </div>
    <crud-component
      :title="$options.i18n.permissionsTitle"
      :description="$options.i18n.permissionsDescription"
      class="gl-w-2/3"
    >
      <template v-if="!selectedResources.length" #empty>
        <div class="gl-my-4 gl-text-center">
          {{ $options.i18n.noResourcesSelected }}
        </div>
      </template>

      <div
        v-for="resource in selectedResources"
        :key="resource"
        class="gl-mb-4 gl-flex gl-items-center gl-justify-between gl-gap-3"
      >
        <div class="gl-font-lg">{{ formatName(resource) }}</div>

        <gl-collapsible-listbox
          v-model="selectedPermissions"
          :items="listboxItems(resource)"
          :toggle-text="dropdownText(resource)"
          multiple
          class="gl-capitalize"
          @select="$emit('input', $event)"
        />
      </div>
    </crud-component>
  </div>
</template>
