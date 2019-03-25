<script>
export default {
  name: 'MrWidgetAlertMessages',
  props: {
    mr: {
      type: Object,
      required: true,
    },
  },
  computed: {
    showPostMergePipelineForkWarning() {
      return (
        this.mr.pipeline &&
        this.mr.pipeline.flags &&
        this.mr.pipeline.flags.merge_request &&
        this.mr.source_project_id !== this.mr.target_project_id
      );
    },
    showPostMergePipelineTargetBranchAdvancedLinearError() {
      return false;
    },
    showPostMergePipelineTargetBranchAdvancedNonLinearError() {
      return false;
    },
    showPostMergePipelineFailedError() {
      return false;
    },
  },
};
</script>

<template>
  <div class="mr-widget-alert-messages-container">
    <div
      v-if="showPostMergePipelineTargetBranchAdvancedLinearError"
      class="mr-widget-alert mr-widget-alert-danger ml-5"
    >
      {{
        s__(
          'mrWidget|The target branch has advanced invalidating the post ' +
            'merge pipeline. Please update the source branch and retry merging',
        )
      }}
    </div>

    <div
      v-if="showPostMergePipelineTargetBranchAdvancedNonLinearError"
      class="mr-widget-alert mr-widget-alert-danger ml-5"
    >
      {{
        s__(
          'mrWidget|The target branch has advanced invalidating the merge ' +
            'pipeline. Please retry merging',
        )
      }}
    </div>

    <div
      v-if="showPostMergePipelineFailedError"
      class="mr-widget-alert mr-widget-alert-danger ml-5"
    >
      {{
        s__(
          'mrWidget|The merge pipeline for this merge request failed. Please ' +
            'retry the merge process or push a new commit to fix the failure',
        )
      }}
    </div>

    <div
      v-if="showPostMergePipelineForkWarning"
      class="mr-widget-alert mr-widget-alert-warning ml-5"
    >
      {{
        s__(
          'mrWidget|Merge request pipelines which prevalidate a post merge ' +
            'result are enabled but will not activate due to this being a fork ' +
            'merge request',
        )
      }}
    </div>
  </div>
</template>
