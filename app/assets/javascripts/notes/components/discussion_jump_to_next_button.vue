<script>
  import icon from '~/vue_shared/components/icon.vue';
  import { GlTooltipDirective } from '@gitlab/ui';

  export default {
    name: 'JumpToNextDiscussionButton',
    components: {
      icon,
    },
    directives: {
      GlTooltip: GlTooltipDirective,
    },
    props: {
      onClick: {
        type: Function,
        required: true,
      }
    },
  };
</script>

<template>
    <div class="btn-group" role="group">
        <button
                v-gl-tooltip
                class="btn btn-default discussion-next-btn"
                title="Jump to next unresolved discussion"
                @click="onClick"
        >
            <icon name="comment-next" />
        </button>
    </div>
</template>
