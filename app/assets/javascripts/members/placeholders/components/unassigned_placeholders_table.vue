<script>
import { createAlert } from '~/alert';
import { s__ } from '~/locale';

import { DEFAULT_PAGE_SIZE } from '~/members/constants';
import { getParameterByName } from '~/lib/utils/url_utility';
import {
  PLACEHOLDER_STATUS_FAILED,
  QUERY_PARAM_FAILED,
  PLACEHOLDER_USER_STATUS,
} from '~/import_entities/import_groups/constants';
import importSourceUsersQuery from '../graphql/queries/import_source_users.query.graphql';
import PlaceholdersTable from './placeholders_table.vue';

export default {
  name: 'UnassignedPlaceholdersTable',
  components: { PlaceholdersTable },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      cursor: {
        before: null,
        after: null,
      },
    };
  },

  apollo: {
    sourceUsers: {
      query: importSourceUsersQuery,
      variables() {
        return {
          fullPath: this.fullPath,
          ...this.cursor,
          [this.cursor.before ? 'last' : 'first']: DEFAULT_PAGE_SIZE,
          statuses: this.queryStatuses,
        };
      },
      update(data) {
        return data.namespace?.importSourceUsers;
      },
      error() {
        createAlert({
          message: s__('UserMapping|There was a problem fetching placeholder users.'),
        });
      },
    },
  },

  computed: {
    isLoading() {
      return Boolean(this.$apollo.queries.sourceUsers.loading);
    },
    nodes() {
      return this.sourceUsers?.nodes || [];
    },
    pageInfo() {
      return this.sourceUsers?.pageInfo || {};
    },
    queryStatuses() {
      if (getParameterByName('status') === QUERY_PARAM_FAILED) {
        return [PLACEHOLDER_STATUS_FAILED];
      }

      return PLACEHOLDER_USER_STATUS.UNASSIGNED;
    },
  },
  methods: {
    confirm(item) {
      this.$emit('confirm', item);
    },

    onPrevPage() {
      this.cursor = {
        before: this.sourceUsers.pageInfo.startCursor,
        after: null,
      };
    },

    onNextPage() {
      this.cursor = {
        after: this.sourceUsers.pageInfo.endCursor,
        before: null,
      };
    },
  },
};
</script>

<template>
  <placeholders-table
    key="unassigned"
    :items="nodes"
    :page-info="pageInfo"
    :is-loading="isLoading"
    @confirm="confirm"
    @prev="onPrevPage"
    @next="onNextPage"
  />
</template>
