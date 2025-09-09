<script>
import { GlAlert } from '@gitlab/ui';
import { alertVariantOptions } from '@gitlab/ui/src/utils/constants';

export default {
  name: 'StatusAlert',
  components: {
    GlAlert,
  },
  props: {
    title: {
      type: String,
      required: false,
      default: '',
    },
    messages: {
      type: Array,
      required: false,
      default: () => [],
    },
    scrollOnMessage: {
      type: Boolean,
      required: false,
      default: true,
    },
    alertClass: {
      type: String,
      required: false,
      default: 'gl-mb-5',
    },
    variant: {
      type: String,
      required: false,
      default: alertVariantOptions.danger,
      validator: (value) => Object.values(alertVariantOptions).includes(value),
    },
  },
  computed: {
    hasMessages() {
      return this.messages.length > 0 || this.$scopedSlots.default;
    },
  },
  watch: {
    messages: {
      handler() {
        // Watch for changes in messages and scroll into focus when messages are present
        if (this.scrollOnMessage && this.hasMessages) {
          this.scrollToAlert();
        }
      },
      immediate: true,
    },
  },
  methods: {
    scrollToAlert() {
      this.$nextTick(() => {
        this.$refs.alertRef?.$el?.scrollIntoView({
          behavior: 'smooth',
          block: 'center',
        });
      });
    },
  },
};
</script>

<template>
  <gl-alert
    v-if="hasMessages"
    ref="alertRef"
    :title="title"
    :class="alertClass"
    :variant="variant"
    @dismiss="$emit('dismiss')"
  >
    <slot>
      <span v-if="messages.length === 1">
        {{ messages[0] }}
      </span>
      <ul v-else class="!gl-mb-0 gl-pl-5">
        <li v-for="(message, index) in messages" :key="index">
          {{ message }}
        </li>
      </ul>
    </slot>
  </gl-alert>
</template>
