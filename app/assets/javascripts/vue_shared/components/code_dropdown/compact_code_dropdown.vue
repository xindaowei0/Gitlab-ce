<script>
import { GlDisclosureDropdown, GlDisclosureDropdownGroup, GlTooltipDirective } from '@gitlab/ui';
import { getHTTPProtocol } from '~/lib/utils/url_utility';
import { __, sprintf } from '~/locale';
import CodeDropdownCloneItem from './code_dropdown_clone_item.vue';
import CodeDropdownDownloadItem from './code_dropdown_download_item.vue';
import CodeDropdownIdeGroup from './code_dropdown_ide_group.vue';

export default {
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownGroup,
    CodeDropdownCloneItem,
    CodeDropdownDownloadItem,
    CodeDropdownIdeGroup,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    sshUrl: {
      type: String,
      required: false,
      default: '',
    },
    httpUrl: {
      type: String,
      required: false,
      default: '',
    },
    kerberosUrl: {
      type: String,
      required: false,
      default: null,
    },
    xcodeUrl: {
      type: String,
      required: false,
      default: '',
    },
    currentPath: {
      type: String,
      required: false,
      default: null,
    },
    directoryDownloadLinks: {
      type: Array,
      required: false,
      default: null,
    },
  },
  computed: {
    httpLabel() {
      const protocol = this.httpUrl ? getHTTPProtocol(this.httpUrl)?.toUpperCase() : '';
      return sprintf(__('Clone with %{protocol}'), { protocol });
    },
    sshUrlEncoded() {
      return encodeURIComponent(this.sshUrl);
    },
    httpUrlEncoded() {
      return encodeURIComponent(this.httpUrl);
    },
    ideGroup() {
      const groups = [
        this.createIdeGroup(__('Visual Studio Code'), this.$options.vsCodeBaseUrl),
        this.createIdeGroup(__('IntelliJ IDEA'), this.$options.jetBrainsBaseUrl),
      ];

      if (this.xcodeUrl) {
        groups.push({
          text: __('Xcode'),
          type: 'button',
          href: this.xcodeUrl,
        });
      }

      return groups.filter((group) => group.items?.length || group.href);
    },
    sourceCodeGroup() {
      return this.directoryDownloadLinks.map((link) => ({
        text: link.text,
        href: link.path,
        extraAttrs: {
          rel: 'nofollow',
          download: '',
        },
      }));
    },
    directoryDownloadLinksGroup() {
      return this.directoryDownloadLinks.map((link) => ({
        text: link.text,
        href: `${link.path}?path=${this.currentPath}`,
        extraAttrs: {
          rel: 'nofollow',
          download: '',
        },
      }));
    },
  },
  methods: {
    closeDropdown() {
      this.$refs.dropdown.close();
    },
    createIdeGroup(name, baseUrl) {
      return {
        text: name,
        type: 'button-group',
        items: [
          Boolean(this.sshUrl) && {
            text: __('SSH'),
            href: `${baseUrl}${this.sshUrlEncoded}`,
          },
          Boolean(this.httpUrl) && {
            text: __('HTTPS'),
            href: `${baseUrl}${this.httpUrlEncoded}`,
          },
        ].filter(Boolean),
      };
    },
  },
  vsCodeBaseUrl: 'vscode://vscode.git/clone?url=',
  jetBrainsBaseUrl:
    'jetbrains://idea/checkout/git?idea.required.plugins.id=Git4Idea&checkout.repo=',
  i18n: {
    defaultLabel: __('Code'),
    cloneWithSsh: __('Clone with SSH'),
    cloneWithKerberos: __('Clone with KRB5'),
    openWith: __('Open with'),
    downloadSourceCode: __('Download source code'),
    downloadDirectory: __('Download directory'),
  },
};
</script>
<template>
  <gl-disclosure-dropdown
    ref="dropdown"
    :toggle-text="$options.i18n.defaultLabel"
    category="primary"
    variant="confirm"
    placement="bottom-end"
    class="code-dropdown gl-text-left"
    fluid-width
    data-testid="code-dropdown"
    :auto-close="false"
  >
    <gl-disclosure-dropdown-group v-if="sshUrl">
      <code-dropdown-clone-item
        :label="$options.i18n.cloneWithSsh"
        label-class="!gl-text-sm !gl-pt-2"
        :link="sshUrl"
        name="ssh_project_clone"
        input-id="copy-ssh-url-input"
        test-id="copy-ssh-url-button"
      />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group v-if="httpUrl">
      <code-dropdown-clone-item
        :label="httpLabel"
        label-class="!gl-text-sm !gl-pt-2"
        :link="httpUrl"
        name="http_project_clone"
        input-id="copy-http-url-input"
        test-id="copy-http-url-button"
      />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group v-if="kerberosUrl">
      <code-dropdown-clone-item
        :label="$options.i18n.cloneWithKerberos"
        label-class="!gl-text-sm !gl-pt-2"
        :link="kerberosUrl"
        name="kerberos_project_clone"
        input-id="copy-http-url-input"
        test-id="copy-http-url-button"
      />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group bordered @action="closeDropdown">
      <template #group-label>{{ $options.i18n.openWith }}</template>
      <code-dropdown-ide-group :items="ideGroup" :close-dropdown="closeDropdown" />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group v-if="directoryDownloadLinks" bordered>
      <template #group-label>{{ $options.i18n.downloadSourceCode }}</template>
      <code-dropdown-download-item :items="sourceCodeGroup" :close-dropdown="closeDropdown" />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group
      v-if="currentPath && directoryDownloadLinks"
      bordered
      @action="closeDropdown"
    >
      <template #group-label>{{ $options.i18n.downloadDirectory }}</template>
      <code-dropdown-download-item
        :items="directoryDownloadLinksGroup"
        :close-dropdown="closeDropdown"
      />
    </gl-disclosure-dropdown-group>
  </gl-disclosure-dropdown>
</template>
<style>
/* Temporary override until we have
   * widths available in GlDisclosureDropdown
   * https://gitlab.com/gitlab-org/gitlab-ui/-/issues/2501
   */
.code-dropdown .gl-new-dropdown-panel {
  width: 100%;
  max-width: 348px;
}
</style>
