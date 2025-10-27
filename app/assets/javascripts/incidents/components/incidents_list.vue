<script>
import { GlButton, GlFilteredSearchToken, GlTooltipDirective } from '@gitlab/ui';
import { isEmpty } from 'lodash';
import { STATUS_CLOSED, STATUS_OPEN, STATUS_ALL } from '~/issues/constants';
import { visitUrl, mergeUrlParams, joinPaths } from '~/lib/utils/url_utility';
import { isValidDateString } from '~/lib/utils/datetime_utility';
import { s__, n__ } from '~/locale';
import { INCIDENT_SEVERITY } from '~/sidebar/constants';
import SeverityToken from '~/sidebar/components/severity/severity.vue';
import Tracking from '~/tracking';
import glFeatureFlagMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import IssuableList from '~/vue_shared/issuable/list/components/issuable_list_root.vue';
import { DEFAULT_PAGE_SIZE, issuableListTabs } from '~/vue_shared/issuable/list/constants';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import TooltipOnTruncate from '~/vue_shared/components/tooltip_on_truncate/tooltip_on_truncate.vue';
import {
  OPERATORS_IS,
  OPERATORS_IS_NOT_OR,
  TOKEN_TITLE_ASSIGNEE,
  TOKEN_TITLE_AUTHOR,
  TOKEN_TYPE_ASSIGNEE,
  TOKEN_TYPE_AUTHOR,
} from '~/vue_shared/components/filtered_search_bar/constants';
import {
  I18N,
  INCIDENT_STATUS_TABS,
  ESCALATION_STATUSES,
  INCIDENT_DETAILS_PATH,
  trackIncidentCreateNewOptions,
  trackIncidentListViewsOptions,
} from '../constants';
import getIncidentsCountByStatus from '../graphql/queries/get_count_by_status.query.graphql';
import getIncidents from '../graphql/queries/get_incidents.query.graphql';

const UserToken = () => import('~/vue_shared/components/filtered_search_bar/tokens/user_token.vue');

const MAX_VISIBLE_ASSIGNEES = 3;

export default {
  trackIncidentCreateNewOptions,
  trackIncidentListViewsOptions,
  i18n: I18N,
  issuableListTabs,
  components: {
    GlButton,
    IssuableList,
    SeverityToken,
    TimeAgoTooltip,
    TooltipOnTruncate,
    PublishedCell: () => import('ee_component/incidents/components/published_cell.vue'),
    ServiceLevelAgreementCell: () =>
      import('ee_component/vue_shared/components/incidents/service_level_agreement.vue'),
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [glFeatureFlagMixin()],
  inject: [
    'projectPath',
    'newIssuePath',
    'incidentTemplateName',
    'incidentType',
    'issuePath',
    'publishedAvailable',
    'emptyListSvgPath',
    'textQuery',
    'authorUsernameQuery',
    'assigneeUsernameQuery',
    'slaFeatureAvailable',
    'canCreateIncident',
  ],
  apollo: {
    incidents: {
      query: getIncidents,
      variables() {
        return {
          projectPath: this.projectPath,
          state: this.state,
          issueTypes: ['INCIDENT'],
          sort: this.sortKey,
          firstPageSize: this.pageParams.firstPageSize,
          lastPageSize: this.pageParams.lastPageSize,
          prevPageCursor: this.pageParams.prevPageCursor,
          nextPageCursor: this.pageParams.nextPageCursor,
        };
      },
      update({ project: { issues: { nodes = [], pageInfo = {} } = {} } = {} }) {
        return {
          list: nodes,
          pageInfo,
        };
      },
      error() {
        this.errored = true;
      },
      skip() {
        return isEmpty(this.pageParams);
      },
    },
    incidentsCount: {
      query: getIncidentsCountByStatus,
      variables() {
        return {
          projectPath: this.projectPath,
          issueTypes: ['INCIDENT'],
        };
      },
      update(data) {
        return data.project?.issueStatusCounts;
      },
    },
  },
  data() {
    return {
      errored: false,
      isErrorAlertDismissed: false,
      redirecting: false,
      incidents: {},
      incidentsCount: {},
      sortKey: 'CREATED_DESC',
      state: STATUS_OPEN,
      filterTokens: [],
      pageParams: {},
      pageSize: DEFAULT_PAGE_SIZE,
    };
  },
  computed: {
    loading() {
      return this.$apollo.queries.incidents.loading;
    },
    isEmpty() {
      return !this.incidents?.list?.length;
    },
    newIncidentPath() {
      const urlParams = {
        issuable_template: this.incidentTemplateName,
      };
      if (this.glFeatures.workItemViewForIssues) {
        // Work Items router needs type in all-caps
        urlParams.type = this.incidentType.toUpperCase();
      } else {
        urlParams['issue[issue_type]'] = this.incidentType;
      }
      return mergeUrlParams(urlParams, this.newIssuePath);
    },
    activeClosedTabHasNoIncidents() {
      const { all, closed } = this.incidentsCount || {};
      const isClosedTabActive = this.state === STATUS_CLOSED;

      return isClosedTabActive && all && !closed;
    },
    emptyStateData() {
      const {
        emptyState: { title, emptyClosedTabTitle, description, cannotCreateIncidentDescription },
        createIncidentBtnLabel,
      } = this.$options.i18n;

      if (this.activeClosedTabHasNoIncidents) {
        return { title: emptyClosedTabTitle };
      }
      if (!this.canCreateIncident) {
        return { title, description: cannotCreateIncidentDescription };
      }
      return {
        title,
        description,
        btnLink: this.newIncidentPath,
        btnText: createIncidentBtnLabel,
      };
    },
    isHeaderButtonVisible() {
      return this.canCreateIncident && (!this.isEmpty || this.activeClosedTabHasNoIncidents);
    },
    searchTokens() {
      return [
        {
          type: TOKEN_TYPE_AUTHOR,
          title: TOKEN_TITLE_AUTHOR,
          icon: 'pencil',
          token: UserToken,
          dataType: 'user',
          operators: OPERATORS_IS_NOT_OR,
          fullPath: this.projectPath,
          isProject: true,
          multiSelect: true,
        },
        {
          type: TOKEN_TYPE_ASSIGNEE,
          title: TOKEN_TITLE_ASSIGNEE,
          icon: 'user',
          token: UserToken,
          dataType: 'user',
          operators: OPERATORS_IS_NOT_OR,
          fullPath: this.projectPath,
          isProject: true,
          multiSelect: true,
        },
      ];
    },
    sortOptions() {
      return [
        {
          id: 'CREATED_DESC',
          title: s__('IncidentManagement|Created date'),
          sortDirection: {
            descending: 'CREATED_DESC',
            ascending: 'CREATED_ASC',
          },
        },
        {
          id: 'SEVERITY_DESC',
          title: s__('IncidentManagement|Severity'),
          sortDirection: {
            descending: 'SEVERITY_DESC',
            ascending: 'SEVERITY_ASC',
          },
        },
        {
          id: 'ESCALATION_STATUS_DESC',
          title: s__('IncidentManagement|Status'),
          sortDirection: {
            descending: 'ESCALATION_STATUS_DESC',
            ascending: 'ESCALATION_STATUS_ASC',
          },
        },
        {
          id: 'SLA_DUE_AT_DESC',
          title: s__('IncidentManagement|Time to SLA'),
          sortDirection: {
            descending: 'SLA_DUE_AT_DESC',
            ascending: 'SLA_DUE_AT_ASC',
          },
        },
        {
          id: 'PUBLISHED_DESC',
          title: s__('IncidentManagement|Published'),
          sortDirection: {
            descending: 'PUBLISHED_DESC',
            ascending: 'PUBLISHED_ASC',
          },
        },
      ];
    },
    tabCounts() {
      const { opened, closed, all } = this.incidentsCount || {};
      return {
        [STATUS_OPEN]: opened,
        [STATUS_CLOSED]: closed,
        [STATUS_ALL]: all,
      };
    },
    showPaginationControls() {
      return Boolean(
        this.incidents.pageInfo?.hasNextPage || this.incidents.pageInfo?.hasPreviousPage,
      );
    },
  },
  created() {
    this.pageParams = {
      firstPageSize: this.pageSize,
    };
  },
  methods: {
    hasAssignees(assignees) {
      return Boolean(assignees.nodes?.length);
    },
    navigateToIncidentDetails({ iid }) {
      return visitUrl(this.showIncidentLink({ iid }));
    },
    navigateToCreateNewIncident() {
      const { category, action } = this.$options.trackIncidentCreateNewOptions;
      Tracking.event(category, action);
      this.redirecting = true;
    },
    getSeverity(severity) {
      return INCIDENT_SEVERITY[severity];
    },
    getEscalationStatus(escalationStatus) {
      return ESCALATION_STATUSES[escalationStatus] || this.$options.i18n.noEscalationStatus;
    },
    isClosed(item) {
      return item.state === STATUS_CLOSED;
    },
    showIncidentLink({ iid }) {
      return joinPaths(this.issuePath, INCIDENT_DETAILS_PATH, iid);
    },
    handleClickTab(state) {
      if (this.state === state) {
        return;
      }
      this.state = state;
      this.pageParams = {
        firstPageSize: this.pageSize,
      };
    },
    handleSort(sortKey) {
      if (this.sortKey === sortKey) {
        return;
      }
      this.sortKey = sortKey;
      this.pageParams = {
        firstPageSize: this.pageSize,
      };
    },
    handleFilter(tokens) {
      this.filterTokens = tokens;
      this.pageParams = {
        firstPageSize: this.pageSize,
      };
    },
    handleNextPage() {
      this.pageParams = {
        afterCursor: this.incidents.pageInfo.endCursor,
        firstPageSize: this.pageSize,
      };
    },
    handlePreviousPage() {
      this.pageParams = {
        beforeCursor: this.incidents.pageInfo.startCursor,
        lastPageSize: this.pageSize,
      };
    },
    handleDismissAlert() {
      this.errored = false;
    },
    assigneesBadgeSrOnlyText(item) {
      return n__(
        '%d additional assignee',
        '%d additional assignees',
        item.assignees.nodes.length - MAX_VISIBLE_ASSIGNEES,
      );
    },
    isValidDateString,
  },
};
</script>
<template>
  <div>
    <issuable-list
      :namespace="projectPath"
      :full-path="projectPath"
      recent-searches-storage-key="incidents"
      :search-tokens="searchTokens"
      :sort-options="sortOptions"
      :initial-sort-by="sortKey"
      :issuables="incidents.list || []"
      :error="errored ? $options.i18n.errorMsg : ''"
      :tabs="$options.issuableListTabs"
      :current-tab="state"
      :tab-counts="tabCounts"
      :issuables-loading="loading"
      :show-pagination-controls="showPaginationControls"
      :default-page-size="pageSize"
      :has-next-page="incidents.pageInfo?.hasNextPage"
      :has-previous-page="incidents.pageInfo?.hasPreviousPage"
      use-keyset-pagination
      class="incident-management-list"
      @click-tab="handleClickTab"
      @dismiss-alert="handleDismissAlert"
      @filter="handleFilter"
      @next-page="handleNextPage"
      @previous-page="handlePreviousPage"
      @sort="handleSort"
    >
      <template #nav-actions>
        <gl-button
          v-if="isHeaderButtonVisible"
          class="create-incident-button"
          data-testid="create-incident-button"
          :loading="redirecting"
          :disabled="redirecting"
          category="primary"
          variant="confirm"
          :href="newIncidentPath"
          @click="navigateToCreateNewIncident"
        >
          {{ $options.i18n.createIncidentBtnLabel }}
        </gl-button>
      </template>

      <template #timeframe="{ issuable }">
        <time-ago-tooltip :time="issuable.createdAt" />
      </template>

      <template #status="{ issuable }">
        <tooltip-on-truncate
          :title="getEscalationStatus(issuable.escalationStatus)"
          data-testid="incident-escalation-status"
          class="gl-block gl-truncate"
        >
          {{ getEscalationStatus(issuable.escalationStatus) }}
        </tooltip-on-truncate>
      </template>

      <template #statistics="{ issuable }">
        <severity-token :severity="getSeverity(issuable.severity)" />
      </template>

      <template #empty-state>
        <div v-if="isEmpty && !loading">
          <div class="gl-text-center">
            <img :src="emptyListSvgPath" :alt="emptyStateData.title" />
            <h4 class="gl-mt-5">{{ emptyStateData.title }}</h4>
            <p v-if="emptyStateData.description" class="gl-text-secondary">
              {{ emptyStateData.description }}
            </p>
            <gl-button
              v-if="emptyStateData.btnLink && emptyStateData.btnText"
              :href="emptyStateData.btnLink"
              variant="confirm"
              @click="navigateToCreateNewIncident"
            >
              {{ emptyStateData.btnText }}
            </gl-button>
          </div>
        </div>
      </template>
    </issuable-list>
  </div>
</template>
