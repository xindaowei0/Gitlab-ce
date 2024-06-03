<script>
import { GlAlert, GlButton, GlSprintf, GlLink } from '@gitlab/ui';
import { __ } from '~/locale';
import { DOCS_URL_IN_EE_DIR } from '~/lib/utils/url_utility';

export default {
  name: 'WebIdeError',
  components: {
    GlAlert,
    GlButton,
    GlSprintf,
    GlLink,
  },
  methods: {
    reload: () => window.location.reload(),
  },
  i18n: {
    title: __('Failed to load Web IDE'),
    message: __(
      'See the developer console for more information. Reload the page, or sign out then in again, and try loading the Web IDE again. If the problem persists, %{reportIssue}.',
    ),
    linkText: __('report an issue'),
    primaryButtonText: __('Reload'),
    secondaryButtonText: __('Sign out'),
  },
  REPORT_ISSUE_URL: `${DOCS_URL_IN_EE_DIR}/user/project/web_ide/#report-an-issue`,
  SIGN_OUT_URL: '/users/sign_out',
};
</script>
<template>
  <div class="gl-max-w-80 m-auto gl-pt-6">
    <gl-alert variant="danger" :dismissible="false" :title="$options.i18n.title">
      <gl-sprintf :message="$options.i18n.message">
        <template #reportIssue>
          <gl-link :href="$options.REPORT_ISSUE_URL" target="_blank">{{
            $options.i18n.linkText
          }}</gl-link>
        </template>
      </gl-sprintf>
      <template #actions>
        <gl-button variant="confirm" category="primary" @click="reload">{{
          $options.i18n.primaryButtonText
        }}</gl-button>
        <gl-button
          category="secondary"
          class="gl-ml-3"
          data-method="post"
          :href="$options.SIGN_OUT_URL"
          >{{ $options.i18n.secondaryButtonText }}</gl-button
        >
      </template>
    </gl-alert>
  </div>
</template>
