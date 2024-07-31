<script>
import { createAlert } from '~/alert';
import { s__ } from '~/locale';

import { DEFAULT_PAGE_SIZE } from '~/members/constants';
import { PLACEHOLDER_USER_STATUS } from '~/import_entities/import_groups/constants';

import importSourceUsersQuery from '../graphql/queries/import_source_users.query.graphql';
import PlaceholdersTable from './placeholders_table.vue';

export default {
  name: 'ReassignedPlaceholdersTable',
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
      return PLACEHOLDER_USER_STATUS.REASSIGNED;
    },
  },
  methods: {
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
    key="reassigned"
    reassigned
    :items="nodes"
    :page-info="pageInfo"
    :is-loading="isLoading"
    @prev="onPrevPage"
    @next="onNextPage"
  />
</template>
