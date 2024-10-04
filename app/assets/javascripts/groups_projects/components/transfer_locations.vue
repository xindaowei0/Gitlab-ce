<script>
import { GlAlert, GlFormGroup, GlCollapsibleListbox } from '@gitlab/ui';
import { debounce } from 'lodash';
import { s__, __ } from '~/locale';
import { parseIntPagination, normalizeHeaders } from '~/lib/utils/common_utils';
import { DEBOUNCE_DELAY } from '~/vue_shared/components/filtered_search_bar/constants';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import currentUserNamespace from '~/projects/settings/graphql/queries/current_user_namespace.query.graphql';

export const i18n = {
  SELECT_A_NAMESPACE: __('Select a new namespace'),
  GROUPS: __('Groups'),
  USERS: __('Users'),
  ERROR_MESSAGE: s__(
    'ProjectTransfer|An error occurred fetching the transfer locations, please refresh the page and try again.',
  ),
  ALERT_DISMISS_LABEL: __('Dismiss'),
  NO_RESULTS_TEXT: __('No results found.'),
};

export default {
  name: 'TransferLocations',
  components: {
    GlAlert,
    GlFormGroup,
    GlCollapsibleListbox,
  },
  inject: ['resourceId'],
  props: {
    value: {
      type: Number,
      required: false,
      default: null,
    },
    groupTransferLocationsApiMethod: {
      type: Function,
      required: true,
    },
    showUserTransferLocations: {
      type: Boolean,
      required: false,
      default: true,
    },
    additionalDropdownItems: {
      type: Array,
      required: false,
      default() {
        return [];
      },
    },
    label: {
      type: String,
      required: false,
      default: i18n.SELECT_A_NAMESPACE,
    },
  },
  data() {
    return {
      searchTerm: '',
      userTransferLocations: [],
      groupTransferLocations: [],
      filteredAdditionalDropdownItems: this.additionalDropdownItems,
      isLoading: false,
      isSearchLoading: false,
      hasError: false,
      page: 1,
      totalPages: 1,
      total: 0,
      initialTransferLocationsLoaded: false,
      isInfiniteScrollLoading: false,
    };
  },
  computed: {
    hasUserTransferLocations() {
      return this.userTransferLocations.length;
    },
    hasGroupTransferLocations() {
      return this.groupTransferLocations.length;
    },
    hasAdditionalDropdownItems() {
      return this.filteredAdditionalDropdownItems.length;
    },
    selectedText() {
      return this.value?.humanName || this.label;
    },
    hasNextPageOfGroups() {
      return this.page < this.totalPages;
    },
    showAdditionalDropdownItems() {
      return !this.isLoading && this.filteredAdditionalDropdownItems.length;
    },
    hasNoResults() {
      if (this.isLoading || this.isSearchLoading) {
        return false;
      }

      return (
        !this.hasAdditionalDropdownItems &&
        !this.hasUserTransferLocations &&
        !this.hasGroupTransferLocations
      );
    },
    toggleText() {
      if (this.value === null) {
        return this.label;
      }

      return null;
    },
    collapsableListboxItems() {
      return [
        ...(this.showAdditionalDropdownItems
          ? [
              {
                text: __('Options'),
                options: this.filteredAdditionalDropdownItems,
                textSrOnly: true,
              },
            ]
          : []),
        ...(this.hasUserTransferLocations
          ? [
              {
                text: this.$options.i18n.USERS,
                options: this.userTransferLocations,
              },
            ]
          : []),
        {
          text: this.$options.i18n.GROUPS,
          options: this.groupTransferLocations,
          textSrOnly: !this.showUserTransferLocations,
        },
      ];
    },
  },
  methods: {
    handleSelect(item) {
      this.searchTerm = '';
      this.$emit('input', item);
    },
    async onShown() {
      if (this.initialTransferLocationsLoaded) {
        return;
      }

      this.isLoading = true;

      [this.groupTransferLocations, this.userTransferLocations] = await Promise.all([
        this.getGroupTransferLocations(),
        this.getUserTransferLocations(),
      ]);

      this.isLoading = false;
      this.initialTransferLocationsLoaded = true;
    },
    onSearch(searchTerm) {
      this.searchTerm = searchTerm;
      this.page = 1;

      this.debouncedSearch();
    },
    async getGroupTransferLocations() {
      try {
        const { data: groupTransferLocations, headers } =
          await this.groupTransferLocationsApiMethod(this.resourceId, {
            page: this.page,
            search: this.searchTerm,
          });

        const { totalPages, total } = parseIntPagination(normalizeHeaders(headers));
        this.totalPages = totalPages;
        this.total = total;

        return groupTransferLocations.map(({ id, full_name: humanName }) => ({
          value: id,
          text: humanName,
        }));
      } catch {
        this.handleError();

        return [];
      }
    },
    async getUserTransferLocations() {
      if (!this.showUserTransferLocations) {
        return [];
      }

      try {
        const {
          data: {
            currentUser: { namespace },
          },
        } = await this.$apollo.query({
          query: currentUserNamespace,
        });

        if (!namespace) {
          return [];
        }

        return [
          {
            value: getIdFromGraphQLId(namespace.id),
            text: namespace.fullName,
          },
        ];
      } catch {
        this.handleError();

        return [];
      }
    },
    async handleLoadMoreGroups() {
      this.isInfiniteScrollLoading = true;
      this.page += 1;

      const groupTransferLocations = await this.getGroupTransferLocations();
      this.groupTransferLocations.push(...groupTransferLocations);

      this.isInfiniteScrollLoading = false;
    },
    debouncedSearch: debounce(async function debouncedSearch() {
      this.isSearchLoading = true;

      this.groupTransferLocations = await this.getGroupTransferLocations();

      this.filteredAdditionalDropdownItems = this.additionalDropdownItems.filter((dropdownItem) =>
        dropdownItem.text.toLowerCase().includes(this.searchTerm.toLowerCase()),
      );

      this.isSearchLoading = false;
    }, DEBOUNCE_DELAY),
    handleError() {
      this.hasError = true;
    },
    handleAlertDismiss() {
      this.hasError = false;
    },
  },
  i18n,
};
</script>
<template>
  <div>
    <gl-alert
      v-if="hasError"
      variant="danger"
      :dismiss-label="$options.i18n.ALERT_DISMISS_LABEL"
      @dismiss="handleAlertDismiss"
      >{{ $options.i18n.ERROR_MESSAGE }}</gl-alert
    >
    <gl-form-group :label="label">
      <gl-collapsible-listbox
        :selected="value"
        :items="collapsableListboxItems"
        :toggle-text="toggleText"
        :loading="isLoading"
        searchable
        :searching="isSearchLoading"
        :no-results-text="$options.i18n.NO_RESULTS_TEXT"
        block
        toggle-class="gl-form-input-lg"
        @select="$emit('input', $event)"
        @shown="onShown"
        @search="onSearch"
      />
    </gl-form-group>
  </div>
</template>
