<script>
import { GlButton, GlIcon, GlDisclosureDropdown, GlTooltipDirective } from '@gitlab/ui';
import { getHTTPProtocol } from '~/lib/utils/url_utility';
import { __, sprintf } from '~/locale';
import CloneDropdownItem from './clone_dropdown_item.vue';

export default {
  components: {
    GlButton,
    GlIcon,
    GlDisclosureDropdown,
    CloneDropdownItem,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    sshLink: {
      type: String,
      required: false,
      default: '',
    },
    httpLink: {
      type: String,
      required: false,
      default: '',
    },
  },
  computed: {
    httpLabel() {
      const protocol = this.httpLink ? getHTTPProtocol(this.httpLink)?.toUpperCase() : '';
      return sprintf(__('Clone with %{protocol}'), { protocol });
    },
  },
  labels: {
    defaultLabel: __('Clone'),
    ssh: __('Clone with SSH'),
  },
};
</script>
<template>
  <gl-disclosure-dropdown
    :toggle-text="$options.labels.defaultLabel"
    category="primary"
    variant="confirm"
    placement="right"
  >
    <template #toggle>
      <gl-button
        class="gl-new-dropdown-toggle gl-w-full"
        button-text-classes="gl-display-flex gl-justify-content-space-between gl-w-full"
        category="primary"
        variant="confirm"
        tabindex="0"
      >
        <span>{{ $options.labels.defaultLabel }}</span>
        <gl-icon class="gl-ml-2" name="chevron-down" />
      </gl-button>
    </template>
    <clone-dropdown-item
      v-if="sshLink"
      :label="$options.labels.ssh"
      :link="sshLink"
      test-id="copy-ssh-url-button"
    />
    <clone-dropdown-item
      v-if="httpLink"
      :label="httpLabel"
      :link="httpLink"
      test-id="copy-http-url-button"
    />
  </gl-disclosure-dropdown>
</template>
