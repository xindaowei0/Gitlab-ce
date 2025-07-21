<script>
import { GlAlert, GlButton, GlIcon, GlLoadingIcon, GlTable, GlBadge, GlCard } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';
import { __, s__ } from '~/locale';
import { formatDate } from '~/lib/utils/datetime_utility';
import { helpPagePath } from '~/helpers/help_page_helper';
import { bytes } from '~/lib/utils/unit_format';
import { SUPPORT_URL } from '~/sessions/new/constants';

const I18N = {
  title: s__('DatabaseDiagnostics|Collation Health Check'),
  description: s__(
    'DatabaseDiagnostics|Detect collation-related index corruption issues that may occur after OS upgrades',
  ),
  runButton: s__('DatabaseDiagnostics|Run Collation Check'),
  lastRun: s__('DatabaseDiagnostics|Last checked: %{timestamp}'),
  loading: s__('DatabaseDiagnostics|Running diagnostics...'),
  dbTitle: s__('DatabaseDiagnostics|Database: %{name}'),
  emptyTitle: s__('DatabaseDiagnostics|No database issues detected'),
  emptyMessage: s__(
    'DatabaseDiagnostics|Your database indexes appear to be healthy and free of collation-related corruption.',
  ),
  issuesDetected: s__('DatabaseDiagnostics|Issues detected'),
  learnMore: s__('DatabaseDiagnostics|Learn more'),
  contactSupport: s__('DatabaseDiagnostics|Contact Support'),
  noResultsText: s__(
    'DatabaseDiagnostics|No diagnostics have been run yet. Click "Run Collation Check" to analyze your database for potential collation issues.',
  ),
  actionText: s__(
    'DatabaseDiagnostics|These issues require manual remediation. Read our documentation on PostgreSQL OS upgrades for step-by-step instructions.',
  ),
  indexSize: s__('DatabaseDiagnostics|Size: %{size}'),
};

export default {
  name: 'CollationChecker',
  i18n: I18N,
  components: {
    GlAlert,
    GlButton,
    GlIcon,
    GlLoadingIcon,
    GlTable,
    GlBadge,
    GlCard,
  },
  props: {
    runCollationCheckUrl: {
      type: String,
      required: true,
    },
    collationCheckResultsUrl: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      isLoading: false,
      isRunning: false,
      results: null,
      error: null,
      pollingId: null,
    };
  },
  computed: {
    formattedLastRunAt() {
      return this.results?.metadata?.last_run_at
        ? formatDate(new Date(this.results.metadata.last_run_at))
        : '';
    },
    hasResults() {
      return this.results !== null && this.results.databases;
    },
    hasIssues() {
      if (!this.results?.databases) return false;

      return Object.values(this.results.databases).some(
        (db) => db.collation_mismatches?.length > 0 || db.corrupted_indexes?.length > 0,
      );
    },
    documentationUrl() {
      return helpPagePath('administration/postgresql/upgrading_os');
    },
    supportUrl() {
      return SUPPORT_URL;
    },
    collationMismatchFields() {
      return [
        { key: 'collation_name', label: __('Collation Name') },
        { key: 'provider', label: __('Provider') },
        { key: 'stored_version', label: __('Stored Version') },
        { key: 'actual_version', label: __('Actual Version') },
      ];
    },
    corruptedIndexesFields() {
      return [
        { key: 'index_name', label: __('Index Name') },
        { key: 'table_name', label: __('Table') },
        { key: 'affected_columns', label: __('Affected Columns') },
        { key: 'index_type', label: __('Type') },
        { key: 'is_unique', label: __('Unique') },
        { key: 'size', label: __('Size') },
        { key: 'corruption_types', label: __('Issues') },
      ];
    },
  },
  created() {
    // Try to fetch results on component creation
    this.fetchResults();
  },
  beforeDestroy() {
    this.stopPolling();
  },
  methods: {
    bytes,

    async fetchResults() {
      try {
        const { data } = await axios.get(this.collationCheckResultsUrl);
        if (data) {
          this.results = data;
        }
      } catch (error) {
        this.error =
          error.response?.data?.message || __('An error occurred while fetching results');
      }
    },

    async runDatabaseDiagnostics() {
      this.isLoading = true;
      this.isRunning = true;
      this.error = null;

      try {
        await axios.post(this.runCollationCheckUrl);
        this.startPolling();
      } catch (error) {
        this.isLoading = false;
        this.isRunning = false;
        this.error =
          error.response?.data?.message || __('An error occurred while starting diagnostics');
      }
    },

    startPolling() {
      this.pollingId = setInterval(() => {
        this.pollResults();
      }, 2000); // Poll every 2 seconds
    },

    stopPolling() {
      if (this.pollingId) {
        clearInterval(this.pollingId);
        this.pollingId = null;
      }
    },

    async pollResults() {
      try {
        const { data } = await axios.get(this.collationCheckResultsUrl);

        if (data) {
          this.results = data;
          this.isLoading = false;
          this.isRunning = false;
          this.stopPolling();
        }
      } catch (error) {
        this.isLoading = false;
        this.isRunning = false;
        this.stopPolling();
        this.error =
          error.response?.data?.message || __('An error occurred while fetching results');
      }
    },

    hasMismatches(dbResults) {
      return dbResults.collation_mismatches?.length > 0;
    },

    hasCorruptedIndexes(dbResults) {
      return dbResults.corrupted_indexes?.length > 0;
    },
    formatBytes(byteSize) {
      return this.bytes(byteSize);
    },
  },
};
</script>

<template>
  <div class="gl-mt-3">
    <div class="gl-display-flex gl-justify-content-between gl-mb-5 gl-flex-wrap gl-gap-3">
      <div>
        <h4>{{ $options.i18n.title }}</h4>
        <p class="gl-text-secondary">
          {{ $options.i18n.description }}
          <small v-if="results?.metadata?.last_run_at" class="gl-ml-2">
            {{ $options.i18n.lastRun.replace('%{timestamp}', formattedLastRunAt) }}
          </small>
        </p>
      </div>
      <div>
        <gl-button
          variant="confirm"
          :disabled="isLoading || isRunning"
          data-testid="run-diagnostics-button"
          @click="runDatabaseDiagnostics"
        >
          {{ $options.i18n.runButton }}
        </gl-button>
      </div>
    </div>

    <gl-alert v-if="isRunning" variant="info" :dismissible="false">
      <gl-loading-icon size="sm" inline class="gl-mr-2" />
      {{ $options.i18n.loading }}
    </gl-alert>

    <gl-alert v-if="error" variant="danger" @dismiss="error = null">
      {{ error }}
    </gl-alert>

    <!-- Results Section -->
    <template v-if="hasResults && !isRunning">
      <div v-for="(dbResults, dbName) in results.databases" :key="dbName" class="gl-mt-4">
        <h4>{{ $options.i18n.dbTitle.replace('%{name}', dbName) }}</h4>

        <!-- Collation Mismatches Section -->
        <gl-card class="gl-mt-3">
          <template #header>
            <div class="gl-display-flex gl-align-items-center">
              <gl-icon
                :name="hasMismatches(dbResults) ? 'warning' : 'check-circle-filled'"
                :variant="hasMismatches(dbResults) ? 'warning' : 'success'"
                class="gl-mr-2"
              />
              <strong>{{ __('Collation Mismatches') }}</strong>
            </div>
          </template>

          <template v-if="hasMismatches(dbResults)">
            <gl-table
              :items="dbResults.collation_mismatches"
              :fields="collationMismatchFields"
              bordered
              striped
              stacked="sm"
            />
          </template>
          <template v-else>
            <gl-alert variant="success" :dismissible="false">
              {{ __('No collation mismatches detected.') }}
            </gl-alert>
          </template>
        </gl-card>

        <!-- Corrupted Indexes Section -->
        <gl-card class="gl-mt-3">
          <template #header>
            <div class="gl-display-flex gl-align-items-center">
              <gl-icon
                :name="hasCorruptedIndexes(dbResults) ? 'error' : 'check-circle-filled'"
                :variant="hasCorruptedIndexes(dbResults) ? 'danger' : 'success'"
                class="gl-mr-2"
              />
              <strong>{{ __('Corrupted Indexes') }}</strong>
              <gl-badge v-if="hasCorruptedIndexes(dbResults)" variant="danger" class="gl-ml-2">
                {{ dbResults.corrupted_indexes.length }}
              </gl-badge>
            </div>
          </template>

          <template v-if="hasCorruptedIndexes(dbResults)">
            <gl-table
              :items="dbResults.corrupted_indexes"
              :fields="corruptedIndexesFields"
              bordered
              striped
              stacked="sm"
            >
              <template #cell(index_type)="{ value }">
                {{ value }}
              </template>

              <template #cell(is_unique)="{ value }">
                {{ value ? __('Yes') : __('No') }}
              </template>

              <template #cell(size)="{ item }">
                {{ formatBytes(item.size_bytes) }}
              </template>

              <template #cell(corruption_types)="{ value }">
                <gl-badge
                  v-for="type in value"
                  :key="type"
                  :variant="type === 'structural' ? 'danger' : 'warning'"
                  class="gl-mr-2"
                >
                  {{ type === 'structural' ? __('Structural') : __('Duplicates') }}
                </gl-badge>
              </template>
            </gl-table>
          </template>
          <template v-else>
            <gl-alert variant="success" :dismissible="false">
              {{ __('No corrupted indexes detected.') }}
            </gl-alert>
          </template>
        </gl-card>
      </div>

      <!-- Action Card -->
      <gl-card v-if="hasIssues" class="gl-mt-5">
        <template #header>
          <div class="gl-display-flex gl-align-items-center">
            <gl-icon name="information-o" class="gl-mr-2" />
            <strong>{{ $options.i18n.issuesDetected }}</strong>
          </div>
        </template>

        <p>{{ $options.i18n.actionText }}</p>

        <div class="gl-display-flex gl-flex-wrap gl-gap-3">
          <gl-button
            :href="documentationUrl"
            target="_blank"
            icon="document"
            category="primary"
            variant="confirm"
          >
            {{ $options.i18n.learnMore }}
          </gl-button>

          <gl-button :href="supportUrl" target="_blank" icon="support" category="secondary">
            {{ $options.i18n.contactSupport }}
          </gl-button>
        </div>
      </gl-card>
    </template>

    <!-- No Results Yet Message -->
    <gl-alert
      v-if="!hasResults && !isRunning"
      variant="info"
      class="gl-mt-3"
      :dismissible="false"
      data-testid="no-results-message"
    >
      {{ $options.i18n.noResultsText }}
    </gl-alert>
  </div>
</template>
