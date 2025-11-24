<script>
import {
  GlTable,
  GlLoadingIcon,
  GlIcon,
  GlDisclosureDropdown,
  GlTooltipDirective,
  GlSprintf,
  GlButton,
} from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { localeDateFormat } from '~/lib/utils/datetime_utility';
import { TABLE_FIELDS } from '../constants';
import PersonalAccessTokenStatusBadge from './personal_access_token_status_badge.vue';

export default {
  name: 'PersonalAccessTokensTable',
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  components: {
    GlLoadingIcon,
    GlTable,
    GlIcon,
    GlDisclosureDropdown,
    GlSprintf,
    GlButton,
    PersonalAccessTokenStatusBadge,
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
  methods: {
    getTokenActionItems(token) {
      return [
        {
          text: this.$options.i18n.viewDetails,
          action: () => this.$emit('select', token),
        },
        {
          text: this.$options.i18n.rotate,
          action: () => this.$emit('rotate', token),
        },
        {
          text: this.$options.i18n.revoke,
          variant: 'danger',
          action: () => this.$emit('revoke', token),
        },
      ];
    },
    selectTargetToken(token) {
      this.$emit('select', token);
    },
    expiryDate(token) {
      if (token.expiresAt) {
        return localeDateFormat.asDate.format(new Date(token.expiresAt));
      }

      return this.$options.i18n.emptyDateField;
    },
    expiryTimestamp(token) {
      if (token.expiresAt) {
        return localeDateFormat.asDateTimeFull.format(new Date(token.expiresAt));
      }

      return this.$options.i18n.emptyDateField;
    },
    lastUsedDate(token) {
      if (token.lastUsedAt) {
        return localeDateFormat.asDate.format(new Date(token.lastUsedAt));
      }

      return this.$options.i18n.emptyDateField;
    },
    lastUsedTimestamp(token) {
      if (token.lastUsedAt) {
        return localeDateFormat.asDateTimeFull.format(new Date(token.lastUsedAt));
      }

      return this.$options.i18n.emptyDateField;
    },
  },
  i18n: {
    noAccessTokens: s__('AccessTokens|No access tokens'),
    noDescription: s__('AccessTokens|No description provided.'),
    expires: s__('AccessTokens|Expires: %{date}'),
    lastUsed: s__('AccessTokens|Last used: %{date}'),
    actions: __('Actions'),
    viewDetails: s__('AccessTokens|View details'),
    rotate: s__('AccessTokens|Rotate'),
    revoke: s__('AccessTokens|Revoke'),
    emptyDateField: __('Never'),
  },
  TABLE_FIELDS,
};
</script>

<template>
  <gl-table
    :items="tokens"
    :fields="$options.TABLE_FIELDS"
    :busy="loading"
    stacked="md"
    show-empty
    :empty-text="$options.i18n.noAccessTokens"
  >
    <template #table-busy>
      <gl-loading-icon size="md" />
    </template>

    <template #cell(name)="{ item, value }">
      <gl-button variant="link" @click="selectTargetToken(item)">
        {{ value }}
      </gl-button>
    </template>

    <template #cell(description)="{ value }">
      <span v-if="value">{{ value }}</span>
      <span v-else class="gl-text-subtle">
        {{ $options.i18n.noDescription }}
      </span>
    </template>

    <template #cell(status)="{ item }">
      <div
        class="gl-flex gl-flex-wrap gl-items-center gl-justify-end gl-gap-3 @md/panel:gl-justify-start"
      >
        <div v-gl-tooltip.d0="expiryTimestamp(item)">
          <gl-icon name="expire" class="gl-mr-2" />
          <gl-sprintf :message="$options.i18n.expires">
            <template #date>{{ expiryDate(item) }}</template>
          </gl-sprintf>
        </div>

        <personal-access-token-status-badge :token="item" />
      </div>
      <div class="gl-mt-3 gl-flex gl-justify-end lg:gl-justify-start">
        <div v-gl-tooltip.d0="lastUsedTimestamp(item)">
          <gl-icon name="hourglass" class="gl-mr-2" />
          <gl-sprintf :message="$options.i18n.lastUsed">
            <template #date>{{ lastUsedDate(item) }}</template>
          </gl-sprintf>
        </div>
      </div>
    </template>

    <template #cell(actions)="{ item }">
      <gl-disclosure-dropdown
        v-if="item.active"
        :items="getTokenActionItems(item)"
        category="tertiary"
        icon="ellipsis_v"
        no-caret
        placement="bottom-end"
        :toggle-text="$options.i18n.actions"
        text-sr-only
      />
    </template>
  </gl-table>
</template>
