<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import { debounce } from 'lodash';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { __ } from '~/locale';
import { SEARCH_DEBOUNCE } from '../constants';
import workItemDescriptionTemplatesListQuery from '../graphql/work_item_description_templates_list.query.graphql';

export default {
  name: 'WorkItemDescriptionTemplateListbox',
  components: {
    GlCollapsibleListbox,
  },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
    template: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      showListbox: false,
      descriptionTemplates: [],
      searchTerm: '',
    };
  },
  apollo: {
    descriptionTemplates: {
      query: workItemDescriptionTemplatesListQuery,
      variables() {
        return {
          fullPath: this.fullPath,
          search: this.searchTerm,
        };
      },
      skip() {
        return !this.showListbox;
      },
      update(data) {
        return data.namespace?.workItemDescriptionTemplates.nodes || [];
      },
      error(e) {
        Sentry.captureException(e);
      },
    },
  },
  computed: {
    loading() {
      return this.$apollo.queries.descriptionTemplates.loading;
    },
    searchLoading() {
      return this.loading && this.searchTerm;
    },
    toggleText() {
      return this.template || __('Choose a template');
    },
    items() {
      return this.descriptionTemplates.map(({ name }) => ({ value: name, text: name }));
    },
  },
  created() {
    this.debouncedSearch = debounce(this.handleSearch, SEARCH_DEBOUNCE);
  },
  beforeDestroy() {
    this.debouncedSearch?.cancel();
  },
  methods: {
    handleSelect(item) {
      this.$emit('selectTemplate', item);
    },
    handleSearch(searchTerm) {
      this.searchTerm = searchTerm;
    },
  },
  i18n: {
    headerText: __('Select template'),
  },
};
</script>

<template>
  <gl-collapsible-listbox
    :items="items"
    :toggle-text="toggleText"
    :header-text="$options.i18n.headerText"
    size="small"
    :selected="template"
    :loading="loading"
    searchable
    @shown="showListbox = true"
    @hidden="showListbox = false"
    @select="handleSelect"
    @search="debouncedSearch"
  />
</template>
