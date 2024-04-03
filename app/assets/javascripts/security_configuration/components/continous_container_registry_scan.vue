<script>
import { GlToggle, GlLink, GlAlert } from '@gitlab/ui';
import SetContainerScanningForRegistry from '~/security_configuration/graphql/set_container_scanning_for_registry.graphql';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { __, s__ } from '~/locale';
import { helpPagePath } from '~/helpers/help_page_helper';

export default {
  name: 'ContinuousContainerRegistryScan',
  components: { GlToggle, GlLink, GlAlert },
  mixins: [glFeatureFlagsMixin()],
  inject: ['containerScanningForRegistryEnabled', 'projectFullPath'],
  i18n: {
    title: s__('CVS|Continuous Container Scanning'),
    description: s__(
      'CVS|Scan for vulnerabilities when a container image or the advisory database is updated.',
    ),
    learnMore: __('Learn more'),
  },
  props: {
    feature: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      toggleValue: this.containerScanningForRegistryEnabled,
      errorMessage: '',
      isAlertDismissed: false,
    };
  },
  computed: {
    isFeatureConfigured() {
      return this.feature.available && this.feature.configured;
    },
    shouldShowAlert() {
      return this.errorMessage && !this.isAlertDismissed;
    },
  },
  methods: {
    reportError(error) {
      this.errorMessage = error;
      this.isAlertDismissed = false;
    },
    async toggleCVS(checked) {
      try {
        const { data } = await this.$apollo.mutate({
          mutation: SetContainerScanningForRegistry,
          variables: {
            input: {
              projectPath: this.projectFullPath,
              enable: checked,
            },
          },
        });

        const { errors } = data.setContainerScanningForRegistry;

        if (errors.length > 0) {
          this.reportError(errors[0].message);
        }
        if (data.setContainerScanningForRegistry !== null) {
          this.toggleValue = checked;
        }
      } catch (error) {
        this.reportError(error);
      }
    },
  },
  CVSHelpPagePath: helpPagePath(
    'user/application_security/continuous_vulnerability_scanning/index',
  ),
};
</script>

<template>
  <div v-if="glFeatures.containerScanningForRegistry">
    <h4 class="gl-font-base gl-m-0 gl-mt-6">
      {{ $options.i18n.title }}
    </h4>
    <gl-alert
      v-if="shouldShowAlert"
      class="gl-mb-5 gl-mt-2"
      variant="danger"
      @dismiss="isAlertDismissed = true"
      >{{ errorMessage }}</gl-alert
    >
    <gl-toggle
      class="gl-mt-5"
      :disabled="!isFeatureConfigured"
      :value="toggleValue"
      :label="s__('CVS|Toggle CVS')"
      label-position="hidden"
      @change="toggleCVS"
    />

    <p class="gl-mb-0 gl-mt-5">
      {{ $options.i18n.description }}
      <gl-link :href="$options.CVSHelpPagePath" target="_blank">{{
        $options.i18n.learnMore
      }}</gl-link>
      <br />
    </p>
  </div>
</template>
