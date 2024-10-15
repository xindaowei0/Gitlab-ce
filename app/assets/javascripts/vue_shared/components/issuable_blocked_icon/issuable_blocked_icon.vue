<script>
import { GlIcon } from '@gitlab/ui';
import { TYPENAME_ISSUE, TYPENAME_EPIC } from '~/graphql_shared/constants';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { TYPE_EPIC, TYPE_ISSUE } from '~/issues/constants';
import { truncate } from '~/lib/utils/text_utility';
import { __, n__, s__, sprintf } from '~/locale';
import IssuableRelationshipPopover from './issuable_relationship_popover.vue';
import { blockingIssuablesQueries } from './constants';

export default {
  i18n: {
    issuableType: {
      [TYPE_ISSUE]: __('issue'),
      [TYPE_EPIC]: __('epic'),
    },
  },
  graphQLIdType: {
    [TYPE_ISSUE]: TYPENAME_ISSUE,
    [TYPE_EPIC]: TYPENAME_EPIC,
  },
  referenceFormatter: {
    [TYPE_ISSUE]: (r) => r.split('/')[1],
  },
  defaultDisplayLimit: 3,
  textTruncateWidth: 80,
  components: {
    GlIcon,
    IssuableRelationshipPopover,
  },
  props: {
    item: {
      type: Object,
      required: true,
    },
    uniqueId: {
      type: String,
      required: true,
    },
    issuableType: {
      type: String,
      required: true,
      validator(value) {
        return [TYPE_ISSUE, TYPE_EPIC].includes(value);
      },
    },
  },
  apollo: {
    blockingIssuables: {
      skip() {
        return this.skip;
      },
      query() {
        return blockingIssuablesQueries[this.issuableType].query;
      },
      variables() {
        if (this.isEpic) {
          return {
            fullPath: this.item.group.fullPath,
            iid: Number(this.item.iid),
          };
        }
        return {
          id: convertToGraphQLId(this.$options.graphQLIdType[this.issuableType], this.item.id),
        };
      },
      update(data) {
        this.skip = true;
        const issuable = this.isEpic ? data?.group?.issuable : data?.issuable;

        return issuable?.blockingIssuables?.nodes || [];
      },
      error(error) {
        const message = sprintf(s__('Boards|Failed to fetch blocking %{issuableType}s'), {
          issuableType: this.issuableTypeText,
        });
        this.$emit('blocking-issuables-error', { error, message });
      },
    },
  },
  data() {
    return {
      skip: true,
      blockingIssuables: [],
    };
  },
  computed: {
    isEpic() {
      return this.issuableType === TYPE_EPIC;
    },
    displayedIssuables() {
      const { defaultDisplayLimit, referenceFormatter } = this.$options;
      return this.blockingIssuables.slice(0, defaultDisplayLimit).map((i) => {
        return {
          ...i,
          title: truncate(i.title, this.$options.textTruncateWidth),
          reference: this.isEpic ? i.reference : referenceFormatter[this.issuableType](i.reference),
        };
      });
    },
    loading() {
      return this.$apollo.queries.blockingIssuables.loading;
    },
    issuableTypeText() {
      return this.$options.i18n.issuableType[this.issuableType];
    },
    blockedLabel() {
      return sprintf(
        n__(
          'Boards|Blocked by %{blockedByCount} %{issuableType}',
          'Boards|Blocked by %{blockedByCount} %{issuableType}s',
          this.item.blockedByCount,
        ),
        {
          blockedByCount: this.item.blockedByCount,
          issuableType: this.issuableTypeText,
        },
      );
    },
    itemsBlockedByIconId() {
      return `issuable-blocked-by-icon-${this.uniqueId}}`;
    },
    itemsBlocksIconId() {
      return `issuable-blocks-icon-${this.uniqueId}`;
    },
    hasMoreIssuables() {
      return this.item.blockedByCount > this.$options.defaultDisplayLimit;
    },
    displayedIssuablesCount() {
      return this.hasMoreIssuables
        ? this.item.blockedByCount - this.$options.defaultDisplayLimit
        : this.item.blockedByCount;
    },
    moreIssuablesText() {
      return sprintf(
        n__(
          'Boards|+ %{displayedIssuablesCount} more %{issuableType}',
          'Boards|+ %{displayedIssuablesCount} more %{issuableType}s',
          this.displayedIssuablesCount,
        ),
        {
          displayedIssuablesCount: this.displayedIssuablesCount,
          issuableType: this.issuableTypeText,
        },
      );
    },
    viewAllIssuablesText() {
      return sprintf(s__('Boards|View all blocking %{issuableType}s'), {
        issuableType: this.issuableTypeText,
      });
    },
    loadingMessage() {
      return sprintf(s__('Boards|Retrieving blocking %{issuableType}s'), {
        issuableType: this.issuableTypeText,
      });
    },
    blockedByLabel() {
      return sprintf(
        n__(
          'Boards|%{issuableType} is blocked by 1 item',
          'Boards|%{issuableType} is blocked by %{itemCount} items',
          this.item.blockedByCount,
        ),
        { itemCount: this.item.blockedByCount, issuableType: this.issuableTypeText },
      );
    },
    blocksLabel() {
      return sprintf(
        n__(
          'Boards|%{issuableType} blocks 1 item',
          'Boards|%{issuableType} blocks %{itemCount} items',
          this.item.blockingCount,
        ),
        { itemCount: this.item.blockingCount, issuableType: this.issuableTypeText },
      );
    },
  },
  methods: {
    handleMouseEnter() {
      this.skip = false;
    },
  },
};
</script>
<template>
  <div class="gl-ml-3 gl-flex gl-gap-3 gl-whitespace-nowrap">
    <template v-if="item.blockedByCount > 0">
      <span
        :id="itemsBlockedByIconId"
        :aria-label="blockedByLabel"
        tabIndex="0"
        class="gl-cursor-pointer gl-text-sm gl-text-secondary"
        data-testid="issuable-blocked-by-icon"
        @mouseenter="handleMouseEnter"
      >
        <gl-icon
          name="entity-blocked"
          class="issuable-blocked-icon gl-cursor-pointer gl-text-sm gl-text-red-500"
        />
        {{ item.blockedByCount }}
      </span>
      <issuable-relationship-popover
        :target="itemsBlockedByIconId"
        :title="s__('Boards|Blocked by')"
        :linked-issuables="blockingIssuables"
        :loading="loading"
        :item-web-url="item.webUrl"
        :item-type="item.type"
      />
    </template>

    <template v-if="item.blockingCount > 0">
      <span
        :id="itemsBlocksIconId"
        :aria-label="blocksLabel"
        tabIndex="0"
        class="gl-cursor-pointer gl-text-sm gl-text-secondary"
        data-testid="issuable-blocks-icon"
        @mouseenter="handleMouseEnter"
      >
        <gl-icon
          name="entity-blocking"
          class="issuable-blocked-icon gl-cursor-pointer gl-text-sm gl-text-orange-500"
        />
        {{ item.blockingCount }}
      </span>
    </template>
  </div>
</template>
