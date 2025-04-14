<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { createAlert } from '~/alert';
import { __, s__ } from '~/locale';
import axios from '~/lib/utils/axios_utils';

export default {
  ORGANIZATIONS_PER_PAGE: 25, // Same value as PAGE_LENGTH from `app/controllers/import/github_groups_controller.rb:10`
  components: {
    GlCollapsibleListbox,
  },
  inject: ['statusImportGithubGroupPath'],
  props: {
    value: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      page: 1,
      hasMoreOrganizations: false,
      isLoading: true,
      isLoadingMore: false,
      organizations: [],
      organizationFilter: '',
    };
  },
  computed: {
    toggleText() {
      return this.value || s__('ImportProjects|All organizations');
    },
    dropdownItems() {
      return [
        { text: s__('ImportProjects|All organizations'), value: '' },
        ...this.organizations
          .filter((entry) =>
            entry.name.toLowerCase().includes(this.organizationFilter.toLowerCase()),
          )
          .map((entry) => ({
            text: entry.name,
            value: entry.name,
          })),
      ];
    },
  },
  async mounted() {
    await this.fetchOrganizations();
    this.isLoading = false;
  },
  methods: {
    async fetchOrganizations({ append = false } = {}) {
      try {
        const {
          data: { provider_groups: organizations },
        } = await axios.get(this.statusImportGithubGroupPath, {
          params: { page: this.page },
        });

        this.hasMoreOrganizations = organizations.length === this.$options.ORGANIZATIONS_PER_PAGE;

        if (append) {
          this.organizations.push(...organizations);
        } else {
          this.organizations = organizations;
        }
      } catch (e) {
        createAlert({
          message: __('Something went wrong on our end.'),
        });
        Sentry.captureException(e);
      }
    },
    async loadMoreOrganizations() {
      this.page += 1;
      this.isLoadingMore = true;
      await this.fetchOrganizations({ append: true });
      this.isLoadingMore = false;
    },
  },
};
</script>
<template>
  <gl-collapsible-listbox
    :loading="isLoading"
    :toggle-text="toggleText"
    :header-text="s__('ImportProjects|Organizations')"
    :items="dropdownItems"
    searchable
    :infinite-scroll="hasMoreOrganizations"
    :infinite-scroll-loading="isLoadingMore"
    role="button"
    tabindex="0"
    @search="organizationFilter = $event"
    @select="$emit('input', $event)"
    @bottom-reached="loadMoreOrganizations"
  />
</template>
