<script>
import { __ } from '~/locale';
import searchProjectsQuery from '../queries/search_projects.query.graphql';
import AsyncToken from './async_token.vue';

export default {
  i18n: {
    suggestionsFetchError: __('There was a problem fetching projects.'),
  },
  components: {
    AsyncToken,
  },
  props: {
    config: {
      type: Object,
      required: true,
    },
    value: {
      type: Object,
      required: true,
    },
    active: {
      type: Boolean,
      required: true,
    },
  },
  computed: {
    defaultProjects() {
      return this.config.defaultProjects || [];
    },
  },
  methods: {
    fetchProjects(search = '') {
      return this.$apollo
        .query({
          query: searchProjectsQuery,
          variables: { search },
        })
        .then(({ data }) => data.projects.nodes);
    },
    displayValue(project) {
      return project?.name;
    },
  },
};
</script>

<template>
  <async-token
    :config="config"
    :value="value"
    :active="active"
    :default-suggestions="defaultProjects"
    :initial-suggestions="config.initialProjects"
    :fetch-suggestions="fetchProjects"
    :suggestions-fetch-error="$options.i18n.suggestionsFetchError"
    v-bind="$attrs"
    v-on="$listeners"
  >
    <template #token-value="{ inputValue, activeTokenValue }">
      {{ activeTokenValue ? displayValue(activeTokenValue) : inputValue }}
    </template>
    <template #suggestion-display-name="{ suggestion }">
      {{ suggestion.name }}
    </template>
  </async-token>
</template>
