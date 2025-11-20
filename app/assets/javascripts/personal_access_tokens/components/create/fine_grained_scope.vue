<script>
import { GlTabs, GlTab, GlLink, GlSprintf, GlAlert } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { TYPENAME_USER } from '~/graphql_shared/constants';
import accessTokenPermissionsQuery from '../../graphql/access_token_permissions.query.graphql';
import BoundarySelector from './boundary_selector.vue';
import PermissionsSelector from './permissions_selector.vue';

export default {
  name: 'FineGrainedScope',
  components: {
    GlTabs,
    GlTab,
    GlLink,
    GlSprintf,
    GlAlert,
    BoundarySelector,
    PermissionsSelector,
  },
  data() {
    return {
      boundary: '',
      namespaces: [],
      accessTokenPermissions: [],
      selectedGroupAndProjectPermissions: [],
      selectedUserPermissions: [],
    };
  },
  computed: {
    groupAndProjectPermissions() {
      return this.accessTokenPermissions.filter(
        ({ boundaries }) => boundaries.includes('GROUP') || boundaries.includes('PROJECT'),
      );
    },
    userPermissions() {
      return this.accessTokenPermissions.filter(({ boundaries }) => boundaries.includes('USER'));
    },
    userId() {
      return convertToGraphQLId(TYPENAME_USER, gon.current_user_id);
    },
    selectedPermissions() {
      const permissions = [];

      if (this.selectedGroupAndProjectPermissions.length) {
        // TODO: Process the selected boundary and namespaces.
        permissions.push({
          namespace: 'gid://gitlab/Group/TODO',
          permissions: this.selectedGroupAndProjectPermissions,
        });
      }

      if (this.selectedUserPermissions.length) {
        permissions.push({
          namespace: this.userId,
          permissions: this.selectedUserPermissions,
        });
      }

      return permissions;
    },
    isLoadingAccessTokenPermissions() {
      return this.$apollo.queries.accessTokenPermissions.loading;
    },
  },
  apollo: {
    accessTokenPermissions: {
      query: accessTokenPermissionsQuery,
      error() {
        this.accessTokenPermissions = null;
      },
    },
  },
  watch: {
    selectedPermissions() {
      this.$emit('input', this.selectedPermissions);
    },
  },
  scopesHelpPagePath: helpPagePath('user/profile/personal_access_tokens', {
    anchor: 'personal-access-token-scopes',
  }),
};
</script>

<template>
  <div>
    <h2 class="gl-mb-2 gl-text-lg">{{ s__('AccessTokens|Define scope') }}</h2>
    <p class="gl-text-subtle">
      <gl-sprintf
        :message="
          s__(
            'AccessTokens|Scopes set the permissions granted to your token. Add only the minimum permissions needed for your token. %{linkStart}Learn more here%{linkEnd}.',
          )
        "
      >
        <template #link="{ content }">
          <gl-link :href="$options.scopesHelpPagePath">{{ content }}</gl-link>
        </template>
      </gl-sprintf>
    </p>

    <gl-alert v-if="!accessTokenPermissions" variant="danger" :dismissible="false">
      {{ s__('AccessTokens|Could not fetch access token permissions.') }}
    </gl-alert>

    <gl-tabs v-else>
      <gl-tab :title="s__('AccessTokens|Group and project')" class="gl-mt-4">
        <p class="gl-font-bold">{{ s__('AccessTokens|Group and project access') }}</p>

        <boundary-selector :boundary.sync="boundary" :namespaces.sync="namespaces" />

        <permissions-selector
          v-model="selectedGroupAndProjectPermissions"
          :resource-list-title="s__('AccessTokens|Group and project resources')"
          :resource-selection-title="s__('AccessTokens|Group and project permissions')"
          :resource-selection-description="
            s__(
              'AccessTokens|Grant permissions only to specific resources in your group or projects.',
            )
          "
          :permissions="groupAndProjectPermissions"
          :loading="isLoadingAccessTokenPermissions"
        />
      </gl-tab>

      <gl-tab :title="s__('AccessTokens|User')">
        <permissions-selector
          v-model="selectedUserPermissions"
          :resource-list-title="s__('AccessTokens|User resources')"
          :resource-selection-title="s__('AccessTokens|User permissions')"
          :resource-selection-description="
            s__('AccessTokens|Grant permissions to resources in your GitLab user account.')
          "
          :permissions="userPermissions"
          :loading="isLoadingAccessTokenPermissions"
        />
      </gl-tab>
    </gl-tabs>
  </div>
</template>
