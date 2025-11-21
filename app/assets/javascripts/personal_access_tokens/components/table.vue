<script>
import {
  GlTable,
  GlLoadingIcon,
  GlDisclosureDropdown,
  GlTooltipDirective,
  GlSprintf,
  GlButton,
} from '@gitlab/ui';
import { __, s__ } from '~/locale';
import StatusBadge from './status_badge.vue';
import { TABLE_FIELDS } from '../constants.js';

export default {
  name: 'PersonalAccessTokensTable',
  components: {
    GlTable,
    GlLoadingIcon,
    GlDisclosureDropdown,
    GlSprintf,
    StatusBadge,
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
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
  },
  i18n: {
    noAccessTokens: s__('AccessTokens|No access tokens'),
    noDescription: s__('AccessTokens|No description provided.'),
    expiryDate: s__('AccessTokens|Expires: %{date}'),
    lastUsedDate: s__('AccessTokens|Last used: %{date}'),
    actions: __('Actions'),
    viewDetails: s__('AccessTokens|View details'),
    rotate: s__('AccessTokens|Rotate'),
    revoke: s__('AccessTokens|Revoke')
  },
  TABLE_FIELDS,
};
</script>

<template>
  <gl-table
    :items="tokens"
    :fields="$options.TABLE_FIELDS"
    :busy="loading"
    stacked="sm"
    show-empty
    :empty-text="$options.i18n.noAccessTokens"
  >
    <template #table-busy>
      <gl-loading-icon size="md" />
    </template>

    <template #cell(name)="{ item, value }">
      <gl-button
        button-text-classes="gl-line-clamp-2 !gl-whitespace-normal gl-wrap-anywhere gl-text-left"
        variant="link"
        @click="$emit('select', item)"
      >
        {{ value }}
      </gl-button>
    </template>

    <template #cell(description)="{ value }">
      <span v-if="value" class="gl-line-clamp-2 gl-wrap-anywhere">{{ value }}</span>
      <span v-else class="gl-text-subtle">
        {{ $options.i18n.noDescription }}
      </span>
    </template>

    <template #cell(status)="{ item }">
      <!-- <token-status
        #default="{ date }"
        :timestamp="item.expiresAt"
        :token="item"
        icon="expire"
        class="gl-flex-wrap gl-justify-end sm:gl-flex-nowrap sm:gl-justify-start"
      > -->
        <gl-sprintf :message="$options.i18n.expiryDate">
          <template #date>{{ date }}</template>
        </gl-sprintf>
      <!-- </token-status> -->

      <!-- <token-status
        #default="{ date }"
        :timestamp="item.lastUsedAt"
        icon="hourglass"
        class="gl-mt-3 gl-justify-end sm:gl-justify-start"
      >
        <gl-sprintf :message="$options.i18n.lastUsedDate">
          <template #date>{{ date }}</template>
        </gl-sprintf>
      </token-status> -->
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
