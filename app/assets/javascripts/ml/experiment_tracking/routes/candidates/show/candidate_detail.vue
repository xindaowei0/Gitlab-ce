<script>
import {
  GlAvatarLabeled,
  GlButton,
  GlLink,
  GlTab,
  GlTabs,
  GlTableLite,
  GlTooltipDirective,
} from '@gitlab/ui';
import { isEmpty, maxBy, range } from 'lodash';
import { __, s__, sprintf } from '~/locale';

export default {
  name: 'MlCandidateDetail',
  components: {
    GlAvatarLabeled,
    GlButton,
    GlLink,
    GlTab,
    GlTabs,
    GlTableLite,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    candidate: {
      type: Object,
      required: true,
    },
  },
  computed: {
    info() {
      return Object.freeze(this.candidate.info);
    },
    ciJob() {
      return Object.freeze(this.info.ciJob);
    },
    hasMetadata() {
      return !isEmpty(this.candidate.metadata);
    },
    hasParameters() {
      return !isEmpty(this.candidate.params);
    },
    hasMetrics() {
      return !isEmpty(this.candidate.metrics);
    },
    metricsTableFields() {
      const maxStep = maxBy(this.candidate.metrics, 'step').step;
      const rowClass = '!gl-p-3';

      const cssClasses = { thClass: rowClass, tdClass: rowClass };

      const fields = range(maxStep + 1).map((step) => ({
        key: step.toString(),
        label: sprintf(__('Step %{step}'), { step }),
        ...cssClasses,
      }));

      return [{ key: 'name', label: __('Metric'), ...cssClasses }, ...fields];
    },
    metricsTableItems() {
      const items = {};
      this.candidate.metrics.forEach((metric) => {
        const metricRow = items[metric.name] || { name: metric.name };
        metricRow[metric.step] = metric.value;
        items[metric.name] = metricRow;
      });

      return Object.values(items);
    },
  },
  methods: {
    copyMlflowId() {
      navigator.clipboard.writeText(this.info.eid);
    },
  },
  i18n: {
    detailsLabel: s__('MlModelRegistry|Details & Metadata'),
    artifactsLabel: s__('MlModelRegistry|Artifacts'),
    mlflowIdLabel: s__('MlModelRegistry|MLflow run ID'),
    ciSectionLabel: s__('MlModelRegistry|CI Info'),
    jobLabel: __('Job'),
    ciUserLabel: s__('MlModelRegistry|Triggered by'),
    ciMrLabel: __('Merge request'),
    parametersLabel: s__('MlModelRegistry|Parameters'),
    performanceLabel: s__('MlModelRegistry|Performance'),
    noParametersMessage: s__('MlModelRegistry|No logged parameters'),
    noMetricsMessage: s__('MlModelRegistry|No logged metrics'),
    noMetadataMessage: s__('MlModelRegistry|No logged metadata'),
    noCiMessage: s__('MlModelRegistry|Candidate not linked to a CI build'),
    noArtifactsMessage: s__('MlModelRegistry|No logged artifacts.'),
  },
};
</script>

<template>
  <div>
    <gl-tabs class="mt-5">
      <gl-tab :title="$options.i18n.detailsLabel" class="pt-3">
        <section>
          <label class="gl-font-bold">{{ $options.i18n.mlflowIdLabel }}</label>
          <div class="px-2 py-0 m-0 gl-w-fit gl-border-2 gl-border-solid gl-border-default">
            <span data-testid="mlflow-run-id">
              {{ info.eid }}
            </span>
            <gl-button
              v-gl-tooltip
              variant="default"
              category="tertiary"
              size="medium"
              :aria-label="__('Copy MLflow run ID')"
              :title="__('Copy MLflow run ID')"
              icon="copy-to-clipboard"
              @click="copyMlflowId"
            />
          </div>
          <div
            v-for="item in candidate.metadata"
            :key="item.name"
            class="mt-3"
            data-testid="metadata"
          >
            <label class="gl-font-bold">{{ item.name }}</label>
            <p>{{ item.value }}</p>
          </div>
        </section>
        <section class="pt-3" data-testid="parameters">
          <h3>{{ $options.i18n.parametersLabel }}</h3>
          <table
            v-if="hasParameters"
            class="candidate-details table b-table gl-w-100 table-hover gl-table"
          >
            <tbody>
              <tr>
                <th>{{ __('Name') }}</th>
                <th>{{ __('Value') }}</th>
              </tr>
              <tr v-for="item in candidate.params" :key="item.name">
                <td class="gl-font-bold">{{ item.name }}</td>
                <td>{{ item.value }}</td>
              </tr>
            </tbody>
          </table>
          <div v-else class="gl-text-subtle">{{ $options.i18n.noParametersMessage }}</div>
        </section>
        <section data-testid="ci">
          <h3>{{ $options.i18n.ciSectionLabel }}</h3>
          <table v-if="ciJob" class="candidate-details">
            <tbody>
              <tr>
                <td class="gl-font-bold">{{ $options.i18n.jobLabel }}</td>
                <td>
                  <gl-link :href="ciJob.path" data-testid="ci-job-path">
                    {{ ciJob.name }}
                  </gl-link>
                </td>
              </tr>
              <tr v-if="ciJob.user">
                <td class="gl-font-bold">{{ $options.i18n.ciUserLabel }}</td>
                <td>
                  <gl-avatar-labeled label="" :size="24" :src="ciJob.user.avatar">
                    <gl-link :href="ciJob.user.path">
                      {{ ciJob.user.name }}
                    </gl-link>
                  </gl-avatar-labeled>
                </td>
              </tr>
              <tr v-if="ciJob.mergeRequest">
                <td class="gl-font-bold">{{ $options.i18n.ciMrLabel }}</td>
                <td>
                  <gl-link :href="ciJob.mergeRequest.path">
                    !{{ ciJob.mergeRequest.iid }} {{ ciJob.mergeRequest.title }}
                  </gl-link>
                </td>
              </tr>
            </tbody>
          </table>
          <div v-else class="gl-text-subtle">{{ $options.i18n.noCiMessage }}</div>
        </section>
      </gl-tab>
      <gl-tab :title="$options.i18n.artifactsLabel" class="pt-3" data-testid="artifacts">
        <gl-link
          v-if="info.pathToArtifact"
          :href="info.pathToArtifact"
          data-testid="artifacts-link"
        >
          {{ $options.i18n.artifactsLabel }}
        </gl-link>
        <div v-else class="gl-text-subtle">{{ $options.i18n.noArtifactsMessage }}</div>
      </gl-tab>
      <gl-tab :title="$options.i18n.performanceLabel" class="pt-3" data-testid="metrics">
        <div v-if="hasMetrics" class="gl-overflow-x-auto">
          <gl-table-lite
            :items="metricsTableItems"
            :fields="metricsTableFields"
            class="gl-w-100"
            hover
          />
        </div>
        <div v-else class="gl-text-subtle">{{ $options.i18n.noMetricsMessage }}</div>
      </gl-tab>
    </gl-tabs>
  </div>
</template>
