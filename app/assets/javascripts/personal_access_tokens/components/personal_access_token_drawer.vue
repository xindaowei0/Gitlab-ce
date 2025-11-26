<script>
import { GlDrawer, GlSprintf, GlButton, GlIcon, GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { isWithin2Weeks } from '~/vue_shared/access_tokens/utils';

export default {
  name: 'PersonalAccessTokenDrawer',
  components: {
    GlDrawer, 
    GlSprintf, 
    GlButton, 
    GlIcon, 
    GlAlert
  },
  props: {
    token: {
      type: Object,
      required: false,
      default: null
    },
  },
  computed: {
    isTokenGranular() {
      return this.token.granular;
    },
    isTokenActive() {
      return this.token.active;
    },
    isTokenRevoked() {
      return this.token.revoked;
    },
    isTokenExpired() {
      return !this.token.active && !this.token.revoked;
    },
    isTokenExpiringSoon() {
      if (this.token.expiresAt) {
        return this.token.active && isWithin2Weeks(this.token.expiresAt);
      }

      return false;
    },
    granularScopes() {
      if(this.isTokenGranular) {
        // todo: loop through multiple scopes?
        const permissions = this.token.scopes.at(0).permissions;

        return permissions.reduce((acc, { action, resource }) => {
          if (!acc[resource]) acc[resource] = [];
          acc[resource].push(action);
          return acc;
        }, {});
      }
      return {}
    }
  },
  methods: {
    
  },
  i18n: {
    title: s__(`AccessTokens|Details for '%{name}'`),
    name: s__('AccessTokens|Name'),
    description: s__('AccessTokens|Description'),
    noDescription: s__('AccessTokens|No description provided.'),
    expires: s__('AccessTokens|Expires'),
    lastUsed: s__('AccessTokens|Last used'),
    scope: s__('AccessTokens|Token scope'),
    type: s__('AccessTokens|Type'),
    legacyToken: s__('AccessTokens|Legacy token'),
    fineGrainedToken: s__('AccessTokens|Fine-grained token'),
    revoke: s__('AccessTokens|Revoke'),
    rotate: s__('AccessTokens|Rotate'),
    revoked: s__('AccessTokens|Revoked'),
    revokedDescription: s__('AccessTokens|This token was revoked.'),
    expired: s__('AccessTokens|Expired'),
    expiredDescription: s__('AccessTokens|This token has expired.'),
    expiringSoon: s__('AccessTokens|Expiring soon'),
    expiringSoonDescription: s__(
      'AccessTokens|This token expires soon. If still needed, generate a new token with the same settings.',
    ),
    groupAndProjectAccess: s__('AccessTokens|Group and project access'),
    groupAndProjectPermissions: s__('AccessTokens|Group and project permissions'),
    userPermissions: s__('AccessTokens|User permissions'),
    instancePermissions: s__('AccessTokens|Instance permissions'),
    created: s__('AccessTokens|Created')
  },
  getContentWrapperHeight,
  DRAWER_Z_INDEX,
};
</script>

<template>
  <gl-drawer
    :header-height="$options.getContentWrapperHeight()"
    :z-index="$options.DRAWER_Z_INDEX"
    :open="Boolean(token)"
    @close="$emit('close')"
  >
    <template #title>
      <h2 class="gl-heading-3 gl-mb-0">
        <gl-sprintf :message="$options.i18n.title">
          <template #name>{{ token.name }}</template>
        </gl-sprintf>
      </h2>
    </template>
    
    <template #header>
      <div v-if="isTokenActive" class="gl-mt-3 gl-flex gl-gap-3">
        <gl-button>
          {{ $options.i18n.rotate }}
        </gl-button>
        <gl-button variant="danger" category="secondary">
          {{ $options.i18n.revoke }}
        </gl-button>
      </div>

      <gl-alert v-if="isTokenRevoked" class="gl-mt-3" :dismissible="false">
        {{ $options.i18n.revokedDescription }}
      </gl-alert>
      <gl-alert v-if="isTokenExpired" class="gl-mt-3" :dismissible="false">
        {{ $options.i18n.expiredDescription }}
      </gl-alert>
      <gl-alert v-if="isTokenExpiringSoon" class="gl-mt-3" variant="warning" :dismissible="false">
        {{ $options.i18n.expiringSoonDescription }}
      </gl-alert>
    </template>

    <template>
      <dl>
        <dt class="gl-mb-2">{{ $options.i18n.name }}</dt>
        <dd class="gl-wrap-anywhere">{{ token.name }}</dd>

        <dt class="gl-mt-4 gl-mb-2">{{ $options.i18n.description }}</dt>
        <dd class="gl-wrap-anywhere" v-if="token.description">{{ token.description }}</dd>
        <dd v-else>{{ $options.i18n.noDescription }}</dd>

        <dt class="gl-mt-4 gl-mb-2">
          <gl-icon name="expire" class="gl-mr-2" />
          {{ $options.i18n.expires }}
          <!-- status badge --->
        </dt>
        <dd>{{ token.expiresAt }}</dd> <!-- format + add tooltip -->

        <dt class="gl-mt-4 gl-mb-2">
          <gl-icon name="hourglass" class="gl-mr-2" />
          {{ $options.i18n.lastUsed }}
        </dt>
        <dd>{{ token.lastUsedAt }}</dd>
      </dl>

      <hr class="gl-mx-5 gl-mt-0 !gl-py-0">

      <h3 class="gl-heading-4">{{ $options.i18n.scope }}</h3>

      <dl v-if="isTokenGranular">
        <dt class="gl-mb-2">{{ $options.i18n.groupAndProjectPermissions }}</dt>

        <div v-for="(actions, resource) in granularScopes" :key="resource" class="gl-mb-2">
          <dd class="gl-mb-2">
            <gl-icon name="check-sm" variant="success" class="gl-mr-2" />
            {{ actions.join(',') }}: {{ resource }}
          </dd>
        </div>
      </dl>
      <dl v-else>
        <dd v-for="scope in token.scopes" :key="scope" class="gl-mb-2">
          <gl-icon name="check-sm" variant="success" class="gl-mr-2" />
          {{ scope.value }}
        </dd>
        <!-- consider reducing scope badge --->
      </dl>

      <hr class="gl-mx-5 gl-mt-0 !gl-py-0">

      <dl>
        <dt class="gl-mb-2">{{ $options.i18n.type }}</dt>
        <dd v-if="isTokenGranular">{{ $options.i18n.fineGrainedToken }}</dd>
        <dd v-else>{{ $options.i18n.legacyToken }}</dd>

        <dt class="gl-mt-4 gl-mb-2">
          <gl-icon name="clock" class="gl-mr-2" /> 
          {{ $options.i18n.created }}
        </dt>
        <dd>{{ token.createdAt }}</dd>
      </dl>
    </template>
  </gl-drawer>
</template>
