<script>
import { GlCollapsibleListbox, GlBadge } from '@gitlab/ui';
import { produce } from 'immer';
import { createAlert } from '~/alert';
import { __, s__ } from '~/locale';
import getBranches from '../graphql/queries/get_branches.query.graphql';

const BRANCH_PAGINATION_LIMIT = 5;

export default {
  components: {
    GlCollapsibleListbox,
    GlBadge,
  },
  inject: ['projectBranchCount'],
  model: {
    prop: 'selected',
    event: 'select',
  },
  props: {
    id: {
      type: String,
      required: false,
      default: null,
    },
    selected: {
      type: String,
      required: false,
      default: null,
    },
    defaultBranch: {
      type: String,
      required: false,
      default: null,
    },
    projectPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      availableBranches: [],
      branch: this.selected,
      pageCounter: 0,
      searchTerm: '',
    };
  },
  apollo: {
    availableBranches: {
      query: getBranches,
      variables() {
        return {
          offset: 0,
          fullPath: this.projectPath,
          limit: BRANCH_PAGINATION_LIMIT,
          searchPattern: this.searchTerm ? `*${this.searchTerm}*` : '*',
        };
      },
      update(data) {
        return data.project?.repository?.branchNames || [];
      },
      result() {
        this.pageCounter += 1;
      },
      error(error) {
        this.onFetchError(error);
      },
    },
  },
  computed: {
    infiniteScroll() {
      return this.availableBranches.length > 0;
    },
    items() {
      return [
        {
          text: s__('PipelineCharts|All branches'),
          value: '',
        },
        ...this.availableBranches.map((branch) => ({
          text: branch,
          value: branch,
        })),
      ];
    },
    loading() {
      return this.$apollo.queries.availableBranches.loading;
    },
  },
  methods: {
    fetchNextBranches() {
      if (
        this.loading ||
        this.searchTerm.length > 0 ||
        this.availableBranches.length >= this.projectBranchCount
      ) {
        return;
      }

      this.$apollo.queries.availableBranches
        .fetchMore({
          variables: {
            offset: this.pageCounter * BRANCH_PAGINATION_LIMIT,
          },
          updateQuery(previousResult, { fetchMoreResult }) {
            const previousBranches = previousResult.project.repository.branchNames;
            const newBranches = fetchMoreResult.project.repository.branchNames;

            return produce(fetchMoreResult, (draftData) => {
              draftData.project.repository.branchNames = previousBranches.concat(newBranches);
            });
          },
        })
        .catch((error) => {
          this.onFetchError(error);
        });
    },
    selectBranch(branch) {
      this.$emit(this.$options.model.event, branch);
    },
    async setSearchTerm(newSearchTerm) {
      this.searchTerm = newSearchTerm.trim();
      this.pageCounter = 0;
    },
    onFetchError(error) {
      createAlert({
        message: __('Unable to fetch branch list for this project.'),
        captureError: true,
        error,
      });
    },
  },
};
</script>

<template>
  <div>
    <gl-collapsible-listbox
      :id="id"
      v-model="branch"
      searchable
      :items="items"
      :title="__('Switch branch')"
      :toggle-text="branch"
      :search-placeholder="s__('Branches|Filter by branch name')"
      :no-results-text="__('Unable to fetch branch list for this project.')"
      :infinite-scroll-loading="loading"
      :infinite-scroll="infiniteScroll"
      @select="selectBranch"
      @search="setSearchTerm"
      @bottom-reached="fetchNextBranches"
    >
      <template #list-item="{ item }">
        {{ item.text }}
        <gl-badge v-if="item.value === defaultBranch">{{ s__('Branches|default') }}</gl-badge>
      </template>
    </gl-collapsible-listbox>
  </div>
</template>
