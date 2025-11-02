<script>
import { GlDrawer, GlSprintf, GlButton, GlIcon, GlAlert } from '@gitlab/ui';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { localeDateFormat, newDate } from '~/lib/utils/datetime_utility';
import { isWithin15Days } from '../../utils';
import DateWithTooltip from './date_with_tooltip.vue';

export default {
  components: { GlDrawer, GlSprintf, GlButton, GlIcon, GlAlert, DateWithTooltip },
  props: {
    token: {
      type: Object,
      required: false,
      default: null,
    },
  },
  computed: {
    createdDateString() {
      return localeDateFormat.asDateTimeFull.format(newDate(this.token.createdAt));
    },
    isExpiringSoon() {
      return isWithin15Days(this.token.expiresAt);
    },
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
    <template v-if="token" #title>
      <h4 class="gl-mt-0 gl-line-clamp-1">
        <gl-sprintf :message="s__('AccessTokens|Details for %{name}')">
          <template #name>{{ token.name }}</template>
        </gl-sprintf>
      </h4>
    </template>

    <template v-if="token" #header>
      <gl-button @click="$emit('rotate', token)">
        {{ s__('AccessTokens|Rotate') }}
      </gl-button>
      <gl-button variant="danger" category="secondary" @click="$emit('revoke', token)">
        {{ __('Revoke') }}
      </gl-button>

      <gl-alert v-if="token.revoked" class="gl-mt-3" :dismissible="false">
        {{ s__('AccessTokens|This token was revoked.') }}
      </gl-alert>
      <gl-alert v-else-if="!token.active" class="gl-mt-3" :dismissible="false">
        {{ s__('AccessTokens|This token has expired.') }}
      </gl-alert>
      <gl-alert v-else-if="isExpiringSoon" class="gl-mt-3" variant="warning" :dismissible="false">{{
        s__(
          'AccessTokens|This token expires soon. If still needed, generate a new token with the same settings.',
        )
      }}</gl-alert>
    </template>

    <dl v-if="token" class="[&>dd]:gl-mb-4 [&>dt]:gl-mb-2">
      <dt>{{ __('Name') }}</dt>
      <dd class="gl-wrap-anywhere">{{ token.name }}</dd>

      <dt>{{ __('Description') }}</dt>
      <dd class="gl-wrap-anywhere">{{ token.description }}</dd>

      <dt><gl-icon name="expire" /> {{ __('Expires') }}</dt>
      <dd><date-with-tooltip :timestamp="token.expiresAt" :token="token" /></dd>

      <dt><gl-icon name="hourglass" /> {{ __('Last used') }}</dt>
      <dd><date-with-tooltip :timestamp="token.lastUsedAt" /></dd>

      <dt>{{ s__('AccessTokens|IP Usage') }}</dt>
      <dd v-if="token.lastUsedIps.length">
        <div v-for="ip in token.lastUsedIps" :key="ip">{{ ip }}</div>
      </dd>
      <dd v-else>{{ __('None') }}</dd>

      <dt>{{ s__('AccessTokens|Token scope') }}</dt>
      <dd>
        <div v-for="scope in token.scopes" :key="scope" class="gl-mb-2">
          <gl-icon name="check-sm" variant="success" class="gl-mr-2" /> {{ scope }}
        </div>
      </dd>

      <hr class="gl-border-neutral-100" />

      <dt>{{ __('Type') }}</dt>
      <dd>{{ s__('AccessTokens|Legacy token') }}</dd>

      <dt><gl-icon name="clock" /> {{ __('Created') }}</dt>
      <dd>{{ createdDateString }}</dd>
    </dl>
  </gl-drawer>
</template>
