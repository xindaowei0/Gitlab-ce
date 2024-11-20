<script>
// eslint-disable-next-line no-restricted-imports
import { mapActions, mapState } from 'vuex';
import { GlFormCheckbox, GlTooltipDirective } from '@gitlab/ui';
import { s__ } from '~/locale';
import AjaxCache from '~/lib/utils/ajax_cache';
import { mergeUrlParams } from '~/lib/utils/url_utility';
import { InternalEvents } from '~/tracking';
import FilterDropdown from '~/search/sidebar/components/shared/filter_dropdown.vue';

import {
  SEARCH_ICON,
  USER_ICON,
  EVENT_SELECT_AUTHOR_FILTER_ON_MERGE_REQUEST_PAGE,
  AUTHOR_ENDPOINT_PATH,
  AUTHOR_PARAM,
  NOT_AUTHOR_PARAM,
} from '../../constants';

const trackingMixin = InternalEvents.mixin();

export default {
  name: 'SourceBranchFilter',
  components: {
    FilterDropdown,
    GlFormCheckbox,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [trackingMixin],
  data() {
    return {
      authors: [],
      errors: [],
      toggleState: false,
      selectedAuthor: '',
      isLoading: false,
      searchTerm: '',
    };
  },
  i18n: {
    toggleTooltip: s__('GlobalSearch|Toggle if results have source branch included or excluded'),
  },
  computed: {
    ...mapState(['groupInitialJson', 'projectInitialJson', 'query']),
    showDropdownPlaceholderText() {
      return !this.selectedAuthor ? s__('GlobalSearch|Search') : this.selectedAuthor;
    },
    showDropdownPlaceholderIcon() {
      return !this.selectedAuthor ? SEARCH_ICON : USER_ICON;
    },
  },
  mounted() {
    this.selectedAuthor = this.query?.[AUTHOR_PARAM] || this.query?.[NOT_AUTHOR_PARAM];
    this.toggleState = Boolean(this.query?.[NOT_AUTHOR_PARAM]);
  },
  methods: {
    ...mapActions(['setQuery', 'applyQuery']),
    getDropdownAPIEndpoint() {
      const endpoint = `${gon.relative_url_root || ''}${AUTHOR_ENDPOINT_PATH}`;
      // states: ['active', 'blocked', 'ldap_blocked'],
      const params = {
        current_user: true,
        active: true,
        group_id: this.groupInitialJson?.id || null,
        project_id: this.projectInitialJson?.id || null,
        search: this.searchTerm,
      };
      return mergeUrlParams(params, endpoint);
    },
    convertToListboxItems(data) {
      return data.map((item) => ({
        text: item.name,
        value: item.name,
      }));
    },
    async getCachedDropdownData() {
      this.isLoading = true;
      try {
        const data = await AjaxCache.retrieve(this.getDropdownAPIEndpoint());
        this.errors = [];
        this.isLoading = false;
        console.log('getCachedDropdownData', data);
        this.authors = this.convertToListboxItems(data);
      } catch (e) {
        this.isLoading = false;
        this.errors.push(e.message);
      }
    },
    handleSelected(ref) {
      this.selectedAuthor = ref;

      if (this.toggleState) {
        this.setQuery({ key: AUTHOR_PARAM, value: '' });
        this.setQuery({ key: NOT_AUTHOR_PARAM, value: ref });
        this.trackEvent(EVENT_SELECT_AUTHOR_FILTER_ON_MERGE_REQUEST_PAGE, {
          label: 'exclude',
        });
        return;
      }

      this.setQuery({ key: AUTHOR_PARAM, value: ref });
      this.setQuery({ key: NOT_AUTHOR_PARAM, value: '' });
      this.trackEvent(EVENT_SELECT_AUTHOR_FILTER_ON_MERGE_REQUEST_PAGE, {
        label: 'include',
      });
    },
    changeCheckboxInput(state) {
      this.toggleState = state;
      this.handleSelected(this.selectedAuthor);
    },
    handleSearch(searchTerm) {
      this.searchTerm = searchTerm;
      getCachedDropdownData();
    },
    handleReset() {
      this.toggleState = false;
      this.setQuery({ key: AUTHOR_PARAM, value: '' });
      this.setQuery({ key: NOT_AUTHOR_PARAM, value: '' });
      this.applyQuery();
    },
  },
  AUTHOR_PARAM,
};
</script>

<template>
  <div class="gl-relative gl-pb-0 md:gl-pt-0">
    <div class="gl-mb-2 gl-text-sm gl-font-bold" data-testid="author-filter-title">
      {{ s__('GlobalSearch|Author') }}
    </div>
    <filter-dropdown
      :list-data="authors"
      :errors="errors"
      :header-text="s__('GlobalSearch|Author')"
      :search-branch-text="showDropdownPlaceholderText"
      :selected-branch="selectedAuthor"
      :icon="showDropdownPlaceholderIcon"
      :is-loading="isLoading"
      :has-api-search="true"
      @search="handleSearch"
      @selected="handleSelected"
      @shown="getCachedDropdownData"
      @reset="handleReset"
    />
    <gl-form-checkbox
      v-model="toggleState"
      class="gl-mb-0 gl-inline-flex gl-w-full gl-grow gl-justify-between gl-pt-4"
      @input="changeCheckboxInput"
    >
      <span v-gl-tooltip="$options.i18n.toggleTooltip" data-testid="branch">
        {{ s__('GlobalSearch|Author not included') }}
      </span>
    </gl-form-checkbox>
  </div>
</template>
