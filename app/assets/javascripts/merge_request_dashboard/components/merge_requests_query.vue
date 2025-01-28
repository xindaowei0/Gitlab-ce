<script>
import { QUERIES } from '../constants';

const PER_PAGE = 20;

export default {
  apollo: {
    $subscribe: {
      // eslint-disable-next-line @gitlab/vue-no-undef-apollo-properties
      currentUserUpdated: {
        query() {
          return QUERIES[this.query].subscription;
        },
        skip() {
          return this.mergeRequests === null || !QUERIES[this.query].subscription;
        },
        variables() {
          return {
            ...this.variables,
            viaSubscription: true,
            perPage: PER_PAGE,
          };
        },
        result({ data: { currentUserMergeRequestAssigneeUpdated } }) {
          if (!currentUserMergeRequestAssigneeUpdated) return;

          this.fromSubscription = true;
          this.currentMergeRequestIds = this.mergeRequests.nodes.map(
            (mergeRequest) => mergeRequest.id,
          );

          this.$apollo.queries.mergeRequests.refetch({
            perPage: Math.min(
              100,
              Math.ceil(this.mergeRequests.nodes.length / PER_PAGE) * PER_PAGE,
            ),
          });

          if (!this.hideCount) {
            this.$apollo.queries.count.refetch();
          }
        },
      },
    },
    mergeRequests: {
      query() {
        return QUERIES[this.query].dataQuery;
      },
      update(d) {
        return d.currentUser?.mergeRequests || {};
      },
      variables() {
        return {
          ...this.variables,
          perPage: PER_PAGE,
        };
      },
      error() {
        this.error = true;
      },
      result({ data }) {
        if (this.fromSubscription) {
          this.newMergeRequestIds = data?.currentUser?.mergeRequests?.nodes.reduce(
            (acc, mergeRequest) => {
              if (!this.currentMergeRequestIds.includes(mergeRequest.id)) {
                acc.push(mergeRequest.id);
              }

              return acc;
            },
            [],
          );
          this.fromSubscription = false;
        }
      },
    },
    count: {
      context: {
        batchKey: 'MergeRequestListsCounts',
      },
      query() {
        return QUERIES[this.query].countQuery;
      },
      update(d) {
        return d.currentUser?.mergeRequests?.count;
      },
      variables() {
        return {
          ...this.variables,
          perPage: PER_PAGE,
        };
      },
      skip() {
        return this.hideCount;
      },
    },
  },
  props: {
    query: {
      type: String,
      required: true,
    },
    variables: {
      type: Object,
      required: true,
    },
    hideCount: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      mergeRequests: null,
      currentMergeRequestIds: [],
      newMergeRequestIds: [],
      count: null,
      error: false,
      fromSubscription: false,
    };
  },
  computed: {
    isLoading() {
      return this.$apollo.queries.mergeRequests.loading;
    },
    hasNextPage() {
      return this.mergeRequests?.pageInfo?.hasNextPage;
    },
  },
  methods: {
    async loadMore() {
      await this.$apollo.queries.mergeRequests.fetchMore({
        variables: {
          ...this.variables,
          perPage: PER_PAGE,
          afterCursor: this.mergeRequests?.pageInfo?.endCursor,
        },
      });
    },
  },
  render() {
    return this.$scopedSlots.default({
      mergeRequests: this.mergeRequests?.nodes || [],
      newMergeRequestIds: this.newMergeRequestIds || [],
      count: this.count,
      hasNextPage: this.hasNextPage,
      loadMore: this.loadMore,
      loading: this.isLoading,
      error: this.error,
    });
  },
};
</script>
