<script>
import { GlFilteredSearch } from '@gitlab/ui';
import { setUrlParams, visitUrl } from '~/lib/utils/url_utility';
import { TOKENS } from 'ee_else_ce/admin/users/constants';
import { initializeValuesFromQuery } from 'ee_else_ce/admin/users/utils';

// Create a lookup object to look up tokens by their type.
const FILTER_TOKEN_TYPES = new Set(
  TOKENS.filter(({ isFilterToken }) => isFilterToken).map(({ type }) => type),
);

export default {
  components: { GlFilteredSearch },
  data() {
    const { tokens, sort } = initializeValuesFromQuery();

    return {
      tokens,
      sort,
    };
  },
  computed: {
    availableTokens() {
      const filterToken = this.tokens.find(({ type }) => FILTER_TOKEN_TYPES.has(type));

      return filterToken
        ? TOKENS.filter(({ isFilterToken, type }) => !isFilterToken || type === filterToken.type)
        : TOKENS;
    },
  },
  methods: {
    search(tokens) {
      const newParams = {};

      tokens.forEach((token) => {
        if (typeof token === 'string') {
          // If this is search text, set it as the search query.
          newParams.search_query = token;
        } else if (FILTER_TOKEN_TYPES.has(token.type)) {
          // If this is a filter token, set the filter querystring.
          newParams.filter = token.value.data;
        } else {
          // Otherwise, it's not a filter token. Set the querystring using the token type.
          newParams[token.type] = token.value.data;
        }
      });

      if (this.sort) {
        newParams.sort = this.sort;
      }

      const newUrl = setUrlParams(newParams, window.location.href, true);
      visitUrl(newUrl);
    },
  },
};
</script>

<template>
  <gl-filtered-search
    v-model="tokens"
    :placeholder="s__('AdminUsers|Search by name, email, or username')"
    :available-tokens="availableTokens"
    terms-as-tokens
    @submit="search"
  />
</template>
