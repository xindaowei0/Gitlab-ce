<script>
import LoadingButton from '~/vue_shared/components/loading_button.vue';

export default {
  components: {
    LoadingButton
  },
  data() {
    return {
      loading: false,
      disabled: false,
      label: 'Uninstall'
    }
  }
}
</script>

<template>
<loading-button
  :loading="loading"
  :disabled="disabled"
  :label="label"
  @click="$emit('click')"
/>
</template>
