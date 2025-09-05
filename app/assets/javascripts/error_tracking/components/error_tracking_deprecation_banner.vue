<script>
import { GlBanner } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import UserCalloutDismisser from '~/vue_shared/components/user_callout_dismisser.vue';

export default {
  name: 'ErrorTrackingDeprecationBanner',
  components: { GlBanner, UserCalloutDismisser },
  inputDocLink: helpPagePath('operations/error_tracking.md'),
};
</script>

<template>
  <user-callout-dismisser feature-name="error_tracking_deprecation_banner">
    <template #default="{ shouldShowCallout, dismiss }">
      <gl-banner
        v-if="shouldShowCallout"
        class="gl-mb-4 gl-mt-2"
        :title="s__('ErrorTracking|Error Tracking is deprecated')"
        variant="warning"
        :button-text="s__('ErrorTracking|Learn more')"
        :button-link="$options.inputDocLink"
        @close="dismiss"
      >
        <p>
          {{
            s__(
              "ErrorTracking|This feature is deprecated and planned for removal. Review the timeline and migration guidance to ensure your workflows aren't disrupted.",
            )
          }}
        </p>
      </gl-banner>
    </template>
  </user-callout-dismisser>
</template>
