<script>
import { GlLoadingIcon } from '@gitlab/ui';
import ReportWidgetContainer from 'ee_else_ce/vue_merge_request_widget/components/widget/app.vue';
import LicenseCompliancePageV2 from './license_compliance_page_v2.vue';
import CodeQualityPage from './code_quality_page.vue';

export default {
  name: 'MergeRequestReportsIndexPage',
  components: {
    GlLoadingIcon,
    ReportWidgetContainer,
    LicenseCompliancePageV2,
    CodeQualityPage,
  },
  props: {
    mr: {
      type: Object,
      required: false,
      default: null,
    },
  },
  computed: {
    isLicenseComplianceReport() {
      return this.$route.params.report === 'license-compliance';
    },
    isCodeQualityReport() {
      return this.$route.params.report === 'code-quality';
    },
  },
};
</script>

<template>
  <div v-if="mr">
    <license-compliance-page-v2 v-if="isLicenseComplianceReport" />
    <code-quality-page v-else-if="isCodeQualityReport" />
    <report-widget-container v-else :mr="mr" reports-tab-content />
  </div>
  <gl-loading-icon v-else size="lg" />
</template>
