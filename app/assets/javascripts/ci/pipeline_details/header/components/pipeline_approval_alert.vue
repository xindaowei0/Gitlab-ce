<script>
import { GlAlert, GlButton, GlLink } from '@gitlab/ui';
import { visitUrl } from '~/lib/utils/url_utility';
import createPipelineMutation from '~/ci/pipeline_new/graphql/mutations/create_pipeline.mutation.graphql';

export default {
  name: 'PipelineApprovalAlert',
  components: {
    GlAlert,
    GlButton,
    GlLink,
  },
  inject: ['paths'],
  props: {
    commitPath: {
      type: String,
      required: false,
      default: '',
    },
    message: {
      type: String,
      required: true,
    },
    pipelineRef: {
      type: String,
      required: false,
      default: '',
    },
  },
  methods: {
    async runPipeline() {
      try {
        const {
          data: {
            pipelineCreate: { errors, pipeline },
          },
        } = await this.$apollo.mutate({
          mutation: createPipelineMutation,
          variables: {
            input: {
              projectPath: this.paths.fullProject,
              ref: this.pipelineRef,
            },
          },
        });

        const pipelineErrors = pipeline?.errorMessages?.nodes?.map((node) => node?.content) || '';
        const totalWarnings = pipeline?.warningMessages?.nodes?.length || 0;

        if (pipeline?.path) {
          visitUrl(pipeline.path);
        } else if (errors?.length > 0 || pipelineErrors.length || totalWarnings) {
          // const warnings = pipeline?.warningMessages?.nodes?.map((node) => node?.content) || '';
          // const error = errors[0] || pipelineErrors[0] || '';
          // this.reportError({
          //   title: i18n.submitErrorTitle,
          //   error,
          //   warnings,
          //   totalWarnings,
          // });
        }
      } catch (error) {
        // createAlert({ message: i18n.submitErrorTitle });
        // Sentry.captureException(error);
      }
    },
  },
};
</script>

<template>
  <gl-alert
    :title="s__('Pipelines|Review required: AI-generated pipeline')"
    variant="warning"
    :dismissible="false"
  >
    <p class="gl-my-4">{{ message }}</p>
    <span class="gl-my-4">
      To enable automatic pipeline execution for composite identities, visit
    </span>
    <gl-link class="gl-no-underline">CI/CD Settings</gl-link>.

    <template #actions>
      <div class="gl-flex gl-gap-4">
        <gl-button variant="confirm" @click="runPipeline">
          {{ s__('Pipelines|Approve and run pipeline') }}
        </gl-button>
        <gl-button :href="commitPath" target="_blank">
          {{ s__('Pipelines|Review commit changes') }}
        </gl-button>
      </div>
    </template>
  </gl-alert>
</template>
