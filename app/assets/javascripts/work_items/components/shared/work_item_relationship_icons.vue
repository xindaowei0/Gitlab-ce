<script>
import { GlIcon } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { n__, sprintf } from '~/locale';
import { LINKED_CATEGORIES_MAP, sprintfWorkItem } from '../../constants';

export default {
  icons: {
    blockedIcon: {
      icon: 'entity-blocked',
      id: uniqueId('relationship-blocked-icon-'),
    },
    blockingIcon: {
      icon: 'entity-blocking',
      id: uniqueId('relationship-blocking-icon-'),
    },
  },
  components: {
    GlIcon,
  },
  props: {
    linkedWorkItems: {
      type: Array,
      required: true,
    },
    workItemType: {
      type: String,
      required: true,
    },
  },
  computed: {
    itemsBlockedBy() {
      return this.linkedWorkItems.filter((item) => {
        return item.linkType === LINKED_CATEGORIES_MAP.IS_BLOCKED_BY;
      });
    },
    itemsBlocks() {
      return this.linkedWorkItems.filter((item) => {
        return item.linkType === LINKED_CATEGORIES_MAP.BLOCKS;
      });
    },
  },
  methods: {
    getItemAriaLabel(itemCount, relationshipId) {
      let actionText = '';

      if (relationshipId === this.$options.icons.blockedIcon.id) {
        actionText = n__(
          '%{workItemType} is blocked by 1 item',
          '%{workItemType} is blocked by %{itemCount} items',
          itemCount,
        );
      } else if (relationshipId === this.$options.icons.blockingIcon.id) {
        actionText = n__(
          '%{workItemType} blocks 1 item',
          '%{workItemType} blocks %{itemCount} items',
          itemCount,
        );
      }

      actionText = sprintf(actionText, { itemCount });
      return sprintfWorkItem(actionText, this.workItemType);
    },
  },
};
</script>

<template>
  <div class="gl-inline gl-whitespace-nowrap">
    <span
      v-if="itemsBlockedBy.length"
      :aria-label="getItemAriaLabel(itemsBlockedBy.length, $options.icons.blockedIcon.id)"
      class="gl-mr-3 gl-cursor-pointer gl-text-sm gl-text-secondary"
      data-testid="relationship-blocked-icon"
      tabindex="0"
    >
      <gl-icon
        :id="$options.icons.blockedIcon.id"
        ref="icon"
        aria-hidden="true"
        :name="$options.icons.blockedIcon.icon"
        class="gl-text-red-500"
      />
      {{ itemsBlockedBy.length }}
    </span>

    <span
      v-if="itemsBlocks.length"
      :aria-label="getItemAriaLabel(itemsBlocks.length, $options.icons.blockingIcon.id)"
      class="gl-mr-3 gl-cursor-pointer gl-text-sm gl-text-secondary"
      data-testid="relationship-blocking-icon"
      tabindex="0"
    >
      <gl-icon
        :id="$options.icons.blockingIcon.id"
        ref="icon"
        aria-hidden="true"
        :name="$options.icons.blockingIcon.icon"
        class="gl-text-orange-500"
      />
      {{ itemsBlocks.length }}
    </span>
  </div>
</template>
