<script>
import {
  GlDisclosureDropdown,
  GlDisclosureDropdownGroup,
  GlTooltipDirective,
  GlLoadingIcon,
} from '@gitlab/ui';
// import CeWebIdeLink from '~/vue_shared/components/web_ide_link.vue';
import glFeatureFlagMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import WorkspacesDropdownGroup from 'ee_component/workspaces/dropdown_group/components/workspaces_dropdown_group.vue';
import GetProjectDetailsQuery from 'ee_component/workspaces/common/components/get_project_details_query.vue';
import { getHTTPProtocol } from '~/lib/utils/url_utility';
import { __, sprintf } from '~/locale';
import CodeDropdownItem from './code_dropdown_item.vue';

export default {
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownGroup,
    CodeDropdownItem,
    GlLoadingIcon,
    WorkspacesDropdownGroup,
    GetProjectDetailsQuery,
    // CeWebIdeLink,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [glFeatureFlagMixin()],
  inject: {
    newWorkspacePath: {
      default: '',
    },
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
    // ...CeWebIdeLink.props,
    projectPath: {
      type: String,
      required: false,
      default: '',
    },
    projectId: {
      type: Number,
      required: false,
      default: 0,
    },
  },
  data() {
    return {
      isDropdownVisible: false,
      projectDetailsLoaded: false,
      supportsWorkspaces: false,
    };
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
      const items = [
        Boolean(this.sshUrl) && {
          text: __('Visual Studio Code (SSH)'),
          href: `${this.$options.vsCodeBaseUrl}${this.sshUrlEncoded}`,
        },
        Boolean(this.httpUrl) && {
          text: __('Visual Studio Code (HTTPS)'),
          href: `${this.$options.vsCodeBaseUrl}${this.httpUrlEncoded}`,
        },
        Boolean(this.sshUrl) && {
          text: __('IntelliJ IDEA (SSH)'),
          href: `${this.$options.jetBrainsBaseUrl}${this.sshUrlEncoded}`,
        },
        Boolean(this.httpUrl) && {
          text: __('IntelliJ IDEA (HTTPS)'),
          href: `${this.$options.jetBrainsBaseUrl}${this.httpUrlEncoded}`,
        },
        Boolean(this.xcodeUrl) && {
          text: __('Xcode'),
          href: this.xcodeUrl,
        },
      ].filter(Boolean);

      return {
        name: this.$options.i18n.openInIDE,
        items,
      };
    },
    sourceCodeGroup() {
      const items = this.directoryDownloadLinks.map((link) => ({
        text: link.text,
        href: link.path,
        extraAttrs: {
          rel: 'nofollow',
          download: '',
        },
      }));

      return {
        name: this.$options.i18n.downloadSourceCode,
        items,
      };
    },
    directoryDownloadLinksGroup() {
      const items = this.directoryDownloadLinks.map((link) => ({
        text: link.text,
        href: `${link.path}?path=${this.currentPath}`,
        extraAttrs: {
          rel: 'nofollow',
          download: '',
        },
      }));

      return {
        name: this.$options.i18n.downloadDirectory,
        items,
      };
    },
    isWorkspacesDropdownGroupAvailable() {
      return this.glFeatures.remoteDevelopment;
    },
    shouldRenderWorkspacesDropdownGroup() {
      return this.isWorkspacesDropdownGroupAvailable && this.isDropdownVisible;
    },
    shouldRenderWorkspacesDropdownGroupBeforeActions() {
      return this.shouldRenderWorkspacesDropdownGroup && this.supportsWorkspaces;
    },
    shouldRenderWorkspacesDropdownGroupAfterActions() {
      return this.shouldRenderWorkspacesDropdownGroup && !this.supportsWorkspaces;
    },
  },
  methods: {
    closeDropdown() {
      this.$refs.dropdown.close();
    },
    onDropdownShown() {
      this.isDropdownVisible = true;
    },
    onDropdownHidden() {
      this.isDropdownVisible = false;
    },
    onProjectDetailsResult({ clusterAgents }) {
      this.projectDetailsLoaded = true;
      this.supportsWorkspaces = clusterAgents.length > 0;
    },
    onProjectDetailsError() {
      this.projectDetailsLoaded = true;
    },
  },
  vsCodeBaseUrl: 'vscode://vscode.git/clone?url=',
  jetBrainsBaseUrl:
    'jetbrains://idea/checkout/git?idea.required.plugins.id=Git4Idea&checkout.repo=',
  i18n: {
    defaultLabel: __('Code'),
    cloneWithSsh: __('Clone with SSH'),
    cloneWithKerberos: __('Clone with KRB5'),
    openInIDE: __('Open in your IDE'),
    downloadSourceCode: __('Download source code'),
    downloadDirectory: __('Download this directory'),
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
    @shown="onDropdownShown"
    @hidden="onDropdownHidden"
  >
    <gl-disclosure-dropdown-group v-if="sshUrl">
      <code-dropdown-item
        :label="$options.i18n.cloneWithSsh"
        label-class="!gl-text-sm !gl-pt-2"
        :link="sshUrl"
        name="ssh_project_clone"
        input-id="copy-ssh-url-input"
        test-id="copy-ssh-url-button"
      />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group v-if="httpUrl">
      <code-dropdown-item
        :label="httpLabel"
        label-class="!gl-text-sm !gl-pt-2"
        :link="httpUrl"
        name="http_project_clone"
        input-id="copy-http-url-input"
        test-id="copy-http-url-button"
      />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group v-if="kerberosUrl">
      <code-dropdown-item
        :label="$options.i18n.cloneWithKerberos"
        label-class="!gl-text-sm !gl-pt-2"
        :link="kerberosUrl"
        name="kerberos_project_clone"
        input-id="copy-http-url-input"
        test-id="copy-http-url-button"
      />
    </gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-group :group="ideGroup" bordered @action="closeDropdown" />
    <gl-disclosure-dropdown-group
      v-if="directoryDownloadLinks"
      :group="sourceCodeGroup"
      bordered
      @action="closeDropdown"
    />
    <gl-disclosure-dropdown-group
      v-if="currentPath && directoryDownloadLinks"
      :group="directoryDownloadLinksGroup"
      bordered
      @action="closeDropdown"
    />
    <!--    <gl-disclosure-dropdown-group bordered>-->
    <!--      <ce-web-ide-link-->
    <!--        v-bind="$props"-->
    <!--        @edit="$emit('edit', $event)"-->
    <!--        @shown="onDropdownShown"-->
    <!--        @hidden="onDropdownHidden"-->
    <!--      >-->
    <!--        <template v-if="shouldRenderWorkspacesDropdownGroup" #after-actions>-->
    <!--          <get-project-details-query-->
    <!--            :project-full-path="projectPath"-->
    <!--            @result="onProjectDetailsResult"-->
    <!--            @error="onProjectDetailsError"-->
    <!--          />-->
    <!--          <workspaces-dropdown-group-->
    <!--            v-if="projectDetailsLoaded"-->
    <!--            :new-workspace-path="newWorkspacePath"-->
    <!--            :project-id="projectId"-->
    <!--            :project-full-path="projectPath"-->
    <!--            :supports-workspaces="supportsWorkspaces"-->
    <!--            border-position="top"-->
    <!--          />-->
    <!--          <div v-else class="gl-my-3">-->
    <!--            <gl-loading-icon />-->
    <!--          </div>-->
    <!--        </template>-->
    <!--      </ce-web-ide-link>-->
    <gl-disclosure-dropdown-group v-if="shouldRenderWorkspacesDropdownGroup" bordered>
      <get-project-details-query
        :project-full-path="projectPath"
        @result="onProjectDetailsResult"
        @error="onProjectDetailsError"
      />
      <workspaces-dropdown-group
        v-if="projectDetailsLoaded"
        :new-workspace-path="newWorkspacePath"
        :project-id="projectId"
        :project-full-path="projectPath"
        :supports-workspaces="supportsWorkspaces"
        border-position="top"
      />
      <div v-else class="gl-my-3">
        <gl-loading-icon />
      </div>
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
