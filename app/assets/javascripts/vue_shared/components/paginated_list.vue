<script>
import { s__ } from '~/locale';
import PaginationLinks from '~/vue_shared/components/pagination_links.vue';
import { rest } from 'underscore';
import { GlSearchBoxByType } from '@gitlab/ui/dist/index';

export default {
  name: 'PaginatedList',
  components: {
    PaginationLinks,
    GlSearchBoxByType,
  },
  props: {
    list: {
      type: Array,
      required: true,
    },
    perPage: {
      type: Number,
      required: false,
      default: 10,
    },
    page: {
      type: Number,
      required: false,
      default: 1,
    },
    filterable: {
      type: Boolean,
      required: false,
      default: true,
    },
    filterKey: {
      type: String,
      required: false,
      default: 'name',
    },
    emptyMessage: {
      type: String,
      required: false,
      default: s__('PaginatedList|There are currently no items.'),
    },
    emptySearchMessage: {
      type: String,
      required: false,
      default: s__('PaginatedList|There are currently no items that match.'),
    },
  },
  data() {
    return {
      pageIndex: this.page,
      queryStr: '',
    };
  },
  computed: {
    filteredList() {
      return this.$props.list.filter(listItem =>
        listItem[this.$props.filterKey].toLowerCase().includes(this.queryStr.toLowerCase()),
      );
    },
    paginatedList() {
      const offset = (this.pageIndex - 1) * this.perPage;
      return rest(this.filteredList, offset).slice(0, this.perPage);
    },
    total() {
      return this.$props.list.length;
    },
    filterTotal() {
      return this.filteredList.length;
    },
  },
  methods: {
    change(page) {
      this.pageIndex = page;
    },
    query(queryStr) {
      this.pageIndex = 1;
      this.queryStr = queryStr;
    },
  },
};
</script>

<template>
  <div>
    <div class="row-content-block second-block d-sm-flex justify-content-between">
      <slot name="header"></slot>
      <gl-search-box-by-type v-if="filterable" class="mt-3 mt-sm-0" @input="query" />
    </div>

    <slot name="subheader"></slot>

    <ul class="list-group list-group-flush list-unstyled">
      <li v-for="listItem in paginatedList" :key="listItem.name">
        <slot :listItem="listItem"></slot>
      </li>
    </ul>

    <pagination-links
      :change="change"
      :page-info="{ perPage, total: filterTotal, page: pageIndex }"
      class="d-flex justify-content-center prepend-top-default"
    />
    <div v-if="total === 0" class="bs-callout bs-callout-warning mt-3 empty-message">
      {{ emptyMessage }}
    </div>
    <div
      v-if="total > 0 && filterTotal === 0"
      class="bs-callout bs-callout-warning mt-3 empty-search"
    >
      {{ emptySearchMessage }}
    </div>
  </div>
</template>
