<script>
import { GlDisclosureDropdown, GlBadge } from '@gitlab/ui';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { __ } from '~/locale';
import { isValidURL } from '~/lib/utils/url_utility';
import TokensTable from './tokens_table.vue';

export default {
  components: {
    CrudComponent,
    GlDisclosureDropdown,
    GlBadge,
    TokensTable,
  },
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
  computed: {
    newTokenDropdownItems() {
      const isAccessTokenNewValidUrl = isValidURL(this.accessTokenNew);
      const href = isAccessTokenNewValidUrl ? this.accessTokenNew : null;
      const to = isAccessTokenNewValidUrl ? null : this.accessTokenNew;

      return [
        {
          text: __('Fine-grained token'),
          href,
          to,
          description: __(
            'Limit scope to specific groups and projects and fine-grained permissions to resources.',
          ),
          badge: __('Beta'),
        },
        {
          text: __('Broad-access token'),
          href,
          to,
          description: __('Scoped to all groups and projects with broad permissions to resources.'),
        },
      ];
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

    <tokens-table :tokens="tokens" :loading="loading" />
  </crud-component>
</template>
