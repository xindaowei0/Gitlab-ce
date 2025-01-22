<script>
import { GlSprintf } from '@gitlab/ui';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import StateContainer from '../state_container.vue';

export default {
  components: {
    GlSprintf,
    StateContainer,
    MrSecurityWidget: () =>
      import('~/vue_merge_request_widget/widgets/security_reports/mr_widget_security_reports.vue'),
    MrTestReportWidget: () => import('~/vue_merge_request_widget/widgets/test_report/index.vue'),
    MrTerraformWidget: () => import('~/vue_merge_request_widget/widgets/terraform/index.vue'),
    MrCodeQualityWidget: () => import('~/vue_merge_request_widget/widgets/code_quality/index.vue'),
    MrAccessibilityWidget: () =>
      import('~/vue_merge_request_widget/widgets/accessibility/index.vue'),
  },
  mixins: [glFeatureFlagsMixin()],
  provide() {
    return {
      reportsTabContent: this.reportsTabContent,
    };
  },
  props: {
    mr: {
      type: Object,
      required: true,
    },
    reportsTabContent: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      collapsed: this.reportsTabContent ? false : this.glFeatures.mrReportsTab,
    };
  },
  computed: {
    testReportWidget() {
      if (!this.isViewingReport('test-summary')) return undefined;

      return this.mr.testResultsPath && 'MrTestReportWidget';
    },

    terraformPlansWidget() {
      if (!this.isViewingReport('terraform')) return undefined;

      return this.mr.terraformReportsPath && 'MrTerraformWidget';
    },

    codeQualityWidget() {
      if (!this.isViewingReport('code-quality')) return undefined;

      return this.mr.codequalityReportsPath ? 'MrCodeQualityWidget' : undefined;
    },

    accessibilityWidget() {
      if (!this.isViewingReport('accessibility')) return undefined;

      return this.mr.accessibilityReportPath ? 'MrAccessibilityWidget' : undefined;
    },

    widgets() {
      return [
        this.codeQualityWidget,
        this.testReportWidget,
        this.terraformPlansWidget,
        'MrSecurityWidget',
        this.accessibilityWidget,
      ].filter((w) => w);
    },
  },
  mounted() {
    if (this.reportsTabContent && !this.widgets.length) {
      this.$router.push({ path: '/' });
    }
  },
  methods: {
    isViewingReport(reportName) {
      return this.reportsTabContent && this.$router.currentRoute.params.report === reportName;
    },
  },
};
</script>

<template>
  <section
    v-if="widgets.length"
    role="region"
    :aria-label="reportsTabContent ? null : __('Merge request reports')"
    data-testid="mr-widget-app"
    :class="{
      'mr-section-container': !reportsTabContent,
    }"
  >
    <state-container
      v-if="glFeatures.mrReportsTab && !reportsTabContent"
      status="success"
      is-collapsible
      collapse-on-desktop
      :collapsed="collapsed"
      :expand-details-tooltip="__('Expand merge request reports')"
      :collapse-details-tooltip="__('Collapse merge request reports')"
      @toggle="collapsed = !collapsed"
    >
      <strong>
        <gl-sprintf :message="__('Merge reports (%{reportsCount}):')">
          <template #reportsCount>{{ widgets.length }}</template>
        </gl-sprintf>
      </strong>
    </state-container>
    <div
      v-show="!collapsed"
      data-testid="reports-widgets-container"
      :class="{
        'gl-border-t gl-relative gl-border-t-section gl-bg-subtle': !reportsTabContent,
      }"
    >
      <component
        :is="widget"
        v-for="(widget, index) in widgets"
        :key="widget.name || index"
        :mr="mr"
        class="mr-widget-section"
        :class="{
          'gl-border-t gl-border-t-section': index > 0 && !reportsTabContent,
        }"
      />
    </div>
  </section>
</template>
