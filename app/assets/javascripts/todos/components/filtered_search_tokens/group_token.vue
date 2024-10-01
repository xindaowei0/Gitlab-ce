<script>
import { __ } from '~/locale';
import searchGroupsQuery from '../queries/search_groups.query.graphql';
import AsyncToken from './async_token.vue';

export default {
  i18n: {
    suggestionsFetchError: __('There was a problem fetching groups.'),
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
    defaultGroups() {
      return this.config.defaultGroups || [];
    },
  },
  methods: {
    fetchGroups(search = '') {
      return this.$apollo
        .query({
          query: searchGroupsQuery,
          variables: { search },
        })
        .then(({ data }) => data.groups.nodes);
    },
    displayValue(group) {
      return group?.fullName;
    },
  },
};
</script>

<template>
  <async-token
    :config="config"
    :value="value"
    :active="active"
    :default-suggestions="defaultGroups"
    :initial-suggestions="config.initialGroups"
    :fetch-suggestions="fetchGroups"
    :suggestions-fetch-error="$options.i18n.suggestionsFetchError"
    v-bind="$attrs"
    v-on="$listeners"
  >
    <template #token-value="{ inputValue, activeTokenValue }">
      {{ activeTokenValue ? displayValue(activeTokenValue) : inputValue }}
    </template>
    <template #suggestion-display-name="{ suggestion }">
      {{ suggestion.fullName }}
    </template>
  </async-token>
</template>
