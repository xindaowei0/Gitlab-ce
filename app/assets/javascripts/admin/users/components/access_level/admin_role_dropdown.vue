<script>
import { GlCollapsibleListbox, GlAlert } from '@gitlab/ui';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import { visitUrl } from '~/lib/utils/url_utility';
import { __, s__ } from '~/locale';
import adminRolesQuery from '../../graphql/queries/admin_roles.query.graphql';

const NO_ACCESS_VALUE = 'NO_ACCESS';
const NO_ACCESS_TEXT = __('No access');

// This component is used inside a form in app/views/admin/users/_access.html.haml. It does not submit any data itself,
// it only sets up the input fields for the form.
export default {
  components: { GlCollapsibleListbox, GlAlert },
  inject: ['manageRolesPath'],
  props: {
    roleId: {
      type: Number,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      adminRoles: [],
      currentRoleId: this.roleId || NO_ACCESS_VALUE,
    };
  },
  apollo: {
    adminRoles: {
      query: adminRolesQuery,
      update(data) {
        return data.adminMemberRoles.nodes.map(({ id, name, ...rest }) => ({
          value: getIdFromGraphQLId(id),
          text: name,
          ...rest,
        }));
      },
      error() {
        this.adminRoles = null;
      },
    },
  },
  computed: {
    isLoadingAdminRoles() {
      return this.$apollo.queries.adminRoles.loading;
    },
    dropdownItems() {
      return [
        {
          text: NO_ACCESS_TEXT,
          options: [{ text: NO_ACCESS_TEXT, value: NO_ACCESS_VALUE, isNoAccess: true }],
          textSrOnly: true,
        },
        {
          text: s__('AdminUsers|Custom admin roles'),
          options: this.adminRoles,
        },
      ];
    },
    roleIdValue() {
      return this.currentRoleId === NO_ACCESS_VALUE ? '' : this.currentRoleId;
    },
  },
  methods: {
    goToManageRolesPage() {
      visitUrl(this.manageRolesPath);
    },
  },
};
</script>

<template>
  <gl-alert v-if="!adminRoles" :dismissible="false" variant="danger" class="gl-inline-block">
    {{ s__('AdminUsers|Could not load custom admin roles.') }}
  </gl-alert>

  <div v-else>
    <gl-collapsible-listbox
      v-model="currentRoleId"
      class="gl-w-26"
      block
      :loading="isLoadingAdminRoles"
      :toggle-text="isLoadingAdminRoles && __('Loading...')"
      :items="dropdownItems"
      :header-text="s__('AdminUsers|Change access')"
      :reset-button-label="s__('MemberRole|Manage roles')"
      :no-results-text="s__('AdminUsers|No roles found')"
      @reset="goToManageRolesPage"
    >
      <template #list-item="{ item }">
        <div class="gl-line-clamp-2" :class="{ 'gl-font-bold': !item.isNoAccess }">
          {{ item.text }}
        </div>
        <div v-if="item.description" class="gl-mt-2 gl-line-clamp-2 gl-text-sm gl-text-subtle">
          {{ item.description }}
        </div>
      </template>

      <template v-if="!adminRoles.length" #footer>
        <div class="gl-px-4 gl-pb-3 gl-text-sm gl-text-subtle">
          {{ s__('AdminUsers|Create admin role to populate this list.') }}
        </div>
      </template>
    </gl-collapsible-listbox>

    <input name="user[admin_role_id]" :value="roleIdValue" type="hidden" />
  </div>
</template>
