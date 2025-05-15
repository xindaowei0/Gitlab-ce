<script>
import { createAlert } from '~/alert';
import { s__ } from '~/locale';
import { convertNodeIdsFromGraphQLIds } from '~/graphql_shared/utils';
import UsersTable from '~/vue_shared/components/users_table/users_table.vue';
import getUsersGroupAndProjectCountsQuery from '../graphql/queries/get_users_group_and_project_counts.query.graphql';
import UserActions from './user_actions.vue';

export default {
  components: {
    UsersTable,
    UserActions,
  },
  props: {
    users: {
      type: Array,
      required: false,
      default: () => [],
    },
    paths: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      counts: {},
    };
  },
  apollo: {
    counts: {
      query: getUsersGroupAndProjectCountsQuery,
      variables() {
        return {
          usernames: this.users.map((user) => user.username),
        };
      },
      update(data) {
        const nodes = data?.users?.nodes || [];
        const parsedIds = convertNodeIdsFromGraphQLIds(nodes);

        return parsedIds.reduce((acc, { id, groupCount, projectCount }) => {
          acc[id] = { groupCount, projectCount };
          return acc;
        }, {});
      },
      error(error) {
        createAlert({
          message: this.$options.i18n.countFetchError,
          captureError: true,
          error,
        });
      },
      skip() {
        return !this.users.length;
      },
    },
  },
  computed: {
    countsLoading() {
      return this.$apollo.queries.counts.loading;
    },
  },
  i18n: {
    countFetchError: s__(
      'AdminUsers|Could not load user group and project counts. Please refresh the page to try again.',
    ),
  },
};
</script>

<template>
  <div>
    <users-table
      :users="users"
      :admin-user-path="paths.adminUser"
      :counts-loading="countsLoading"
      :counts="counts"
    >
      <template #user-actions="{ user }">
        <user-actions :user="user" :paths="paths" :show-button-labels="true" show-spacer />
      </template>
    </users-table>
  </div>
</template>
