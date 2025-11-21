<script>
import { s__ } from '~/locale';
import { GlFilteredSearch, GlKeysetPagination, GlSorting } from '@gitlab/ui';
import AccessTokens from '~/vue_shared/access_tokens/components/access_tokens.vue';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import getUserPersonalAccessTokens from '../graphql/get_user_personal_access_tokens.query.graphql';
import PageHeading from '~/vue_shared/components/page_heading.vue';
import Table from './table.vue';
import DetailsDrawer from './details_drawer.vue';
import { DEFAULT_FILTER, FILTER_OPTIONS, SORT_OPTIONS, DEFAULT_SORT, PAGE_SIZE } from '../constants';
import { TYPENAME_USER } from '~/graphql_shared/constants';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { createAlert, VARIANT_DANGER } from '~/alert';

export default {
  name: 'PersonalAccessTokensApp',
  components: { 
    GlFilteredSearch,
    GlSorting,
    GlKeysetPagination,
    PageHeading,
    Table,
    DetailsDrawer,
    AccessTokens,
    CrudComponent
  },
  mixins: [glFeatureFlagsMixin()],
  props: AccessTokens.props,
  data() {
    return {
      tokens: {
        list: [],
        pageInfo: {},
      },
      selectedToken: null,
      filter: DEFAULT_FILTER,
      sort: DEFAULT_SORT,
      pagination: {
        first: PAGE_SIZE,
        after: null,
        last: null,
        before: null,
      },
    };
  },
  apollo: {
    tokens: {
      query: getUserPersonalAccessTokens,
      variables() {
        return {
          id: convertToGraphQLId(TYPENAME_USER, gon.current_user_id),
          sort: this.currentSort,
          ...this.filterVariables,
          ...this.pagination
        }
      },
      update(data) {
        const { nodes, pageInfo } = data?.user?.personalAccessTokens || {};
        return {
          list: nodes,
          pageInfo,
        };
      },
      error() {
        createAlert({
          message: this.$options.i18n.fetchError,
          variant: VARIANT_DANGER
        });
      }
    },
  },
  computed: {
    isLoading() {
      return Boolean(this.$apollo.queries.tokens.loading);
    },
    currentSort() {
      const sortingColumn = this.sort.value.toUpperCase();
      const sortingDirection = this.sort.isAsc ? 'ASC' : 'DESC';
      return `${sortingColumn}_${sortingDirection}`;
    },
    showPagination() {
      return this.tokens?.pageInfo?.hasNextPage || this.tokens?.pageInfo?.hasPreviousPage;
    },
    filterVariables() {
      return Object.fromEntries(
        this.filter.flatMap(filterToken => {
          const { type, value } = filterToken;

          if (!value?.data) return [];

          return [[type, value.data]];
        })
      );
    }
  },
  methods: {
    handleFilter() {
      this.$apollo.queries.tokens.refetch();
    },
    handleSortChange(value) {
      this.sort.value = value;
    },
    handleSortDirectionChange(value) {
      this.sort.isAsc = value;
    },
    onNextPage(item) {
      this.pagination = {
        first: PAGE_SIZE,
        after: item,
        last: null,
        before: null,
      };
    },
    onPrevPage(item) {
      this.pagination = {
        first: null,
        after: null,
        last: PAGE_SIZE,
        before: item,
      };
    },
    openDrawer(token) {
      this.selectedToken = token;
    },
    closeDrawer() {
      this.selectedToken = null;
    }
  },
  i18n: {
    pageTitle: s__('AccessTokens|Personal access tokens'),
    pageDescription: s__(
      'AccessTokens|You can generate a personal access token for each application you use that needs access to the GitLab API. You can also use personal access tokens to authenticate against Git over HTTP. They are the only accepted password when you have Two-Factor Authentication (2FA) enabled.',
    ),
    searchPlaceholder: s__('AccessTokens|Search or filter access tokens…'),
    fetchError: s__('AccessTokens|An error occurred while fetching the tokens.')
  },
  FILTER_OPTIONS,
  SORT_OPTIONS
};
</script>

<template>
  <div v-if="glFeatures.fineGrainedPersonalAccessTokens" class="gl-mb-5">
    <page-heading :heading="$options.i18n.pageTitle">
      <template #description>
        {{ $options.i18n.pageDescription }}
      </template>
    </page-heading>
    
    <div class="gl-my-5 gl-flex gl-flex-col gl-gap-3 @md/panel:gl-flex-row">
      <gl-filtered-search
        class="gl-min-w-0 gl-grow"
        v-model="filter"
        :placeholder="$options.i18n.searchPlaceholder"
        :available-tokens="$options.FILTER_OPTIONS"
        terms-as-tokens
        @submit="handleFilter"
        @clear="handleFilter"
      />
      <gl-sorting
        block
        dropdown-class="gl-w-full  !gl-flex"
        :is-ascending="sort.isAsc"
        :sort-by="sort.value"
        :sort-options="$options.SORT_OPTIONS"
        @sortByChange="handleSortChange"
        @sortDirectionChange="handleSortDirectionChange"
      />
    </div>
    
    <crud-component :title="s__('AccessTokens|Personal access tokens')">
  
      <tokens-table 
        class="gl-mb-5" 
        :tokens="tokens.list" 
        :loading="isLoading"
        @select="openDrawer"
      />

      <token-details-drawer :token="selectedToken" @close="closeDrawer" />

      <template #pagination>
        <gl-keyset-pagination
          v-if="showPagination"
          v-bind="tokens.pageInfo"
          @prev="onPrevPage"
          @next="onNextPage"
        />
      </template>
    </crud-component>
  </div>
  <access-tokens v-bind="$props" v-else />
</template>
