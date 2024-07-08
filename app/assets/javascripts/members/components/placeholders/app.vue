<script>
import { GlBadge, GlTab, GlTabs, GlButton, GlModalDirective } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { s__ } from '~/locale';

import importSourceUsersQuery from '../../placeholders/graphql/queries/import_source_users.query.graphql';
import PlaceholdersTable from './placeholders_table.vue';
import CsvUploadModal from './csv_upload_modal.vue';

const UPLOAD_CSV_PLACEHOLDERS_MODAL_ID = 'upload-placeholders-csv-modal';

const DEFAULT_PAGE_SIZE = 20;

export default {
  name: 'PlaceholdersTabApp',
  components: {
    GlBadge,
    GlTab,
    GlTabs,
    GlButton,
    PlaceholdersTable,
    CsvUploadModal,
  },
  directives: {
    GlModal: GlModalDirective,
  },
  inject: ['group'],
  data() {
    return {
      selectedTabIndex: 0,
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
          fullPath: this.group.path,
          ...this.cursor,
          [this.cursor.before ? 'last' : 'first']: DEFAULT_PAGE_SIZE,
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
    tabCount() {
      // WIP: https://gitlab.com/groups/gitlab-org/-/epics/12378
      return 0;
    },
    isLoading() {
      return Boolean(this.$apollo.queries.sourceUsers.loading);
    },
    nodes() {
      return this.sourceUsers?.nodes || [];
    },
    pageInfo() {
      return this.sourceUsers?.pageInfo || {};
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
  uploadCsvModalId: UPLOAD_CSV_PLACEHOLDERS_MODAL_ID,
};
</script>

<template>
  <gl-tabs v-model="selectedTabIndex" nav-class="gl-flex-grow-1 gl-align-items-center gl-mt-3">
    <gl-tab>
      <template #title>
        <span>{{ s__('UserMapping|Awaiting reassignment') }}</span>
        <gl-badge class="gl-tab-counter-badge">{{ tabCount }}</gl-badge>
      </template>

      <placeholders-table
        key="unassigned"
        :items="nodes"
        :page-info="pageInfo"
        :is-loading="isLoading"
        @prev="onPrevPage"
        @next="onNextPage"
      />
    </gl-tab>

    <gl-tab>
      <template #title>
        <span>{{ s__('UserMapping|Reassigned') }}</span>
        <gl-badge class="gl-tab-counter-badge">{{ tabCount }}</gl-badge>
      </template>

      <placeholders-table
        key="assigned"
        reassigned
        :items="nodes"
        :page-info="pageInfo"
        :is-loading="isLoading"
        @prev="onPrevPage"
        @next="onNextPage"
      />
    </gl-tab>

    <template #tabs-end>
      <gl-button
        v-gl-modal="$options.uploadCsvModalId"
        variant="link"
        icon="media"
        class="gl-ml-auto"
      >
        {{ s__('UserMapping|Reassign with CSV file') }}
      </gl-button>
      <csv-upload-modal :modal-id="$options.uploadCsvModalId" />
    </template>
  </gl-tabs>
</template>
