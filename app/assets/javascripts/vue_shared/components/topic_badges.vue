<script>
/**
 * This component displays topic badges for projects and catalog resources.
 */
import { GlBadge, GlPopover, GlSprintf, GlTooltipDirective } from '@gitlab/ui';
import uniqueId from 'lodash/uniqueId';
import { s__ } from '~/locale';
import { truncate } from '~/lib/utils/text_utility';

const MAX_TOPICS_TO_SHOW = 3;
const MAX_TOPIC_TITLE_LENGTH = 15;

export default {
  name: 'TopicBadges',
  i18n: {
    topics: s__('Topics|Topics'),
    topicsPopoverTargetText: s__('Topics|+ %{count} more'),
    moreTopics: s__('Topics|More topics'),
  },
  components: {
    GlBadge,
    GlPopover,
    GlSprintf,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    showLabel: {
      type: Boolean,
      required: false,
      default: true,
    },
    topics: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      topicsPopoverTarget: uniqueId('project-topics-popover-'),
    };
  },
  computed: {
    visibleTopics() {
      return this.topics.slice(0, MAX_TOPICS_TO_SHOW);
    },
    popoverTopics() {
      return this.topics.slice(MAX_TOPICS_TO_SHOW);
    },
  },
  methods: {
    topicPath(topic) {
      return `/explore/projects/topics/${encodeURIComponent(topic)}`;
    },
    topicTitle(topic) {
      return truncate(topic, MAX_TOPIC_TITLE_LENGTH);
    },
    topicTooltipTitle(topic) {
      // Matches conditional in app/assets/javascripts/lib/utils/text_utility.js#L88
      if (topic.length - 1 > MAX_TOPIC_TITLE_LENGTH) {
        return topic;
      }

      return null;
    },
  },
};
</script>

<template>
  <div
    class="-gl-mx-2 -gl-my-2 gl-inline-flex gl-w-full gl-flex-wrap gl-items-center gl-text-base gl-font-normal"
  >
    <span v-if="showLabel" class="gl-p-2 gl-text-sm gl-text-subtle"
      >{{ $options.i18n.topics }}:</span
    >
    <div v-for="topic in visibleTopics" :key="topic" class="gl-p-2">
      <gl-badge v-gl-tooltip="topicTooltipTitle(topic)" :href="topicPath(topic)">
        {{ topicTitle(topic) }}
      </gl-badge>
    </div>
    <template v-if="popoverTopics.length">
      <div
        :id="topicsPopoverTarget"
        class="gl-p-2 gl-text-sm gl-text-subtle"
        role="button"
        tabindex="0"
        data-testid="more-topics-label"
      >
        <gl-sprintf :message="$options.i18n.topicsPopoverTargetText">
          <template #count>{{ popoverTopics.length }}</template>
        </gl-sprintf>
      </div>
      <gl-popover :target="topicsPopoverTarget" :title="$options.i18n.moreTopics">
        <div class="-gl-mx-2 -gl-my-2 gl-text-base gl-font-normal">
          <div v-for="topic in popoverTopics" :key="topic" class="gl-inline-block gl-p-2">
            <gl-badge v-gl-tooltip="topicTooltipTitle(topic)" :href="topicPath(topic)">
              {{ topicTitle(topic) }}
            </gl-badge>
          </div>
        </div>
      </gl-popover>
    </template>
  </div>
</template>
