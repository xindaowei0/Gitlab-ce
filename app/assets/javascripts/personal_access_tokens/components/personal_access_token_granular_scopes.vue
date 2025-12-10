<script>
import { GlIcon, GlLink } from '@gitlab/ui';
import { s__ } from '~/locale';
import ProjectAvatar from '~/vue_shared/components/project_avatar.vue';
import {
  ACCESS_PERSONAL_PROJECTS_ENUM,
  ACCESS_SELECTED_MEMBERSHIPS_ENUM,
  ACCESS_ALL_MEMBERSHIPS_ENUM,
  ACCESS_USER_ENUM,
  ACCESS_INSTANCE_ENUM,
} from '../constants';

export default {
  name: 'PersonalAccessTokenGranularScopes',
  components: { GlIcon, GlLink, ProjectAvatar },
  props: {
    scopes: {
      type: Array,
      required: true,
    },
  },
  computed: {
    access() {
      // backend returns an array of scopes, but all relevant data is stored in the 1st element
      return this.scopes.at(0)?.access || '';
    },
    groupAccessDescription() {
      if (this.access === ACCESS_PERSONAL_PROJECTS_ENUM) {
        return this.$options.i18n.personalProjects;
      }
      if (this.access === ACCESS_SELECTED_MEMBERSHIPS_ENUM) {
        return this.$options.i18n.selectedMemberships;
      }
      if (this.access === ACCESS_ALL_MEMBERSHIPS_ENUM) {
        return this.$options.i18n.allMemberships;
      }

      return '';
    },
    isScopedOnGroup() {
      return [
        ACCESS_PERSONAL_PROJECTS_ENUM,
        ACCESS_SELECTED_MEMBERSHIPS_ENUM,
        ACCESS_ALL_MEMBERSHIPS_ENUM,
      ].includes(this.access);
    },
    permissionsText() {
      if (this.isScopedOnGroup) {
        return this.$options.i18n.groupPermissions;
      }
      if (this.access === ACCESS_USER_ENUM) {
        return this.$options.i18n.userPermissions;
      }
      if (this.access === ACCESS_INSTANCE_ENUM) {
        return this.$options.i18n.instancePermissions;
      }

      return '';
    },
    groupedPermissions() {
      const permissions = this.scopes.at(0)?.permissions || [];
      const grouped = {};

      permissions.forEach((permission) => {
        if (!grouped[permission.resource]) {
          grouped[permission.resource] = [];
        }
        grouped[permission.resource].push(permission.action);
      });

      return grouped;
    },
  },
  methods: {
    formatActions(actions) {
      return actions.join(', ');
    },
    formatResource(resource) {
      return resource.split('_').join(' ');
    },
  },
  i18n: {
    scope: s__('AccessTokens|Token scope'),
    groupAccess: s__('AccessTokens|Group and project access'),
    personalProjects: s__('AccessTokens|Only personal projects'),
    allMemberships: s__("AccessTokens|All groups and projects that I'm a member of"),
    selectedMemberships: s__("AccessTokens|Only specific group and projects that I'm a member of"),
    groupPermissions: s__('AccessTokens|Group and project permissions'),
    userPermissions: s__('AccessTokens|User permissions'),
    instancePermissions: s__('AccessTokens|Instance permissions'),
  },
};
</script>

<template>
  <div>
    <div class="gl-heading-4 gl-mb-2 gl-font-bold">{{ $options.i18n.scope }}</div>

    <div v-if="isScopedOnGroup">
      <div class="gl-font-bold">{{ $options.i18n.groupAccess }}</div>
      <div class="gl-mt-2 gl-text-subtle">{{ groupAccessDescription }}</div>

      <div v-for="(scope, index) in scopes" :key="index" class="gl-mt-4">
        <div v-if="scope.namespace" class="gl-inline-flex gl-items-center">
          <gl-icon name="group" class="gl-mr-3 gl-shrink-0" />
          <project-avatar
            :alt="scope.namespace.name"
            :project-id="scope.namespace.id"
            :project-name="scope.namespace.fullName"
            :project-avatar-url="scope.namespace.avatarUrl"
            class="gl-mr-3"
            :size="24"
          />
          <gl-link :href="scope.namespace.webUrl">
            {{ scope.namespace.fullName }}
          </gl-link>
        </div>
      </div>
    </div>

    <div class="gl-mt-4 gl-font-bold">{{ permissionsText }}</div>

    <div v-for="(actions, resource) in groupedPermissions" :key="resource">
      <div class="gl-mt-2">
        <gl-icon name="check-sm" variant="success" class="gl-mr-2" />
        <span class="gl-capitalize">
          {{ formatActions(actions) }}: {{ formatResource(resource) }}
        </span>
      </div>
    </div>
  </div>
</template>
