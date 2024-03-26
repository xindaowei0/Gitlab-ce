<script>
import { GlDisclosureDropdown, GlTooltipDirective, GlFormInputGroup, GlButton } from '@gitlab/ui';
import { escape as esc } from 'lodash';
import { getHTTPProtocol } from '~/lib/utils/url_utility';
import { __, sprintf } from '~/locale';
import CloneDropdownItem from './clone_dropdown_item.vue';

const MSG_EMBED = __('Embed');
const MSG_SHARE = __('Share');
const MSG_COPY = __('Copy');

export default {
  components: {
    GlDisclosureDropdown,
    CloneDropdownItem,
    GlFormInputGroup,
    GlButton,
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
    url: {
      type: String,
      required: true,
    },
    embeddable: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    httpLabel() {
      const protocol = this.httpLink ? getHTTPProtocol(this.httpLink)?.toUpperCase() : '';
      return sprintf(__('Clone with %{protocol}'), { protocol });
    },
    sections() {
      return [
        // eslint-disable-next-line no-useless-escape
        { name: MSG_EMBED, value: `<script src="${esc(this.url)}.js"><\/script>` },
        { name: MSG_SHARE, value: this.url },
      ];
    },
  },
  MSG_EMBED,
  MSG_COPY,
  labels: {
    defaultLabel: __('Code'),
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
    <clone-dropdown-item
      v-if="sshLink"
      :label="$options.labels.ssh"
      :link="sshLink"
      test-id="copy-ssh-url-button"
      label-class="gl-font-sm! gl-pt-2!"
    />
    <clone-dropdown-item
      v-if="httpLink"
      :label="httpLabel"
      :link="httpLink"
      test-id="copy-http-url-button"
      label-class="gl-font-sm! gl-pt-2!"
    />
    <template v-if="embeddable">
      <template v-for="{ name, value } in sections">
        <li :key="name" :data-testid="`section-${name}`" class="gl-px-4 gl-py-2">
          <h5 class="gl-font-sm gl-mt-1 gl-mb-2" data-testid="header">{{ name }}</h5>
          <gl-form-input-group :value="value" readonly select-on-click :label="name">
            <template #append>
              <gl-button
                v-gl-tooltip.hover
                :title="$options.MSG_COPY"
                :aria-label="$options.MSG_COPY"
                :data-clipboard-text="value"
                icon="copy-to-clipboard"
                data-testid="copy-button"
                :data-qa-action="name"
              />
            </template>
          </gl-form-input-group>
        </li>
      </template>
    </template>
  </gl-disclosure-dropdown>
</template>
