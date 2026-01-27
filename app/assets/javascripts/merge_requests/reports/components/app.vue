<script>
import MRWidgetService from 'ee_else_ce/vue_merge_request_widget/services/mr_widget_service';
import MRWidgetStore from 'ee_else_ce/vue_merge_request_widget/stores/mr_widget_store';
import ReportWidgetContainer from 'ee_else_ce/vue_merge_request_widget/components/widget/app.vue';

export default {
  name: 'MergeRequestReportsApp',
  components: {
    ReportWidgetContainer,
    BlockersListItem: () =>
      import('ee_component/merge_requests/reports/components/blockers_list_item.vue'),
  },
  inject: ['hasPolicies', 'codequalityReportsPath', 'sourceBranch', 'pipelinePath', 'securityConfigurationPath'],
  provide() {
    // TODO: For production, consider adding these values to Rails view data attributes
    // (ee/app/views/projects/merge_requests/_reports_tab_pane.html.haml)
    // to decouple from window.gl.mrWidgetData, similar to how codequalityReportsPath was added.
    const mrWidgetData = window.gl?.mrWidgetData || {};

    return {
      codeQualityPaths: {
        report: this.codequalityReportsPath,
      },
      // Security Findings data
      // TODO: pipelineIid and pipelinePath are static values that won't update if a new pipeline
      // runs while user is on the page. Consider switching to mr prop (mr.pipelineIid, mr.pipeline.path)
      // which updates via polling. This would require passing mr prop through to SecurityFindingsPage.
      pipelineIid: mrWidgetData.pipeline_iid,
      pipelinePath: this.pipelinePath,
      securityConfigurationPath: this.securityConfigurationPath,
      targetProjectFullPath: mrWidgetData.target_project_full_path,
      sourceProjectFullPath: mrWidgetData.source_project_full_path,
      mergeRequestId: mrWidgetData.id,
      sourceBranch: this.sourceBranch,
      // Dismissal descriptions for vulnerability modal
      dismissalDescriptions: JSON.parse(mrWidgetData.dismissal_descriptions || '{}'),
      // TODO: For production, consider generating these paths directly using helpPagePath()
      // instead of reading from mrWidgetData, to fully decouple from the widget.
      securityHelpPaths: {
        sastHelp: mrWidgetData.sast_help_path,
        dastHelp: mrWidgetData.dast_help_path,
        containerScanningHelp: mrWidgetData.container_scanning_help_path,
        dependencyScanningHelp: mrWidgetData.dependency_scanning_help_path,
        secretDetectionHelp: mrWidgetData.secret_detection_help_path,
        apiFuzzingHelp: mrWidgetData.api_fuzzing_help_path,
        coverageFuzzingHelp: mrWidgetData.coverage_fuzzing_help_path,
      },
    };
  },
  data() {
    return {
      mr: null,
    };
  },
  created() {
    if (
      window.gl?.mrWidgetData?.merge_request_cached_widget_path &&
      window.gl?.mrWidgetData?.merge_request_widget_path
    ) {
      MRWidgetService.fetchInitialData()
        .then(({ data }) => {
          this.mr = new MRWidgetStore({ ...window.gl.mrWidgetData, ...data });
        })
        .catch(() => {});
    }
  },
};
</script>

<template>
  <div
    class="gl-grid gl-grid-cols-[1fr] gl-gap-5 @md/panel:gl-min-h-31 @md/panel:gl-grid-cols-[200px,1fr]"
  >
    <h2 class="gl-sr-only">{{ s__('MrReports|Reports') }}</h2>
    <aside
      class="gl-border-b gl-border-default gl-pb-3 gl-pt-5 @md/panel:gl-border-r @md/panel:gl-border-0 @md/panel:gl-pr-5"
    >
      <nav>
        <blockers-list-item v-if="hasPolicies" />
        <div v-if="mr">
          <h3
            class="gl-heading-6 gl-mb-0 gl-py-3 gl-pl-3 gl-text-sm gl-font-[700] gl-leading-normal"
          >
            {{ s__('MrReports|All reports') }}
          </h3>
          <report-widget-container
            :mr="mr"
            reports-tab-sidebar
            data-testid="reports-widget-sidebar"
          />
        </div>
      </nav>
    </aside>
    <section class="@md/panel:gl-pt-5">
      <router-view :mr="mr" />
    </section>
  </div>
</template>
