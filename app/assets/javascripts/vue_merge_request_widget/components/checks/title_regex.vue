<script>
import { s__ } from '~/locale';
import ActionButtons from '../action_buttons.vue';
import MergeChecksMessage from './message.vue';

export default {
  name: 'MergeChecksTitleRegex',
  components: {
    MergeChecksMessage,
    ActionButtons,
  },
  props: {
    check: {
      type: Object,
      required: true,
    },
  },
  computed: {
    tertiaryActionsButtons() {
      const { pathname, search, hash } = document.location;

      return [
        {
          text: s__('mrWidget|Edit merge request'),
          category: 'default',
          href: `${pathname}/edit${search}${hash}`,
        },
      ];
    },
  },
};
</script>

<template>
  <merge-checks-message :check="check">
    <template #failed>
      <action-buttons :tertiary-buttons="tertiaryActionsButtons" />
    </template>
  </merge-checks-message>
</template>
