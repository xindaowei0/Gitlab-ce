<script>
import { GlFormRadioGroup, GlFormRadio, GlCard, GlSprintf, GlLink } from '@gitlab/ui';
import { s__ } from '~/locale';
import AdminRoleDropdown from 'ee_component/admin/users/components/admin_role_dropdown.vue';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { helpPagePath } from '~/helpers/help_page_helper';
import SummarySection from './summary_section.vue';

export const USER_TYPES = {
  regular: { value: 'regular', text: s__('AdminUsers|Regular') },
  auditor: { value: 'auditor', text: s__('AdminUsers|Auditor') },
  admin: { value: 'admin', text: s__('AdminUsers|Administrator') },
};

export default {
  i18n: {
    regularRole: s__(
      'AdminUsers|Based on member role in groups and projects. %{linkStart}Learn more about member roles.%{linkEnd}',
    ),
    auditorRole: s__(
      'AdminUsers|May be directly added to groups and projects. %{linkStart}Learn more about auditor role.%{linkEnd}',
    ),
  },
  components: {
    GlFormRadioGroup,
    GlFormRadio,
    GlCard,
    AdminRoleDropdown,
    GlSprintf,
    SummarySection,
    GlLink,
  },
  mixins: [glFeatureFlagsMixin()],
  props: {
    userType: {
      type: String,
      required: true,
    },
    isCurrentUser: {
      type: Boolean,
      required: true,
    },
    licenseAllowsAuditorUser: {
      type: Boolean,
      required: true,
    },
    adminRoleId: {
      type: Number,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      currentUserType: this.userType,
    };
  },
  computed: {
    adminHelpText() {
      return this.isCurrentUser
        ? s__(
            'AdminUsers|Full access to all groups, projects, users, features, and the Admin area. You cannot remove your own administrator access.',
          )
        : s__(
            'AdminUsers|Full access to all groups, projects, users, features, and the Admin area.',
          );
    },
    selectedUserTypeName() {
      return USER_TYPES[this.currentUserType].text;
    },
    isAdminRolesEnabled() {
      return this.glFeatures.customRoles && this.glFeatures.customAdminRoles;
    },
    isRegularSelected() {
      return this.currentUserType === USER_TYPES.regular.value;
    },
    isAuditorSelected() {
      return this.currentUserType === USER_TYPES.auditor.value;
    },
    isAdminSelected() {
      return this.currentUserType === USER_TYPES.admin.value;
    },
  },
  USER_TYPES,
  ROLES_DOC_LINK: helpPagePath('user/permissions'),
  AUDITOR_USER_DOC_LINK: helpPagePath('administration/auditor_users'),
};
</script>

<template>
  <div>
    <label class="gl-mb-0">{{ s__('AdminUsers|User type') }}</label>
    <p class="gl-text-subtle">
      {{ s__('AdminUsers|Define user access to groups, projects, resources, and the Admin area.') }}
    </p>

    <gl-form-radio-group
      v-model="currentUserType"
      name="user[access_level]"
      class="gl-mb-5 gl-flex gl-flex-col gl-gap-3"
    >
      <gl-form-radio value="regular" :disabled="isCurrentUser" data-testid="user-type-regular">
        {{ $options.USER_TYPES.regular.text }}
        <template #help>{{ s__('AdminUsers|Access to their groups and projects.') }}</template>
      </gl-form-radio>
      <gl-form-radio
        v-if="licenseAllowsAuditorUser"
        value="auditor"
        :disabled="isCurrentUser"
        data-testid="user-type-auditor"
      >
        {{ $options.USER_TYPES.auditor.text }}
        <template #help>{{
          s__(
            'AdminUsers|Read-only access to all groups and projects. No access to the Admin area by default.',
          )
        }}</template>
      </gl-form-radio>
      <gl-form-radio value="admin" :disabled="isCurrentUser" data-testid="user-type-admin">
        {{ $options.USER_TYPES.admin.text }}
        <template #help>{{ adminHelpText }}</template>
      </gl-form-radio>
    </gl-form-radio-group>

    <gl-card class="gl-mb-7 gl-bg-transparent" body-class="gl-flex gl-flex-col gl-gap-4">
      <div>
        <label class="gl-mb-0">
          <gl-sprintf :message="s__('AdminUsers|Access summary for %{userType} user')">
            <template #userType>{{ selectedUserTypeName }}</template>
          </gl-sprintf>
        </label>
        <p v-if="isAdminRolesEnabled && !isAdminSelected" class="gl-mb-0 gl-text-subtle">
          {{ s__('AdminUsers|Review and set Admin area access with a custom admin role.') }}
        </p>
      </div>

      <summary-section v-if="isAdminRolesEnabled" icon="admin" :name="__('Admin area')">
        <admin-role-dropdown v-if="!isAdminSelected" :role-id="adminRoleId" class="gl-mt-1" />
      </summary-section>

      <summary-section icon="group" :name="__('Groups and projects')">
        <template v-if="isRegularSelected" #list>
          <li>
            <gl-sprintf :message="$options.i18n.regularRole">
              <template #link="{ content }">
                <gl-link :href="$options.ROLES_DOC_LINK" target="_blank">{{ content }}</gl-link>
              </template>
            </gl-sprintf>
          </li>
        </template>

        <template v-else-if="isAuditorSelected" #list>
          <li>{{ s__('AdminUsers|Read access to all groups and projects.') }}</li>
          <li>
            <gl-sprintf :message="$options.i18n.auditorRole">
              <template #link="{ content }">
                <gl-link :href="$options.AUDITOR_USER_DOC_LINK" target="_blank">
                  {{ content }}
                </gl-link>
              </template>
            </gl-sprintf>
          </li>
        </template>
      </summary-section>

      <summary-section icon="settings" :name="s__('AdminUsers|Groups and project settings')">
        <template v-if="isRegularSelected || isAuditorSelected" #list>
          <li>
            {{
              s__('AdminUsers|Requires at least Maintainer role in specific groups and projects.')
            }}
          </li>
        </template>
      </summary-section>
    </gl-card>
  </div>
</template>
