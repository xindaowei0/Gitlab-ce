<script>
import { GlAlert, GlButton, GlCard, GlCollapse, GlIcon, GlBadge } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';
import { __, s__ } from '~/locale';
import { formatDate } from '~/lib/utils/datetime_utility';

const I18N = {
  title: s__('DatabaseDiagnostics|Schema Health Check'),
  description: s__(
    'DatabaseDiagnostics|Detect database schema inconsistencies and structural issues',
  ),
  runButton: s__('DatabaseDiagnostics|Run Schema Check'),
  lastRun: s__('DatabaseDiagnostics|Last checked: %{timestamp}'),
  loading: s__('DatabaseDiagnostics|Running diagnostics...'),
  noResultsText: s__(
    'DatabaseDiagnostics|No diagnostics have been run yet. Click "Run Schema Check" to analyze your database schema.',
  ),
  indexes: s__('DatabaseDiagnostics|Indexes'),
  tables: s__('DatabaseDiagnostics|Tables'),
  foreignKeys: s__('DatabaseDiagnostics|Foreign Keys'),
  sequences: s__('DatabaseDiagnostics|Sequences'),
  details: s__('DatabaseDiagnostics|Details'),
  noIssuesDetected: s__('DatabaseDiagnostics|No issues detected.'),
};

export default {
  name: 'SchemaChecker',
  i18n: I18N,
  components: {
    GlAlert,
    GlButton,
    GlCard,
    GlCollapse,
    GlIcon,
    GlBadge,
  },
  props: {
    runSchemaCheckUrl: {
      type: String,
      required: true,
    },
    schemaCheckResultsUrl: {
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
      expandedSections: {
        indexes: false,
        tables: false,
        foreignKeys: false,
        sequences: false,
      },
    };
  },
  computed: {
    formattedLastRunAt() {
      return this.results?.metadata?.last_run_at
        ? formatDate(new Date(this.results.metadata.last_run_at))
        : '';
    },
    hasResults() {
      return this.results !== null;
    },
    indexIssues() {
      return this.results?.indexIssues || [];
    },
    tableIssues() {
      return this.results?.tableIssues || [];
    },
    foreignKeyIssues() {
      return this.results?.foreignKeyIssues || [];
    },
    sequenceIssues() {
      return this.results?.sequenceIssues || [];
    },
    indexesStatus() {
      const hasIssues = this.indexIssues.length > 0;
      return {
        icon: hasIssues ? 'warning' : 'check-circle-filled',
        variant: hasIssues ? 'warning' : 'success',
      };
    },
    tablesStatus() {
      const hasIssues = this.tableIssues.length > 0;
      return {
        icon: hasIssues ? 'warning' : 'check-circle-filled',
        variant: hasIssues ? 'warning' : 'success',
      };
    },
    foreignKeysStatus() {
      const hasIssues = this.foreignKeyIssues.length > 0;
      return {
        icon: hasIssues ? 'warning' : 'check-circle-filled',
        variant: hasIssues ? 'warning' : 'success',
      };
    },
    sequencesStatus() {
      const hasIssues = this.sequenceIssues.length > 0;
      return {
        icon: hasIssues ? 'warning' : 'check-circle-filled',
        variant: hasIssues ? 'warning' : 'success',
      };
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
    async fetchResults() {
      try {
        const { data } = await axios.get(this.schemaCheckResultsUrl);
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
        await axios.post(this.runSchemaCheckUrl);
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
        const { data } = await axios.get(this.schemaCheckResultsUrl);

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

    toggleSection(section) {
      this.expandedSections[section] = !this.expandedSections[section];
    },

    hasIssuesInSection(issues) {
      return issues?.length > 0;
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
      <!-- Indexes Section -->
      <gl-card class="gl-mt-3">
        <template #header>
          <div class="gl-display-flex gl-align-items-center gl-justify-content-between">
            <div class="gl-display-flex gl-align-items-center">
              <gl-icon
                :name="indexesStatus.icon"
                :variant="indexesStatus.variant"
                class="gl-mr-2"
              />
              <strong>{{ $options.i18n.indexes }}</strong>
              <gl-badge v-if="hasIssuesInSection(indexIssues)" variant="warning" class="gl-ml-2">
                {{ indexIssues.length }}
              </gl-badge>
            </div>
            <gl-button
              v-if="hasIssuesInSection(indexIssues)"
              category="tertiary"
              size="small"
              @click="toggleSection('indexes')"
            >
              <gl-icon
                :name="expandedSections.indexes ? 'chevron-up' : 'chevron-down'"
                :size="16"
                class="gl-mr-2"
              />
              {{ $options.i18n.details }}
            </gl-button>
          </div>
        </template>

        <template v-if="hasIssuesInSection(indexIssues)">
          <gl-collapse v-model="expandedSections.indexes">
            <div class="gl-p-3">
              <div
                v-for="(issue, index) in indexIssues"
                :key="index"
                class="gl-mb-2 gl-text-sm"
              >
                <gl-icon name="warning" variant="warning" :size="12" class="gl-mr-1" />
                {{ issue }}
              </div>
            </div>
          </gl-collapse>
        </template>
        <template v-else>
          <gl-alert variant="success" :dismissible="false">
            {{ $options.i18n.noIssuesDetected }}
          </gl-alert>
        </template>
      </gl-card>

      <!-- Tables Section -->
      <gl-card class="gl-mt-3">
        <template #header>
          <div class="gl-display-flex gl-align-items-center gl-justify-content-between">
            <div class="gl-display-flex gl-align-items-center">
              <gl-icon
                :name="tablesStatus.icon"
                :variant="tablesStatus.variant"
                class="gl-mr-2"
              />
              <strong>{{ $options.i18n.tables }}</strong>
              <gl-badge v-if="hasIssuesInSection(tableIssues)" variant="warning" class="gl-ml-2">
                {{ tableIssues.length }}
              </gl-badge>
            </div>
            <gl-button
              v-if="hasIssuesInSection(tableIssues)"
              category="tertiary"
              size="small"
              @click="toggleSection('tables')"
            >
              <gl-icon
                :name="expandedSections.tables ? 'chevron-up' : 'chevron-down'"
                :size="16"
                class="gl-mr-2"
              />
              {{ $options.i18n.details }}
            </gl-button>
          </div>
        </template>

        <template v-if="hasIssuesInSection(tableIssues)">
          <gl-collapse v-model="expandedSections.tables">
            <div class="gl-p-3">
              <div
                v-for="(issue, index) in tableIssues"
                :key="index"
                class="gl-mb-2 gl-text-sm"
              >
                <gl-icon name="warning" variant="warning" :size="12" class="gl-mr-1" />
                {{ issue }}
              </div>
            </div>
          </gl-collapse>
        </template>
        <template v-else>
          <gl-alert variant="success" :dismissible="false">
            {{ $options.i18n.noIssuesDetected }}
          </gl-alert>
        </template>
      </gl-card>

      <!-- Foreign Keys Section -->
      <gl-card class="gl-mt-3">
        <template #header>
          <div class="gl-display-flex gl-align-items-center gl-justify-content-between">
            <div class="gl-display-flex gl-align-items-center">
              <gl-icon
                :name="foreignKeysStatus.icon"
                :variant="foreignKeysStatus.variant"
                class="gl-mr-2"
              />
              <strong>{{ $options.i18n.foreignKeys }}</strong>
              <gl-badge v-if="hasIssuesInSection(foreignKeyIssues)" variant="warning" class="gl-ml-2">
                {{ foreignKeyIssues.length }}
              </gl-badge>
            </div>
            <gl-button
              v-if="hasIssuesInSection(foreignKeyIssues)"
              category="tertiary"
              size="small"
              @click="toggleSection('foreignKeys')"
            >
              <gl-icon
                :name="expandedSections.foreignKeys ? 'chevron-up' : 'chevron-down'"
                :size="16"
                class="gl-mr-2"
              />
              {{ $options.i18n.details }}
            </gl-button>
          </div>
        </template>

        <template v-if="hasIssuesInSection(foreignKeyIssues)">
          <gl-collapse v-model="expandedSections.foreignKeys">
            <div class="gl-p-3">
              <div
                v-for="(issue, index) in foreignKeyIssues"
                :key="index"
                class="gl-mb-2 gl-text-sm"
              >
                <gl-icon name="warning" variant="warning" :size="12" class="gl-mr-1" />
                {{ issue }}
              </div>
            </div>
          </gl-collapse>
        </template>
        <template v-else>
          <gl-alert variant="success" :dismissible="false">
            {{ $options.i18n.noIssuesDetected }}
          </gl-alert>
        </template>
      </gl-card>

      <!-- Sequences Section -->
      <gl-card class="gl-mt-3">
        <template #header>
          <div class="gl-display-flex gl-align-items-center gl-justify-content-between">
            <div class="gl-display-flex gl-align-items-center">
              <gl-icon
                :name="sequencesStatus.icon"
                :variant="sequencesStatus.variant"
                class="gl-mr-2"
              />
              <strong>{{ $options.i18n.sequences }}</strong>
              <gl-badge v-if="hasIssuesInSection(sequenceIssues)" variant="warning" class="gl-ml-2">
                {{ sequenceIssues.length }}
              </gl-badge>
            </div>
            <gl-button
              v-if="hasIssuesInSection(sequenceIssues)"
              category="tertiary"
              size="small"
              @click="toggleSection('sequences')"
            >
              <gl-icon
                :name="expandedSections.sequences ? 'chevron-up' : 'chevron-down'"
                :size="16"
                class="gl-mr-2"
              />
              {{ $options.i18n.details }}
            </gl-button>
          </div>
        </template>

        <template v-if="hasIssuesInSection(sequenceIssues)">
          <gl-collapse v-model="expandedSections.sequences">
            <div class="gl-p-3">
              <div
                v-for="(issue, index) in sequenceIssues"
                :key="index"
                class="gl-mb-2 gl-text-sm"
              >
                <gl-icon name="warning" variant="warning" :size="12" class="gl-mr-1" />
                {{ issue }}
              </div>
            </div>
          </gl-collapse>
        </template>
        <template v-else>
          <gl-alert variant="success" :dismissible="false">
            {{ $options.i18n.noIssuesDetected }}
          </gl-alert>
        </template>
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
