<script>
import { GlFormRadioGroup, GlFormRadio, GlFormGroup, GlCollapsibleListbox } from '@gitlab/ui';
import { s__ } from '~/locale';
import adminRolesQuery from '../graphql/queries/admin_roles.query.graphql';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';

export default {
  components: { GlFormRadioGroup, GlFormRadio, GlFormGroup, GlCollapsibleListbox },
  props: {
    accessLevel: {
      type: String,
      required: true,
    },
    roleId: {
      type: Number,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      currentAccessLevel: this.accessLevel,
      currentRoleId: this.roleId,
      adminRoles: [],
    };
  },
  computed: {
    adminHelpText() {
      // TODO: Add the "you can't remove this access" message.
      return s__(
        'AdminUsers|The user has unlimited access to all groups, projects, users, and features.',
      );
    },
  },
  apollo: {
    adminRoles: {
      query: adminRolesQuery,
      update(data) {
        return data.adminMemberRoles.nodes.map(({ id, name }) => ({
          value: getIdFromGraphQLId(id),
          text: name,
        }));
      },
    },
  },
};
</script>

<template>
  <div>
    <gl-form-radio-group v-model="currentAccessLevel" name="user[access_level]">
      <gl-form-radio value="regular">
        {{ s__('AdminUsers|Regular') }}
        <template #help>
          {{ s__('AdminUsers|Regular users have access to their groups and projects.') }}
        </template>
      </gl-form-radio>
      <gl-form-radio value="auditor">
        {{ s__('AdminUsers|Auditor') }}
        <template #help>
          {{ s__('AdminUsers|Auditors have read-only access to all groups, projects, and users.') }}
        </template>
      </gl-form-radio>
      <gl-form-radio value="admin">
        {{ s__('AdminUsers|Administrator') }}
        <template #help>{{ adminHelpText }}</template>
      </gl-form-radio>
    </gl-form-radio-group>

    ID: {{ currentRoleId }}

    <gl-form-group label="Admin access" label-for="admin-access">
      <gl-collapsible-listbox
        toggle-id="admin-access"
        name="user[admin_role_id]"
        class="gl-w-26"
        block
        v-model="currentRoleId"
        :loading="$apollo.queries.adminRoles.loading"
        :items="adminRoles"
      />
      <input name="user[admin_role_id]" :value="currentRoleId" type="hidden" />
    </gl-form-group>
  </div>
</template>
