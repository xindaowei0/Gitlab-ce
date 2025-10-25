<script>
import {
  GlTable,
  GlLoadingIcon,
  GlIcon,
  GlBadge,
  GlDisclosureDropdown,
  GlTooltipDirective,
  GlSprintf,
} from '@gitlab/ui';
import { __ } from '~/locale';
import { localeDateFormat } from '~/lib/utils/datetime/locale_dateformat';
import { fifteenDaysFromNow } from '~/vue_shared/access_tokens/utils';

const TABLE_FIELDS = [
  {
    key: 'name',
    label: __('Name'),
    tdClass: 'sm:gl-w-1/2',
  },
  {
    key: 'description',
    label: __('Description'),
    tdClass: 'sm:gl-w-1/2',
  },
  {
    key: 'status',
    label: __('Status'),
    tdClass: 'sm:gl-w-0',
  },
  {
    key: 'actions',
    label: __('Actions'),
    tdClass: 'gl-text-right',
  },
];

export default {
  components: { GlTable, GlLoadingIcon, GlIcon, GlBadge, GlDisclosureDropdown, GlSprintf },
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
    getDate(date) {
      return date ? localeDateFormat.asDate.format(date) : __('Never');
    },
    getDateTime(date) {
      return date ? localeDateFormat.asDateTimeFull.format(date) : null;
    },
    isTokenExpiring(token) {
      return token.expiresAt < fifteenDaysFromNow();
    },
    getTokenActionItems() {
      return [
        {
          text: __('View details'),
        },
        {
          text: __('Rotate'),
        },
        {
          text: __('Revoke'),
          variant: 'danger',
        },
      ];
    },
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
    :empty-text="s__('AccessTokens|No access tokens')"
  >
    <template #table-busy>
      <gl-loading-icon size="md" />
    </template>

    <template #cell(name)="{ value }">
      <span class="gl-line-clamp-3 gl-wrap-anywhere">{{ value }}</span>
    </template>

    <template #cell(description)="{ value }">
      <span class="gl-line-clamp-3 gl-wrap-anywhere">{{ value }}</span>
    </template>

    <template #cell(status)="{ item }">
      <div
        class="gl-flex gl-flex-wrap gl-items-center gl-justify-end gl-gap-3 sm:gl-flex-nowrap sm:gl-justify-start sm:gl-whitespace-nowrap"
      >
        <span v-gl-tooltip.d0="getDateTime(item.expiresAt)" class="gl-whitespace-nowrap">
          <gl-icon name="expire" class="gl-mr-2" />
          <gl-sprintf :message="s__('AccessTokens|Expires: %{date}')">
            <template #date>{{ getDate(item.expiresAt) }}</template>
          </gl-sprintf>
        </span>
        <gl-badge v-if="item.revoked" icon="remove" variant="danger">
          {{ __('Revoked') }}
        </gl-badge>
        <gl-badge v-else-if="!item.active" icon="time-out">
          {{ __('Expired') }}
        </gl-badge>
        <gl-badge v-else-if="isTokenExpiring(item)" icon="expire" variant="warning">
          {{ __('Expiring soon') }}
        </gl-badge>
      </div>

      <div v-gl-tooltip.d0="getDateTime(item.lastUsedAt)" class="gl-mt-4 gl-whitespace-nowrap">
        <gl-icon name="hourglass" />
        <gl-sprintf :message="s__('AccessTokens|Last used: %{date}')">
          <template #date>{{ getDate(item.lastUsedAt) }}</template>
        </gl-sprintf>
      </div>
    </template>

    <template #cell(actions)="{ item }">
      <gl-disclosure-dropdown
        category="tertiary"
        icon="ellipsis_v"
        no-caret
        :items="getTokenActionItems(item)"
      />
    </template>
  </gl-table>
</template>
