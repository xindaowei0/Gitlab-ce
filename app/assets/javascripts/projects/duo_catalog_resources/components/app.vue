<script>
import { GlButton, GlIcon, GlBadge, GlLink, GlEmptyState } from '@gitlab/ui';

export default {
  name: 'ProjectDuoCatalogResourcesApp',
  
  components: {
    GlButton,
    GlIcon,
    GlBadge,
    GlLink,
    GlEmptyState,
  },
  
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    resources: {
      type: Array,
      required: true,
    },
    canCreateResource: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  
  computed: {
    newResourcePath() {
      return `/${this.projectPath}/-/duo_catalog_resources/new`;
    },
    
    hasResources() {
      return this.resources.length > 0;
    },
  },
  
  methods: {
    resourcePath(resourceId) {
      return `/${this.projectPath}/-/duo_catalog_resources/${resourceId}`;
    },
  },
};
</script>

<template>
  <div>
    <div class="page-title-holder d-flex align-items-center justify-content-between gl-border-b-1 gl-border-gray-100 gl-pb-5">
      <h1 class="page-title gl-font-size-h-display gl-my-0">{{ __('Catalog Resources') }}</h1>

      <div class="page-title-controls">
        <gl-button
          :href="newResourcePath"
          category="primary"
          variant="confirm"
          data-testid="new-resource-button"
        >
          <gl-icon name="plus" class="gl-mr-2" />
          {{ __('Add catalog resource') }}
        </gl-button>
      </div>
    </div>

    <div v-if="hasResources" class="gl-mt-5">
      <div class="row">
        <div
          v-for="resource in resources"
          :key="resource.id"
          class="col-md-4 gl-mb-5"
        >
          <div class="gl-card gl-new-card h-100">
            <div class="gl-card-header">
              <div class="gl-card-title gl-display-flex gl-align-items-center">
                <gl-link
                  :href="resourcePath(resource.id)"
                  class="gl-font-weight-bold"
                >
                  {{ resource.server_name }}
                </gl-link>
                <gl-badge v-if="resource.is_active" variant="success" class="gl-ml-3">{{ __('Active') }}</gl-badge>
                <gl-badge v-else variant="neutral" class="gl-ml-3">{{ __('Inactive') }}</gl-badge>
              </div>
            </div>
            <div class="gl-card-body">
              <div class="gl-mb-3">
                <span class="gl-text-secondary">{{ __('Version') }}</span>
                <p>{{ resource.version_string }}</p>
              </div>
              <div v-if="resource.last_used_at" class="gl-mb-3">
                <span class="gl-text-secondary">{{ __('Last used') }}</span>
                <p>{{ resource.last_used_at }}</p>
              </div>
            </div>
            <div class="gl-card-footer gl-display-flex gl-justify-content-end">
              <gl-button
                :href="resourcePath(resource.id)"
                variant="default"
                size="small"
                data-testid="view-details-button"
              >
                <gl-icon name="eye" class="gl-mr-2" />
                {{ __('View details') }}
              </gl-button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <gl-empty-state
      v-else
      :title="__('No catalog resources found')"
      :description="__('Add a catalog resource to use catalog servers in this project.')"
      :primary-button-text="canCreateResource ? __('Add catalog resource') : ''"
      :primary-button-link="canCreateResource ? newResourcePath : ''"
      :svg-path="'/assets/illustrations/empty-state/empty-monitor-md.svg'"
    />
  </div>
</template>