<script>
import { GlKeysetPagination, GlLink, GlSprintf } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { helpPagePath } from '~/helpers/help_page_helper';
import { s__ } from '~/locale';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import getAuthLogsQuery from '../graphql/queries/get_auth_logs.query.graphql';

const ENTRIES_PER_PAGE = 20;

export default {
  components: {
    GlKeysetPagination,
    GlLink,
    GlSprintf,
    CrudComponent,
  },
  inject: {
    projectFullPath: {
      type: String,
      required: false,
      default: '', // TODO: Change this once the GraphQL query is available
    },
  },
  data() {
    return {
      authLogs: [],
      cursor: {
        first: ENTRIES_PER_PAGE,
        after: null,
        last: null,
        before: null,
      },
      pageInfo: {},
    };
  },
  apollo: {
    authLogs: {
      query: getAuthLogsQuery, // TODO: Change this to the correct query
      variables() {
        return this.queryVariables;
      },
      result({ data }) {
        this.pageInfo = data?.project?.ciCdSettings.logs?.pageInfo;
      },
      update(data) {
        return data?.project?.ciCdSettings.logs?.nodes || [];
      },
      error() {
        createAlert({
          message: s__('CICD|There was a problem fetching authentication logs.'),
        });
      },
    },
  },
  i18n: {
    cardHeaderTitle: s__('CICD|Authentication log'),
    cardHeaderDescription: s__(
      'CICD|Authentication events from the last 30 days. %{linkStart}Learn more.%{linkEnd}',
    ),
  },
  computed: {
    ciJobTokenHelpPage() {
      return helpPagePath('ci/jobs/ci_job_token'); // TODO: Missing doc page
    },
    showPagination() {
      return this.pageInfo?.hasPreviousPage || this.pageInfo?.hasNextPage;
    },
    queryVariables() {
      return {
        fullPath: this.projectFullPath,
        ...this.cursor,
      };
    },
  },
  methods: {
    nextPage(item) {
      this.cursor = {
        first: ENTRIES_PER_PAGE,
        after: item,
        last: null,
        before: null,
      };
    },
    prevPage(item) {
      this.cursor = {
        first: null,
        after: null,
        last: ENTRIES_PER_PAGE,
        before: item,
      };
    },
  },
};
</script>
<template>
  <div>
    <crud-component :title="$options.i18n.cardHeaderTitle" class="gl-mt-5">
      <template #description>
        <gl-sprintf :message="$options.i18n.cardHeaderDescription">
          <template #link="{ content }">
            <gl-link :href="ciJobTokenHelpPage" class="inline-link" target="_blank">{{
              content
            }}</gl-link>
          </template>
        </gl-sprintf>
      </template>
    </crud-component>
    <gl-keyset-pagination
      v-if="showPagination"
      v-bind="pageInfo"
      class="gl-mt-3 gl-self-center"
      @prev="prevPage"
      @next="nextPage"
    />
  </div>
</template>
