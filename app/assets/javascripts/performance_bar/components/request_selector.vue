<script>
import { glEmojiTag } from '~/emoji';

export default {
  props: {
    currentRequest: {
      type: Object,
      required: true,
    },
    requests: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      currentRequestId: this.currentRequest.id,
    };
  },
  watch: {
    currentRequestId(newRequestId) {
      this.$emit('change-current-request', newRequestId);
    },
  },
  computed: {
    anyRequestsWithWarnings() {
      return this.requests.filter(request => request.hasWarnings).length;
    },
  },
  methods: {
    truncatedUrl(requestUrl) {
      const components = requestUrl.replace(/\/$/, '').split('/');
      let truncated = components[components.length - 1];

      if (truncated.match(/^\d+$/)) {
        truncated = `${components[components.length - 2]}/${truncated}`;
      }

      return truncated;
    },
    glEmojiTag: glEmojiTag,
  },
};
</script>
<template>
  <div id="peek-request-selector">
    <span v-if="anyRequestsWithWarnings" v-html="glEmojiTag('warning')" />
    <select v-model="currentRequestId">
      <option
        v-for="request in requests"
        :key="request.id"
        :value="request.id"
        class="qa-performance-bar-request"
      >
        <span v-if="request.hasWarnings" v-html="glEmojiTag('warning')" />
        {{ truncatedUrl(request.url) }}
      </option>
    </select>
  </div>
</template>
