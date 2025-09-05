<script>
import { GlButton, GlLink } from '@gitlab/ui';
import { __ } from '~/locale';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';

export default {
  name: 'PickUpWidget',
  components: {
    GlButton,
    GlLink,
    TimeAgoTooltip,
  },
  props: {
    lastPushEvent: {
      type: Object,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      dismissed: false,
    };
  },
  computed: {
    shouldShowWidget() {
      if (!this.lastPushEvent) return false;

      // Show widget if we have a push event and either backend says show OR we have valid data
      return Boolean(
        (this.lastPushEvent.show_widget || this.lastPushEvent.branchName) && !this.dismissed,
      );
    },
    branchName() {
      if (!this.lastPushEvent) return '';

      return this.lastPushEvent.ref_name || this.lastPushEvent.branch_name || '';
    },
    projectName() {
      return this.lastPushEvent?.project?.name || '';
    },
    projectPath() {
      return this.lastPushEvent?.project?.full_path || '';
    },
    createdAt() {
      return this.lastPushEvent?.created_at;
    },
    shouldShowCreateMrButton() {
      if (!this.lastPushEvent) return false;

      // Show button if we have a create MR path and permission to create MR
      return Boolean(
        this.lastPushEvent.can_create_mr &&
          this.lastPushEvent.create_mr_path &&
          this.lastPushEvent.create_mr_path.length > 0,
      );
    },
  },
  methods: {
    dismissAlert() {
      this.dismissed = true;
    },
  },
  i18n: {
    youPushedTo: __('You pushed branch'),
    at: __('at'),
    createMergeRequest: __('Create merge request'),
    readyForNextStep: __('Take the next step when you are ready.'),
  },
};
</script>

<template>
  <div v-if="shouldShowWidget" data-testid="pick-up-widget-container">
    <h2 class="gl-heading-4 gl-mb-4 gl-mt-0">{{ __('Pick up where you left off') }}</h2>
    <div class="gl-border gl-mt-3 gl-rounded-lg gl-border-default gl-p-4">
      <div class="gl-flex-col gl-space-y-2">
        <div class="gl-flex gl-justify-between" data-testid="project-info">
          <gl-link
            :href="`/${projectPath}`"
            class="gl-font-semibold gl-text-default"
            data-testid="project-link"
          >
            {{ projectName }}
          </gl-link>
          <time-ago-tooltip
            v-if="createdAt"
            :time="createdAt"
            class="gl-text-sm gl-text-subtle"
            data-testid="time-ago"
          />
        </div>

        <div class="gl-flex gl-flex-wrap gl-items-center gl-gap-2">
          <span>{{ $options.i18n.youPushedTo }}</span>
          <code>{{ branchName }}</code>
          <span>{{ $options.i18n.readyForNextStep }}</span>
        </div>
        <div class="gl-flex gl-space-x-2 gl-pt-3">
          <gl-button
            v-if="shouldShowCreateMrButton"
            :href="lastPushEvent.create_mr_path"
            variant="confirm"
            size="small"
            data-testid="create-merge-request-button"
          >
            {{ $options.i18n.createMergeRequest }}
          </gl-button>
          <gl-button
            variant="default"
            size="small"
            data-testid="dismiss-button"
            @click="dismissAlert"
          >
            {{ __('Dismiss') }}
          </gl-button>
        </div>
      </div>
    </div>
  </div>
</template>
