<!-- eslint-disable @gitlab/vue-require-i18n-strings -->
<!-- eslint-disable @gitlab/require-i18n-strings -->
<script>
import {
  GlFormRadioGroup,
  GlFormRadio,
  GlFormInput,
  GlIcon,
  GlFormCheckboxGroup,
  GlFormCheckbox,
  GlFormSelect,
} from '@gitlab/ui';
import ApplicationSettingsSection from '~/application_settings/components/application_settings_section.vue';

export default {
  components: {
    ApplicationSettingsSection,
    GlFormRadioGroup,
    GlFormRadio,
    GlFormInput,
    GlIcon,
    GlFormCheckboxGroup,
    GlFormCheckbox,
    GlFormSelect,
  },
  props: {
    organizationId: {
      type: Number,
      required: true,
    },
    showOrganizationSelect: {
      type: Boolean,
      required: true,
    },
  },
  fields: {
    default_project_creation: {
      label: 'Default project creation protection',
    },
    default_project_deletion_protection: {
      label: 'Allowed to delete projects',
    },
    deletion_adjourned_period: {
      label: 'Deletion protection',
    },
    default_project_visibility: {
      label: 'Default project visibility',
    },
    default_snippet_visibility: {
      label: 'Default snippet visibility',
    },
    default_group_visibility: {
      label: 'Default group visibility',
    },
    restricted_visibility_levels: {
      label: 'Restricted visibility levels',
    },
    enabled_git_access_protocol: {
      label: 'Enabled Git access protocols',
      groupAttrs: {
        description: 'Allow only the selected protocols to be used for Git access.',
      },
      defaultValue: null,
    },
    custom_http_clone_url_root: {
      label: 'Custom Git clone URL for HTTP(S)',
      inputAttrs: {
        placeholder: 'https://git.example.com',
      },
      groupAttrs: {
        description: 'Replaces the clone URL root.',
      },
    },
    rsa_key_restriction: {
      label: 'RSA SSH keys',
      defaultValue: '0',
    },
    dsa_key_restriction: {
      label: 'DSA SSH keys',
      defaultValue: '0',
    },
    ecdsa_key_restriction: {
      label: 'ECDSA SSH keys',
      defaultValue: '0',
    },
    ed25519_key_restriction: {
      label: 'ED25519 SSH keys',
      defaultValue: '0',
    },
    ecdsa_sk_key_restriction: {
      label: 'ECDSA_SK SSH keys',
      defaultValue: '0',
    },
    ed25519_sk_key_restriction: {
      label: 'ED25519_SK SSH keys',
      defaultValue: '0',
    },
    disable_personal_access_tokens: {
      label: 'Personal access tokens',
      defaultValue: '0',
    },
    disable_feed_token: {
      label: 'Feed token',
      defaultValue: '0',
    },
    globally_allowed_ips: {
      label: 'Globally-allowed IP ranges',
      inputAttrs: {
        placeholder: '10.0.0.0/8, 192.168.1.0/24',
      },
      groupAttrs: {
        description:
          'Specify IP ranges that are always allowed for inbound traffic, for use with group-level IP restrictions. Runner and Pages daemon internal IPs should be listed here so that they can access project artifacts.',
      },
    },
  },
};
</script>

<template>
  <application-settings-section
    id="js-visibility-settings"
    class="gl-mt-5"
    :fields="$options.fields"
    :organization-id="organizationId"
    :show-organization-select="showOrganizationSelect"
  >
    <template #title>Visibility and access controls</template>
    <template #description
      >Set visibility of project contents and configure Git access protocols.</template
    >

    <template #input(default_project_creation)="{ value, input }">
      <gl-form-radio-group :checked="value" @input="input">
        <gl-form-radio value="0">No one</gl-form-radio>
        <gl-form-radio value="1">Maintainers</gl-form-radio>
        <gl-form-radio value="2">Developers + Maintainers</gl-form-radio>
      </gl-form-radio-group>
    </template>

    <template #input(default_project_deletion_protection)="{ value, input }">
      <gl-form-radio-group :checked="value" @input="input">
        <gl-form-radio value="false">Owners and administrators</gl-form-radio>
        <gl-form-radio value="true">Administrators</gl-form-radio>
      </gl-form-radio-group>
    </template>

    <template #group(deletion_adjourned_period)-label-description>
      Period that deleted groups and projects will remain restorable for. Personal projects are
      always deleted immediately. Learn more.
    </template>
    <template #input(deletion_adjourned_period)="{ id, value, input }">
      <div class="gl-flex gl-items-center">
        <gl-form-input :id="id" type="number" width="xs" :value="value" @input="input" />
        <span class="gl-ml-3">days</span>
      </div>
    </template>

    <template #input(default_project_visibility)="{ value, input }">
      <gl-form-radio-group :checked="value" @input="input">
        <gl-form-radio value="private">
          <div>
            <gl-icon name="lock" />
            <span>Private</span>
          </div>
          <template #help
            >Project access must be granted explicitly to each user. If this project is part of a
            group, access is granted to members of the group.</template
          >
        </gl-form-radio>
        <gl-form-radio value="internal">
          <div>
            <gl-icon name="shield" />
            <span>Internal</span>
          </div>
          <template #help
            >The project can be accessed by any logged in user except external users.</template
          >
        </gl-form-radio>
        <gl-form-radio value="public">
          <div>
            <gl-icon name="earth" />
            <span>Public</span>
          </div>
          <template #help>The project can be accessed without any authentication.</template>
        </gl-form-radio>
      </gl-form-radio-group>
    </template>

    <template #input(default_snippet_visibility)="{ value, input }">
      <gl-form-radio-group :checked="value" @input="input">
        <gl-form-radio value="private">
          <div>
            <gl-icon name="lock" />
            <span>Private</span>
          </div>
        </gl-form-radio>
        <gl-form-radio value="internal">
          <div>
            <gl-icon name="shield" />
            <span>Internal</span>
          </div>
        </gl-form-radio>
        <gl-form-radio value="public">
          <div>
            <gl-icon name="earth" />
            <span>Public</span>
          </div>
        </gl-form-radio>
      </gl-form-radio-group>
    </template>

    <template #input(default_group_visibility)="{ value, input }">
      <gl-form-radio-group :checked="value" @input="input">
        <gl-form-radio value="private">
          <div>
            <gl-icon name="lock" />
            <span>Private</span>
          </div>
        </gl-form-radio>
        <gl-form-radio value="internal">
          <div>
            <gl-icon name="shield" />
            <span>Internal</span>
          </div>
        </gl-form-radio>
        <gl-form-radio value="public">
          <div>
            <gl-icon name="earth" />
            <span>Public</span>
          </div>
        </gl-form-radio>
      </gl-form-radio-group>
    </template>

    <template #group(restricted_visibility_levels)-label-description>
      Prevent non-administrators from using the selected visibility levels for groups, projects and
      snippets. The selected level must be different from the selected default group and project
      visibility. Learn more.
    </template>
    <template #input(restricted_visibility_levels)="{ value, input }">
      <gl-form-checkbox-group :checked="value" @input="input">
        <gl-form-checkbox value="private">
          <div>
            <gl-icon name="lock" />
            <span>Private</span>
          </div>
          <template #help
            >If selected, only administrators are able to create private groups, projects, and
            snippets.</template
          >
        </gl-form-checkbox>
        <gl-form-checkbox value="internal">
          <div>
            <gl-icon name="shield" />
            <span>Internal</span>
          </div>
          <template #help
            >If selected, only administrators are able to create internal groups, projects, and
            snippets.</template
          >
        </gl-form-checkbox>
        <gl-form-checkbox value="public">
          <div>
            <gl-icon name="earth" />
            <span>Public</span>
          </div>
          <template #help
            >If selected, only administrators are able to create public groups, projects, and
            snippets. Also, profiles are only visible to authenticated users.</template
          >
        </gl-form-checkbox>
      </gl-form-checkbox-group>
    </template>

    <template #input(enabled_git_access_protocol)="{ id, value, input }">
      <gl-form-select
        :id="id"
        :value="value"
        :options="[
          { value: null, text: 'Both SSH and HTTP(S)' },
          { value: 'ssh', text: 'Only SSH' },
          { value: 'http', text: 'Only HTTP(S)' },
        ]"
        @input="input"
      />
    </template>

    <template #input(rsa_key_restriction)="{ id, value, input }">
      <gl-form-select
        :id="id"
        :value="value"
        :options="[
          { value: '0', text: 'Are allowed' },
          { value: '1024', text: 'Must be at least 1024 bits' },
          { value: '2048', text: 'Must be at least 2048 bits' },
          { value: '3072', text: 'Must be at least 3072 bits' },
          { value: '4096', text: 'Must be at least 4096 bits' },
          { value: '-1', text: 'Are forbidden' },
        ]"
        @input="input"
      />
    </template>

    <template #input(dsa_key_restriction)="{ id, value, input }">
      <gl-form-select
        :id="id"
        :value="value"
        :options="[
          { value: '0', text: 'Are allowed' },
          { value: '1024', text: 'Must be at least 1024 bits' },
          { value: '2048', text: 'Must be at least 2048 bits' },
          { value: '3072', text: 'Must be at least 3072 bits' },
          { value: '-1', text: 'Are forbidden' },
        ]"
        @input="input"
      />
    </template>

    <template #input(ecdsa_key_restriction)="{ id, value, input }">
      <gl-form-select
        :id="id"
        :value="value"
        :options="[
          { value: '0', text: 'Are allowed' },
          { value: '256', text: 'Must be at least 256 bits' },
          { value: '384', text: 'Must be at least 384 bits' },
          { value: '521', text: 'Must be at least 521 bits' },
          { value: '-1', text: 'Are forbidden' },
        ]"
        @input="input"
      />
    </template>

    <template #input(ed25519_key_restriction)="{ id, value, input }">
      <gl-form-select
        :id="id"
        :value="value"
        :options="[
          { value: '0', text: 'Are allowed' },
          { value: '256', text: 'Must be at least 256 bits' },
          { value: '-1', text: 'Are forbidden' },
        ]"
        @input="input"
      />
    </template>

    <template #input(ecdsa_sk_key_restriction)="{ id, value, input }">
      <gl-form-select
        :id="id"
        :value="value"
        :options="[
          { value: '0', text: 'Are allowed' },
          { value: '256', text: 'Must be at least 256 bits' },
          { value: '-1', text: 'Are forbidden' },
        ]"
        @input="input"
      />
    </template>

    <template #input(ed25519_sk_key_restriction)="{ id, value, input }">
      <gl-form-select
        :id="id"
        :value="value"
        :options="[
          { value: '0', text: 'Are allowed' },
          { value: '256', text: 'Must be at least 256 bits' },
          { value: '-1', text: 'Are forbidden' },
        ]"
        @input="input"
      />
    </template>

    <template #input(disable_personal_access_tokens)="{ value, input }">
      <gl-form-checkbox :checked="value" value="1" @input="input"
        >Disable personal access tokens</gl-form-checkbox
      >
    </template>

    <template #input(disable_feed_token)="{ value, input }">
      <gl-form-checkbox :checked="value" value="1" @input="input"
        >Disable feed token</gl-form-checkbox
      >
    </template>
  </application-settings-section>
</template>
