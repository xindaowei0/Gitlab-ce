<script>
import { GlButton, GlCard } from '@gitlab/ui';
import { s__ } from '~/locale';
import Tracking from '~/tracking';
import { mergeUrlParams } from '~/lib/utils/url_utility';
import { MIGRATE_FROM_JENKINS_TRACKING_LABEL } from '~/ci/pipelines_page/constants';
import { STARTER_TEMPLATE_NAME } from '~/ci/pipeline_editor/constants';
import { helpPagePath } from '~/helpers/help_page_helper';

export default {
  name: 'CiCards',
  components: {
    GlButton,
    GlCard,
  },
  STARTER_TEMPLATE_NAME,
  MIGRATION_PLAN_HELP_PATH: helpPagePath('ci/migration/plan_a_migration'),
  mixins: [Tracking.mixin()],
  inject: ['pipelineEditorPath', 'showJenkinsCiPrompt'],
  data() {
    return {
      jenkinsMigrationTrackingLabel: MIGRATE_FROM_JENKINS_TRACKING_LABEL,
      gettingStartedTrackingLabel: STARTER_TEMPLATE_NAME,
    };
  },
  computed: {
    cards() {
      return [
        {
          id: 'jenkins_migration',
          buttonLink: this.$options.MIGRATION_PLAN_HELP_PATH,
          buttonText: s__('Pipelines|Start with a migration plan'),
          description: s__(
            'Pipelines|Take advantage of simple, scalable pipelines and CI/CD-enabled features. You can view integration results, security scans, tests, code coverage and more directly in merge requests!',
          ),
          emoji: 'rocket',
          isVisible: this.showJenkinsCiPrompt,
          styles: 'gl-bg-blue-50',
          title: s__('Pipelines|Migrate to GitLab CI/CD from Jenkins'),
          trackingLabel: this.jenkinsMigrationTrackingLabel,
        },
        {
          id: 'getting_started',
          buttonLink: this.gettingStartedTemplateUrl,
          buttonText: s__('Pipelines|Try test template'),
          description: s__(
            'Pipelines|Get familiar with GitLab CI syntax by setting up a simple pipeline running a  "Hello world" script to see how it runs, explore how CI/CD works.',
          ),
          emoji: 'wave',
          isVisible: true,
          title: s__('Pipelines|"Hello world" with GitLab CI'),
          trackingLabel: this.gettingStartedTrackingLabel,
        },
      ];
    },
    gettingStartedTemplateUrl() {
      return mergeUrlParams({ template: STARTER_TEMPLATE_NAME }, this.pipelineEditorPath);
    },
  },
  mounted() {
    if (this.showJenkinsCiPrompt) {
      this.trackEvent('render', this.jenkinsMigrationTrackingLabel);
    }
  },
  methods: {
    trackEvent(label) {
      this.track('template_clicked', { label });
    },
  },
};
</script>
<template>
  <div class="gl-grid gl-gap-5 md:gl-grid-cols-2 lg:gl-grid-cols-4">
    <template v-for="card in cards">
      <gl-card
        v-if="card.isVisible"
        :key="card.id"
        :body-class="['gl-h-full']"
        :class="card.styles"
      >
        <div class="gl-flex !gl-h-full gl-flex-col gl-justify-between gl-gap-4">
          <div>
            <gl-emoji class="gl-pb-5 gl-text-size-h2-xl" :data-name="card.emoji" />
            <div class="gl-mb-3">
              <strong class="gl-mb-2 gl-text-gray-800">{{ card.title }}</strong>
            </div>
            <p class="gl-flex-grow gl-text-sm">
              {{ card.description }}
            </p>
          </div>

          <gl-button
            category="primary"
            variant="confirm"
            :href="card.buttonLink"
            target="_blank"
            @click="trackEvent(card.trackingLabel)"
          >
            {{ card.buttonText }}
          </gl-button>
        </div>
      </gl-card>
    </template>
  </div>
</template>
