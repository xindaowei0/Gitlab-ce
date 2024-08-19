<script>
import { GlIcon } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { n__ } from '~/locale';
import { LINKED_CATEGORIES_MAP } from '../../constants';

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
    linkedWorkItemsWidget: {
      type: Object,
      required: true,
    },
    workItemType: {
      type: String,
      required: true,
    },
  },
  computed: {
    linkedWorkItems() {
      return this.linkedWorkItemsWidget.linkedItems?.nodes || [];
    },
    linkedWorkItemsCount() {
      return this.linkedWorkItems.length;
    },
    itemsBlockedBy() {
      return this.linkedWorkItems.map((item) => {
        return item.linkType === LINKED_CATEGORIES_MAP.IS_BLOCKED_BY ? item : '';
      });
    },
    itemsBlocks() {
      return this.linkedWorkItems.map((item) => {
        return item.linkType === LINKED_CATEGORIES_MAP.BLOCKS ? item : '';
      });
    },
  },
  methods: {
    getItemAriaLabel(itemCount, relationshipId) {
      let actionText = '';

      if (relationshipId === this.$options.icons.blockedIcon.id) {
        actionText = n__(
          '%{itemType} is blocked by 1 item',
          '%{itemType} is blocked by %{itemCount} items',
          itemCount,
        );
      } else if (relationshipId === this.$options.icons.blockingIcon.id) {
        actionText = n__(
          '%{itemType} blocks 1 item',
          '%{itemType} blocks %{itemCount} items',
          itemCount,
        );
      }

      return actionText
        .replace('%{itemType}', this.workItemType)
        .replace('%{itemCount}', itemCount);
    },
  },
};
</script>

<template>
  <div v-if="linkedWorkItemsCount" class="gl-inline gl-whitespace-nowrap">
    <span
      v-if="itemsBlockedBy.length"
      :aria-label="getItemAriaLabel(itemsBlockedBy.length, $options.icons.blockedIcon.id)"
      class="gl-mr-3 gl-cursor-pointer"
      tabindex="0"
    >
      <gl-icon
        :id="$options.icons.blockedIcon.id"
        ref="icon"
        :name="$options.icons.blockedIcon.icon"
        class="gl-text-red-500"
        data-testid="relationship-blocked-icon"
      />
      {{ itemsBlockedBy.length }}
    </span>

    <span
      v-if="itemsBlocks.length"
      :aria-label="getItemAriaLabel(itemsBlocks.length, $options.icons.blockingIcon.id)"
      class="gl-mr-3 gl-cursor-pointer"
      tabindex="0"
    >
      <gl-icon
        :id="$options.icons.blockingIcon.id"
        ref="icon"
        :name="$options.icons.blockingIcon.icon"
        class="gl-text-orange-500"
        data-testid="relationship-blocking-icon"
      />
      {{ itemsBlocks.length }}
    </span>
  </div>
</template>
