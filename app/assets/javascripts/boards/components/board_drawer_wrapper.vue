<script>
import { union } from 'lodash';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import activeBoardItemQuery from 'ee_else_ce/boards/graphql/client/active_board_item.query.graphql';
import setActiveBoardItemMutation from 'ee_else_ce/boards/graphql/client/set_active_board_item.mutation.graphql';
import { TYPE_ISSUE } from '~/issues/constants';
import { ListType } from 'ee_else_ce/boards/constants';
import { identifyAffectedLists } from '../graphql/cache_updates';

export default {
  name: 'BoardDrawerWrapper',
  inject: {
    issuableType: {
      default: TYPE_ISSUE,
    },
  },
  props: {
    backlogListId: {
      type: String,
      required: true,
    },
    closedListId: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      affectedListTypes: [],
      updatedAttributeIds: [],
      pendingMutations: [],
      wasItemUpdated: false,
    };
  },
  apollo: {
    // eslint-disable-next-line @gitlab/vue-no-undef-apollo-properties
    activeBoardItem: {
      query: activeBoardItemQuery,
      variables() {
        return {
          isIssue: this.isIssue,
        };
      },
    },
  },
  computed: {
    apolloClient() {
      return this.$apollo.getClient();
    },
    isIssue() {
      return this.issuableType === TYPE_ISSUE;
    },
    typename() {
      return this.isIssue ? 'BoardList' : 'EpicList';
    },
    issuableListName() {
      return `${this.issuableType}s`;
    },
    metadataFieldName() {
      return this.isIssue ? 'issuesCount' : 'metadata';
    },
  },
  methods: {
    async onDrawerClosed() {
      const item = this.activeBoardItem;

      if (!item) {
        return;
      }

      await this.$apollo.mutate({
        mutation: setActiveBoardItemMutation,
        variables: {
          boardItem: null,
          listId: null,
        },
      });

      // Wait for any pending mutations to complete before refetching
      if (this.pendingMutations.length > 0) {
        try {
          await Promise.all(this.pendingMutations);
        } catch (error) {
          Sentry.captureException(error);
        }
      }

      // Evict updated item from cache to force a refresh
      if (this.wasItemUpdated) {
        try {
          this.apolloClient.cache.evict({ id: this.apolloClient.cache.identify(item) });
          this.apolloClient.cache.gc();
        } catch (error) {
          Sentry.captureException(error);
        }
      }

      // Refetch affected lists
      if (item.listId !== this.closedListId || this.affectedListTypes.includes(ListType.closed)) {
        await this.refetchAffectedLists(item);
      }

      // After a short delay, refetch again to catch any mutations that finish later
      setTimeout(() => {
        this.apolloClient.reFetchObservableQueries();
      }, 300);

      this.affectedListTypes = [];
      this.updatedAttributeIds = [];
      this.pendingMutations = [];
    },
    onAttributeUpdated({ ids, type, pendingMutation }) {
      this.wasItemUpdated = true;
      if (!this.affectedListTypes.includes(type)) {
        this.affectedListTypes.push(type);
      }
      this.updatedAttributeIds = union(this.updatedAttributeIds, ids);

      // If there's a pending mutation, track it
      if (pendingMutation && pendingMutation instanceof Promise) {
        this.pendingMutations.push(pendingMutation);
      }
    },
    refetchAffectedLists(item) {
      if (!item || (!this.affectedListTypes.length && !this.updatedAttributeIds.length)) {
        return;
      }

      const affectedLists = identifyAffectedLists({
        client: this.apolloClient,
        item,
        issuableType: this.issuableType,
        affectedListTypes: this.affectedListTypes,
        updatedAttributeIds: this.updatedAttributeIds,
      });

      if (this.backlogListId && !affectedLists.includes(this.backlogListId)) {
        affectedLists.push(this.backlogListId);
      }

      if (this.closedListId && this.affectedListTypes.includes(ListType.closed)) {
        affectedLists.push(this.closedListId);
      }

      this.apolloClient.refetchQueries({
        updateCache: (cache) => {
          // First evict the item itself
          cache.evict({ id: cache.identify(item) });

          // Then evict the affected lists
          affectedLists.forEach((listId) => {
            cache.evict({
              id: cache.identify({
                __typename: this.typename,
                id: listId,
              }),
              fieldName: this.issuableListName,
            });
            cache.evict({
              id: cache.identify({
                __typename: this.typename,
                id: listId,
              }),
              fieldName: this.metadataFieldName,
            });
          });

          cache.gc();
        },
      });
    },
    onStateUpdated() {
      this.affectedListTypes.push(ListType.closed);
    },
  },
  render() {
    return this.$scopedSlots.default({
      activeIssuable: this.activeBoardItem,
      onDrawerClosed: this.onDrawerClosed,
      onAttributeUpdated: this.onAttributeUpdated,
      onIssuableDeleted: this.refetchAffectedLists,
      onStateUpdated: this.onStateUpdated,
    });
  },
};
</script>
