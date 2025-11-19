<script>
import { GlTabs, GlTab, GlLink, GlSprintf } from '@gitlab/ui';
import xor from 'lodash/xor';
import { helpPagePath } from '~/helpers/help_page_helper';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { TYPENAME_USER } from '~/graphql_shared/constants';
import BoundarySelector from './boundary_selector.vue';
import PermissionsSelector from './permissions_selector.vue';
import sampleData from './sample_data.json';

export default {
  name: 'FineGrainedScope',
  components: {
    GlTabs,
    GlTab,
    GlLink,
    GlSprintf,
    BoundarySelector,
    PermissionsSelector,
  },
  data() {
    return {
      filter: '',
      namespaces: [],
      selectedPermissions: [],
    };
  },
  computed: {
    groupAndProjectPermissions() {
      return sampleData
        .filter(({ boundaries }) => boundaries.includes('GROUP') || boundaries.includes('PROJECT'))
        .map((permission) => ({ ...permission, namespace: 'gid://gitlab/Group/TODO' }));
    },
    userPermissions() {
      const userId = convertToGraphQLId(TYPENAME_USER, gon.current_user_id);
      return sampleData
        .filter(({ boundaries }) => boundaries.includes('USER'))
        .map((permission) => ({ ...permission, namespace: userId }));
    },
  },
  methods: {
    togglePermission(permission) {
      // xor() removes the permission if it's already in the array, and adds it in if it's not.
      this.selectedPermissions = xor(this.selectedPermissions, [permission]);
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

    <gl-tabs>
      <gl-tab :title="s__('AccessTokens|Group and project')" class="gl-mt-4">
        <p class="gl-font-bold">{{ s__('AccessTokens|Group and project access') }}</p>

        <boundary-selector :filter.sync="filter" :namespaces.sync="namespaces" />

        <permissions-selector
          :resource-title="s__('AccessTokens|Group and project resources')"
          :permission-title="s__('AccessTokens|Group and project permissions')"
          :permission-description="
            s__(
              'AccessTokens|Grant permissions only to specific resources in your group or projects.',
            )
          "
          :permissions="groupAndProjectPermissions"
          :selected-permissions="selectedPermissions"
          @change="togglePermission"
        />
      </gl-tab>

      <gl-tab :title="s__('AccessTokens|User')">
        <permissions-selector
          :resource-title="s__('AccessTokens|User resources')"
          :permission-title="s__('AccessTokens|User permissions')"
          :permission-description="
            s__('AccessTokens|Grant permissions to resources in your GitLab user account.')
          "
          :permissions="userPermissions"
          :selected-permissions="selectedPermissions"
          @change="togglePermission"
        />
      </gl-tab>
    </gl-tabs>
  </div>
</template>
