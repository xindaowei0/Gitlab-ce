<script>
import UsageBanner from '~/vue_shared/components/usage_quotas/usage_banner.vue';
import NumberToHumanSize from '~/vue_shared/components/number_to_human_size/number_to_human_size.vue';
import HelpPageLink from '~/vue_shared/components/help_page_link/help_page_link.vue';
import { translations } from 'ee_else_ce/usage_quotas/storage/namespace/dependency_proxy_usage_translations';

export default {
  name: 'DependencyProxyUsage',
  components: {
    NumberToHumanSize,
    HelpPageLink,
    UsageBanner,
  },
  props: {
    dependencyProxyTotalSize: {
      type: Number,
      required: false,
      default: 0,
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  translations,
};
</script>
<template>
  <usage-banner :loading="loading">
    <template #left-primary-text>
      {{ $options.translations.dependencyProxy }}
    </template>
    <template #left-secondary-text>
      <div data-testid="dependency-proxy-description">
        {{ $options.translations.dependencyProxyDescription }}
        <help-page-link href="user/packages/dependency_proxy/_index">
          {{ __('More information') }}
        </help-page-link>
      </div>
    </template>
    <template #right-primary-text>
      {{ $options.translations.storageUsed }}
    </template>
    <template #right-secondary-text>
      <number-to-human-size
        :value="dependencyProxyTotalSize"
        data-testid="dependency-proxy-size-content"
      />
    </template>
  </usage-banner>
</template>
