<script>
import { GlDisclosureDropdown, GlBadge, GlSprintf } from '@gitlab/ui';
import { mapActions } from 'pinia';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { __, s__, sprintf } from '~/locale';
import ConfirmActionModal from '~/vue_shared/components/confirm_action_modal.vue';
import { useAccessTokens } from '~/vue_shared/access_tokens/stores/access_tokens';
import TokensTable from './tokens_table.vue';
import DetailsDrawer from './details_drawer.vue';

export default {
  name: 'PersonalAccessTokensCrud',
  components: {
    CrudComponent,
    GlDisclosureDropdown,
    GlBadge,
    TokensTable,
    DetailsDrawer,
    ConfirmActionModal,
    GlSprintf,
  },
  inject: ['accessTokenNew'],
  props: {
    tokens: {
      type: Array,
      required: true,
    },
    loading: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      selectedToken: null,
      tokenToRotate: null,
      tokenToRevoke: null,
    };
  },
  computed: {
    newTokenDropdownItems() {
      return [
        {
          text: s__('AccessTokens|Fine-grained token'),
          href: this.accessTokenNew,
          description: s__(
            'AccessTokens|Limit scope to specific groups and projects and fine-grained permissions to resources.',
          ),
          badge: __('Beta'),
        },
        {
          text: s__('AccessTokens|Broad-access token'),
          href: this.accessTokenNew,
          description: s__(
            'AccessTokens|Scoped to all groups and projects with broad permissions to resources.',
          ),
        },
      ];
    },
    rotateTokenModalTitle() {
      return sprintf(s__("AccessTokens|Rotate the token '%{tokenName}'?"), {
        tokenName: this.tokenToRotate.name,
      });
    },
    revokeTokenModalTitle() {
      return sprintf(s__("AccessTokens|Revoke the token '%{tokenName}'?"), {
        tokenName: this.tokenToRevoke.name,
      });
    },
  },
  methods: {
    ...mapActions(useAccessTokens, ['rotateToken', 'revokeToken']),
    async rotateAccessToken() {
      await this.rotateToken(this.tokenToRotate.id);
      // Close the token details drawer if it was open. The token doesn't update automatically after the rotation, so
      // the user needs to re-open the drawer to see the updated details.
      this.selectedToken = null;
    },
    async revokeAccessToken() {
      await this.revokeToken(this.tokenToRevoke.id);
      // Close the token details drawer if it was open. The token doesn't update automatically after the revoke, so the
      // user needs to re-open the drawer to see the updated details.
      this.selectedToken = null;
    },
  },
};
</script>

<template>
  <crud-component :title="s__('AccessTokens|Personal access tokens')">
    <template #actions>
      <gl-disclosure-dropdown
        :items="newTokenDropdownItems"
        :toggle-text="s__('AccessTokens|Generate token')"
        placement="bottom-end"
        fluid-width
      >
        <template #list-item="{ item }">
          <div class="gl-mx-3 gl-w-34">
            <div class="gl-font-bold">
              {{ item.text }}
              <gl-badge v-if="item.badge" class="gl-ml-2" variant="info">
                {{ item.badge }}
              </gl-badge>
            </div>
            <div class="gl-mt-2 gl-text-subtle">{{ item.description }}</div>
          </div>
        </template>
      </gl-disclosure-dropdown>
    </template>

    <tokens-table
      :tokens="tokens"
      :loading="loading"
      @select="selectedToken = $event"
      @rotate="tokenToRotate = $event"
      @revoke="tokenToRevoke = $event"
    />
    <details-drawer
      :token="selectedToken"
      @rotate="tokenToRotate = $event"
      @revoke="tokenToRevoke = $event"
      @close="selectedToken = null"
    />

    <confirm-action-modal
      v-if="tokenToRotate"
      modal-id="rotate-token-confirm-modal"
      :title="rotateTokenModalTitle"
      :action-fn="rotateAccessToken"
      :action-text="s__('AccessTokens|Rotate')"
      @close="tokenToRotate = null"
    >
      <gl-sprintf
        :message="
          s__(
            'AccessTokens|Are you sure you want to rotate the token %{tokenName}? This action cannot be undone. Any tools that rely on this access token will stop working.',
          )
        "
      >
        <template #tokenName>
          <code>{{ tokenToRotate.name }}</code>
        </template>
      </gl-sprintf>
    </confirm-action-modal>

    <confirm-action-modal
      v-if="tokenToRevoke"
      modal-id="revoke-token-confirm-modal"
      :title="revokeTokenModalTitle"
      :action-fn="revokeAccessToken"
      :action-text="s__('AccessTokens|Revoke')"
      @close="tokenToRevoke = null"
    >
      <gl-sprintf
        :message="
          s__(
            'AccessTokens|Are you sure you want to revoke the token %{tokenName}? This action cannot be undone. Any tools that rely on this access token will stop working.',
          )
        "
      >
        <template #tokenName>
          <code>{{ tokenToRevoke.name }}</code>
        </template>
      </gl-sprintf>
    </confirm-action-modal>
  </crud-component>
</template>
