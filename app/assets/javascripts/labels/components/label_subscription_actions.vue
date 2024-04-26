<script>
import {
  GlButton,
  GlDisclosureDropdownItem,
  GlDisclosureDropdown,
  GlTooltipDirective,
} from '@gitlab/ui';
import { __ } from '~/locale';
import { createAlert } from '~/alert';
import axios from '~/lib/utils/axios_utils';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import {
  LABEL_SUBSCRIPTION_GROUP_LEVEL,
  LABEL_SUBSCRIPTION_PROJECT_LEVEL,
  LABEL_SUBSCRIPTION_UNSUBSCRIBED,
  LABEL_TYPE_PROJECT,
} from '../constants';

export default {
  components: {
    GlButton,
    GlDisclosureDropdownItem,
    GlDisclosureDropdown,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    labelType: {
      type: String,
      required: true,
    },
    initialStatus: {
      type: String,
      required: true,
    },
    canSubscribeInDifferentLevels: {
      type: Boolean,
      required: true,
    },
    toggleSubscriptionProjectLabelPath: {
      type: String,
      required: false,
      default: '',
    },
    toggleSubscriptionGroupLabelPath: {
      type: String,
      required: false,
      default: '',
    },
  },
  data() {
    return {
      status: this.initialStatus,
      processing: false,
    };
  },
  computed: {
    subscribed() {
      return this.status !== LABEL_SUBSCRIPTION_UNSUBSCRIBED;
    },
    buttonText() {
      return this.subscribed ? this.$options.i18n.unsubscribe : this.$options.i18n.subscribe;
    },
    buttonTitle() {
      if (this.subscribed) {
        return this.unsubscribeTitle;
      }
      return this.subscribeTitle;
    },
    unsubscribeTitle() {
      if (this.subscribedAtGroupLevel) {
        return this.$options.i18n.unsubscribeAtGroupLvl;
      }
      return this.$options.i18n.unsubscribeAtProjectLvl;
    },
    subscribeTitle() {
      if (this.labelType === LABEL_TYPE_PROJECT) {
        return this.$options.i18n.subscribeAtProjectLvl;
      }
      return this.$options.i18n.subscribeAtGroupLvl;
    },
    subscribedAtGroupLevel() {
      return this.status === LABEL_SUBSCRIPTION_GROUP_LEVEL;
    },
    subscribeToProjectItem() {
      return {
        text: this.$options.i18n.subscribeAtProjectLvl,
        extraAttrs: {
          'data-testid': 'subscribe-at-project-lvl-btn',
        },
        action: () => this.requestToggleSubscription(LABEL_SUBSCRIPTION_PROJECT_LEVEL),
      };
    },
    subscribeToGroupItem() {
      return {
        text: this.$options.i18n.subscribeAtGroupLvl,
        extraAttrs: {
          'data-testid': 'subscribe-at-group-lvl-btn',
        },
        action: () => this.requestToggleSubscription(LABEL_SUBSCRIPTION_GROUP_LEVEL),
      };
    },
  },
  methods: {
    toggleUrl(subscriptionType) {
      return subscriptionType === LABEL_SUBSCRIPTION_PROJECT_LEVEL
        ? this.toggleSubscriptionProjectLabelPath
        : this.toggleSubscriptionGroupLabelPath;
    },
    requestToggleSubscription(subscriptionType) {
      this.processing = true;
      axios
        .post(this.toggleUrl(subscriptionType))
        .then(() => {
          if (this.subscribed) {
            this.status = LABEL_SUBSCRIPTION_UNSUBSCRIBED;
          } else {
            this.status = subscriptionType;
          }
        })
        .catch((error) => {
          Sentry.captureException(error);
          createAlert({
            message: this.subscribed
              ? this.$options.i18n.unsubscribeError
              : this.$options.i18n.subscribeError,
          });
        })
        .finally(() => {
          this.processing = false;
        });
    },
    onButtonClick() {
      if (this.subscribed) {
        this.requestToggleSubscription(this.status);
      } else if (this.labelType === 'project') {
        this.requestToggleSubscription(LABEL_SUBSCRIPTION_PROJECT_LEVEL);
      } else {
        this.requestToggleSubscription(LABEL_SUBSCRIPTION_GROUP_LEVEL);
      }
    },
  },
  i18n: {
    subscribe: __('Subscribe'),
    unsubscribe: __('Unsubscribe'),
    subscribeAtProjectLvl: __('Subscribe at project level'),
    subscribeAtGroupLvl: __('Subscribe at group level'),
    unsubscribeAtProjectLvl: __('Unsubscribe at project level'),
    unsubscribeAtGroupLvl: __('Unsubscribe at group level'),
    subscribeError: __('There was an error when subscribing to this label.'),
    unsubscribeError: __('There was an error when unsubscribing from this label.'),
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    v-if="!subscribed && canSubscribeInDifferentLevels"
    data-testid="subscribe-dropdown"
    category="secondary"
    size="small"
    :toggle-text="$options.i18n.subscribe"
    :disabled="processing"
    :loading="processing"
    class="gl-w-full"
    toggle-class="gl-w-full"
  >
    <gl-disclosure-dropdown-item :item="subscribeToProjectItem" />
    <gl-disclosure-dropdown-item :item="subscribeToGroupItem" />
  </gl-disclosure-dropdown>
  <gl-button
    v-else
    v-gl-tooltip.hover
    class="gl-w-full"
    size="small"
    category="secondary"
    :aria-label="buttonTitle"
    :title="buttonTitle"
    :disabled="processing"
    :loading="processing"
    @click="onButtonClick"
  >
    {{ buttonText }}
  </gl-button>
</template>
