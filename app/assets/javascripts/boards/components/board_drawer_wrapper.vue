<script>
import { union } from 'lodash';
import activeBoardItemQuery from 'ee_else_ce/boards/graphql/client/active_board_item.query.graphql';
import setActiveBoardItemMutation from 'ee_else_ce/boards/graphql/client/set_active_board_item.mutation.graphql';
import { TYPE_ISSUE } from '~/issues/constants';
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
    };
  },
  apollo: {
    activeBoardItem: {
      query: activeBoardItemQuery,
      variables: {
        isIssue: true,
      },
      update(data) {
        return data.activeBoardItem;
      },
    },
  },
  computed: {
    apolloClient() {
      return this.$apollo.getClient();
    },
  },
  methods: {
    async onDrawerClosed() {
      const item = this.activeBoardItem;

      await this.$apollo.mutate({
        mutation: setActiveBoardItemMutation,
        variables: {
          boardItem: null,
          listId: null,
        },
      });

      if (item.listId !== this.closedListId) {
        await this.refetchAffectedLists(item);
      }
      this.affectedListTypes = [];
      this.updatedAttributeIds = [];
    },
    onAttributeUpdated({ ids, type }) {
      if (!this.affectedListTypes.includes(type)) {
        this.affectedListTypes.push(type);
      }
      this.updatedAttributeIds = union(this.updatedAttributeIds, ids);
    },
    refetchAffectedLists(item) {
      if (!this.affectedListTypes.length) {
        return;
      }

      const affectedLists = identifyAffectedLists({
        client: this.apolloClient,
        item,
        issuableType: 'issue',
        affectedListTypes: this.affectedListTypes,
        updatedAttributeIds: this.updatedAttributeIds,
      });

      if (this.backlogListId && !affectedLists.includes(this.backlogListId)) {
        affectedLists.push(this.backlogListId);
      }

      this.apolloClient.refetchQueries({
        updateCache(cache) {
          affectedLists.forEach((listId) => {
            cache.evict({
              id: cache.identify({
                __typename: 'BoardList',
                id: listId,
              }),
              fieldName: 'issues',
            });
            cache.evict({
              id: cache.identify({
                __typename: 'BoardList',
                id: listId,
              }),
              fieldName: 'issuesCount',
            });
          });
        },
      });
    },
    onIssuableDeleted() {
      const { activeBoardItem } = this;
      this.apolloClient.refetchQueries({
        updateCache(cache) {
          cache.evict({ id: cache.identify(activeBoardItem) });
        },
      });
    },
  },
  render() {
    return this.$scopedSlots.default({
      activeIssuable: this.activeBoardItem,
      onDrawerClosed: this.onDrawerClosed,
      onAttributeUpdated: this.onAttributeUpdated,
      onIssuableDeleted: this.onIssuableDeleted,
    });
  },
};
</script>
