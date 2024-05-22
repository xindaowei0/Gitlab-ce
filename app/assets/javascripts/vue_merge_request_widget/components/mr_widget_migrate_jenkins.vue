<script>
import { GlBadge, GlIcon, GlLink, GlTooltipDirective } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import { s__ } from '~/locale';
import { M_JENKINS_TITLE_ICON_NAME } from '../constants';

export default {
  name: 'MRWidgetMigrateJenkinsCallout',
  M_JENKINS_TITLE_ICON_NAME,
  MIGRATION_LINK: helpPagePath('ci/migration/jenkins.md'),
  components: {
    GlBadge,
    GlLink,
    GlIcon,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  i18n: {
    title: s__('mrWidget|Migrate to GitLab CI/CD from Jenkins'),
    description: s__(
      'mrWidget|Take advantage of simple, scalable pipelines and CI/CD enabled features. You can view integration results, security scans, tests, code coverage and more directly in merge requests!',
    ),
    migrationPlan: s__('mrWidget|Start with migration plan'),
  },
  methods: {
    dismiss() {
      this.$emit('dismiss');
    },
  },
};
</script>
<template>
  <div class="mr-widget-body mr-pipeline-suggest gl-mb-3">
    <div class="gl-flex gl-items-center gl-justify-between">
      <gl-badge
        v-gl-tooltip.viewport.left
        class="ci-icon gl-p-2 ci-icon-variant-info gl-pl-2 gl-mr-3 gl-self-start"
        variant="info"
        title="Information"
        :href="$options.MIGRATION_LINK"
        size="md"
        data-testid="ci-icon"
      >
        <span class="ci-icon-gl-icon-wrapper"><gl-icon name="information" /></span>
      </gl-badge>
      <div class="gl-flex gl-items-center gl-justify-between">
        <div class="gl-flex gl-flex-wrap gl-items-center gl-justify-between">
          <div class="gl-flex gl-flex-wrap gl-w-full">
            <strong class="gl-flex gl-grow">{{ $options.i18n.title }}</strong>
            <div class="gl-flex">
              <gl-link :href="$options.MIGRATION_LINK" target="blank">{{
                $options.i18n.migrationPlan
              }}</gl-link>
              <button
                :aria-label="__('Close')"
                class="btn-blank gl-ml-4 gl-pl-2 gl-border-l-2 gl-border-solid gl-border-gray-100"
                type="button"
                data-testid="close"
                @click="dismiss"
              >
                <gl-icon name="close" class="gl-text-gray-500" />
              </button>
            </div>
          </div>
          <div class="gl-mt-2">
            {{ $options.i18n.description }}
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
