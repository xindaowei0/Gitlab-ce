<script>
import { GlBadge, GlPopover, GlLink } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import AccessorUtilities from '~/lib/utils/accessor';
import { parseBoolean } from '~/lib/utils/common_utils';

import { STORAGE_KEY } from '../constants';

export default {
  name: 'WorkItemFeedback',
  components: {
    GlBadge,
    GlPopover,
    GlLink,
  },
  inject: ['feedbackIssue', 'feedbackIssueText', 'title', 'content'],
  data() {
    return {
      showPopover: false,
    };
  },
  mounted() {
    if (!AccessorUtilities.canUseLocalStorage()) {
      return;
    }

    const hasPreviouslyClosedPopup = parseBoolean(localStorage.getItem(STORAGE_KEY));

    if (!hasPreviouslyClosedPopup) {
      this.showPopover = true;
    }
  },
  methods: {
    handleCloseButtonClick() {
      this.showPopover = false;

      if (AccessorUtilities.canUseLocalStorage()) {
        localStorage.setItem(STORAGE_KEY, true.toString());
      }
    },
  },
  badgeId: uniqueId(),
};
</script>

<template>
  <div class="gl-flex gl-content-center">
    <gl-badge :id="$options.badgeId" variant="info" icon="information-o" href="#">{{
      title
    }}</gl-badge>
    <gl-popover
      :target="$options.badgeId"
      :show="showPopover"
      triggers="focus click manual"
      placement="bottom"
      show-close-button
      @close-button-clicked="handleCloseButtonClick"
    >
      {{ content }}
      <gl-link target="_blank" :href="feedbackIssue">{{ feedbackIssueText }}</gl-link
      >.
    </gl-popover>
  </div>
</template>
