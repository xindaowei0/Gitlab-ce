<script>
import { debounce } from 'lodash';
import { GlButton, GlIcon, GlFormInput, GlLink, GlBadge } from '@gitlab/ui';

export default {
  name: 'DuoCatalogServersApp',
  
  components: {
    GlButton,
    GlIcon,
    GlFormInput,
    GlLink,
    GlBadge,
  },
  
  props: {
    organizationPath: {
      type: String,
      required: true,
    },
    servers: {
      type: Array,
      required: true,
    },
    canCreateServer: {
      type: Boolean,
      required: false,
      default: true,
    },
    initialSearchQuery: {
      type: String,
      required: false,
      default: '',
    },
    initialSortBy: {
      type: String,
      required: false,
      default: 'name_asc',
    },
    initialFilterBy: {
      type: String,
      required: false,
      default: 'all',
    },
  },
  
  data() {
    return {
      searchQuery: this.initialSearchQuery,
      sortBy: this.initialSortBy,
      filterBy: this.initialFilterBy,
      // Uncomment when pagination is implemented
      // pagination: {
      //   currentPage: 1,
      //   perPage: 20,
      //   totalItems: 0,
      //   totalPages: 0,
      // },
    };
  },
  
  computed: {
    isSearchActive() {
      return this.searchQuery && this.searchQuery.trim() !== '';
    },
    
    newServerPath() {
      return `/-/organizations/${this.organizationPath}/duo_catalog_servers/new`;
    },
    
    clearSearchPath() {
      return `-/organizations/${this.organizationPath}/duo_catalog_servers`;
    },
  },
  
  created() {
    this.debouncedSearch = debounce(this.submitSearch, 500);
  },
  
  methods: {
    serverPath(serverId) {
      return `/-/organizations/${this.organizationPath}/duo_catalog_servers/${serverId}`;
    },
    
    submitSearch() {
      if (this.searchQuery.trim() !== '' || (this.searchQuery.trim() === '' && this.initialSearchQuery !== '')) {
        this.$emit('search', {
          search: this.searchQuery,
          sort: this.sortBy,
          filter: this.filterBy,
        });
      }
    },
    
    updateSort(sort) {
      this.sortBy = sort;
      this.submitSearch();
    },
    
    updateFilter(filter) {
      this.filterBy = filter;
      this.submitSearch();
    },
    
    // Uncomment when pagination is implemented
    // onPageChange(page) {
    //   this.$emit('page-change', page);
    // },
  },
};
</script>
<template>
  <div>
    <div class="page-title-holder d-flex align-items-center justify-content-between gl-border-b-1 gl-border-gray-100 gl-pb-5">
      <h1 class="page-title gl-font-size-h-display gl-my-0">{{ __('Catalog Servers') }}</h1>

      <div class="page-title-controls">
        <gl-button
          v-if="canCreateServer"
          :href="newServerPath"
          category="primary"
          variant="confirm"
          data-testid="new-server-button"
        >
          <gl-icon name="plus" class="gl-mr-2" />
          {{ __('New catalog server') }}
        </gl-button>
      </div>
    </div>

    <div class="gl-mt-5 gl-mb-5">
      <div class="gl-display-flex gl-flex-wrap gl-gap-3">
        <div class="gl-flex-grow-1">
          <div class="gl-form-group">
            <form @submit.prevent="submitSearch" class="gl-w-full">
              <div class="gl-form-input-group gl-display-flex gl-align-items-center gl-relative">
                <gl-form-input
                  v-model="searchQuery"
                  type="text"
                  class="search-input gl-pl-12"
                  :placeholder="__('Search servers...')"
                  :aria-label="__('Search servers')"
                  data-testid="search-servers-input"
                  @input="debouncedSearch"
                />
                <div class="gl-absolute gl-left-0 gl-top-0 gl-h-full gl-display-flex gl-align-items-center gl-justify-content-center">
                  <gl-icon name="search" class="gl-icon gl-text-gray-500" />
                </div>
              </div>
              <input type="hidden" name="sort" :value="sortBy" />
              <input type="hidden" name="filter" :value="filterBy" />
            </form>
          </div>
        </div>
        <!-- Uncomment when sort and filter functionality is needed
        <div class="gl-display-flex gl-gap-3">
          <gl-dropdown text="Sort by" toggle-class="gl-button btn btn-default btn-md">
            <gl-dropdown-item
              :active="sortBy === 'name_asc' || !sortBy"
              @click="updateSort('name_asc')"
            >
              {{ __('Name (A-Z)') }}
            </gl-dropdown-item>
            <gl-dropdown-item
              :active="sortBy === 'name_desc'"
              @click="updateSort('name_desc')"
            >
              {{ __('Name (Z-A)') }}
            </gl-dropdown-item>
            <gl-dropdown-item
              :active="sortBy === 'updated_desc'"
              @click="updateSort('updated_desc')"
            >
              {{ __('Recently updated') }}
            </gl-dropdown-item>
          </gl-dropdown>
          
          <gl-dropdown text="Filter" toggle-class="gl-button btn btn-default btn-md">
            <gl-dropdown-item
              :active="!filterBy || filterBy === 'all'"
              @click="updateFilter('all')"
            >
              {{ __('All servers') }}
            </gl-dropdown-item>
            <gl-dropdown-item
              :active="filterBy === 'recent'"
              @click="updateFilter('recent')"
            >
              {{ __('Recently added') }}
            </gl-dropdown-item>
          </gl-dropdown>
        </div>
        -->
      </div>
    </div>

    <div v-if="isSearchActive" class="gl-mb-5">
      <p class="gl-text-secondary">
        {{ __('Showing results for: ') }}
        <strong>{{ searchQuery }}</strong>
        <gl-button
          :href="clearSearchPath"
          variant="link"
          class="gl-ml-3 gl-text-blue-500"
          data-testid="clear-search-button"
        >
          <gl-icon name="close" class="gl-icon gl-mr-2" />
          {{ __('Clear search') }}
        </gl-button>
      </p>
    </div>

    <div v-if="servers.length > 0" class="gl-mt-3">
      <div class="row gl-mx-n3">
        <div
          v-for="server in servers"
          :key="server.id"
          class="col-sm-6 col-md-4 col-lg-3 gl-mb-5 gl-px-3"
        >
          <div class="gl-card gl-new-card h-100 gl-rounded-base gl-shadow-sm server-card">
            <div class="gl-card-header gl-bg-gray-10 gl-border-b-1 gl-border-gray-100">
              <div class="gl-card-title gl-display-flex gl-align-items-center gl-justify-content-between">
                <gl-link
                  :href="serverPath(server.id)"
                  class="gl-font-weight-bold gl-font-lg gl-text-truncate"
                >
                  {{ server.server_name }}
                </gl-link>
              </div>
            </div>
            <div class="gl-card-body gl-p-5">
              <div class="gl-mb-5 gl-text-secondary">
                {{ server.description }}
              </div>
              <div class="gl-display-flex gl-flex-direction-column gl-mt-auto">
                <div class="gl-display-flex gl-align-items-center gl-mb-3">
                  <span class="gl-text-secondary gl-mr-2 gl-whitespace-nowrap">
                    <gl-icon name="fork" class="gl-icon gl-mr-2" />
                    {{ __('Repository:') }}
                  </span>
                  <span class="gl-text-truncate">{{ server.repository }}</span>
                </div>
                <div v-if="server.versions && server.versions.length > 0" class="gl-display-flex gl-align-items-center">
                  <span class="gl-text-secondary gl-mr-2 gl-whitespace-nowrap">
                    <gl-icon name="tag" class="gl-icon gl-mr-2" />
                    {{ __('Versions:') }}
                  </span>
                  <span class="gl-badge gl-badge-sm gl-bg-green-100 gl-text-green-700">{{ server.versions.length }}</span>
                </div>
              </div>
            </div>
            <div class="gl-card-footer gl-bg-gray-10 gl-border-t-1 gl-border-gray-100 gl-display-flex gl-justify-content-center">
              <gl-button
                :href="serverPath(server.id)"
                variant="default"
                size="small"
                data-testid="view-details-button"
              >
                <gl-icon name="eye" class="gl-icon gl-mr-2" />
                {{ __('View details') }}
              </gl-button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div v-else class="gl-empty-state gl-mt-5 gl-py-5">
      <div class="gl-empty-state-icon gl-mx-auto gl-bg-blue-50 gl-rounded-full gl-w-15 gl-h-15 gl-display-flex gl-align-items-center gl-justify-content-center">
        <gl-icon name="monitor-o" :size="48" class="gl-icon gl-text-blue-500" />
      </div>
      <h2 class="gl-empty-state-title gl-mt-3">
        {{ isSearchActive ? __('No matching servers found') : __('No catalog servers found') }}
      </h2>
      <p class="gl-empty-state-description gl-mx-auto gl-max-w-26">
        <template v-if="isSearchActive">
          {{ __('Try adjusting your search or filter to find what you\'re looking for.') }}
          <div class="gl-mt-3">
            <gl-button
              :href="clearSearchPath"
              variant="default"
              data-testid="empty-state-clear-search"
            >
              <gl-icon name="close" class="gl-icon gl-mr-2" />
              {{ __('Clear search') }}
            </gl-button>
          </div>
        </template>
        <template v-else>
          {{ __('Create a new catalog server to get started with your catalog.') }}
          <div v-if="canCreateServer" class="gl-empty-state-actions gl-mt-3">
            <gl-button
              :href="newServerPath"
              variant="confirm"
              data-testid="empty-state-new-server"
            >
              {{ __('New catalog server') }}
            </gl-button>
          </div>
        </template>
      </p>
    </div>

    <!-- Pagination - Uncomment when pagination is implemented
    <div v-if="servers.length > 0 && pagination.totalPages > 1" class="gl-display-flex gl-justify-content-center gl-mt-5">
      <gl-pagination
        v-model="pagination.currentPage"
        :per-page="pagination.perPage"
        :total-items="pagination.totalItems"
        @input="onPageChange"
      />
    </div>
    -->
  </div>
</template>