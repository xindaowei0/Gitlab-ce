<script>
import {
  GlDisclosureDropdown,
  GlDisclosureDropdownGroup,
  GlDisclosureDropdownItem,
  GlBadge,
  GlToggle,
} from '@gitlab/ui';
import { visitUrl } from '~/lib/utils/url_utility';

export default {
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownGroup,
    GlDisclosureDropdownItem,
    GlBadge,
    GlToggle,
  },
  inject: ['switchDashboardPath'],
  props: {
    newHomepageEnabled: {
      type: Boolean,
      required: false,
      default: true,
    },
  },
  methods: {
    toggleNewHomepage() {
      visitUrl(this.switchDashboardPath);
    },
    onClickProvideFeedback() {
      visitUrl('https://gitlab.com/gitlab-org/gitlab/-/issues/460910', true);
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    icon="preferences"
    :toggle-text="__('Open action menu')"
    text-sr-only
    placement="bottom-end"
  >
    <gl-disclosure-dropdown-group>
      <template #group-label>
        <span class="gl-text-sm">{{ __('Homepage redesign') }}</span>
        <gl-badge class="gl-ml-2">{{ __('Experiment') }}</gl-badge>
      </template>
      <gl-disclosure-dropdown-item @action="toggleNewHomepage">
        <div class="gl-new-dropdown-item-content">
          <div class="gl-new-dropdown-item-text-wrapper gl-flex gl-align-items-center">
            {{ __('New homepage') }}
            <gl-toggle
              :label="__('New homepage')"
              label-position="hidden"
              class="gl-ml-auto"
              :value="newHomepageEnabled"
            />
          </div>
        </div>
      </gl-disclosure-dropdown-item>
      <gl-disclosure-dropdown-item @action="onClickProvideFeedback">
        <template #list-item>{{ __('Provide feedback') }}</template>
      </gl-disclosure-dropdown-item>
    </gl-disclosure-dropdown-group>
  </gl-disclosure-dropdown>
</template>
