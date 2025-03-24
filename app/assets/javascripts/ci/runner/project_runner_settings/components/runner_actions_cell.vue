<script>
import { GlButton, GlButtonGroup, GlTooltipDirective } from '@gitlab/ui';
import RunnerEditButton from '~/ci/runner/components/runner_edit_button.vue';
import {
  I18N_RESUME,
  I18N_DISABLE_RUNNER_PROJECT,
  I18N_PAUSE,
  I18N_PAUSE_TOOLTIP,
  I18N_RESUME_TOOLTIP,
  I18N_DELETE_RUNNER,
} from '~/ci/runner/constants';

export default {
  name: 'RunnerActionsCell',
  components: {
    GlButton,
    GlButtonGroup,
    RunnerEditButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    runner: {
      type: Object,
      required: true,
    },
  },
  computed: {
    canUpdate() {
      return this.runner.userPermissions?.updateRunner;
    },
    canDelete() {
      return this.runner.userPermissions?.deleteRunner;
    },
    pauseIcon() {
      return this.runner.paused ? 'play' : 'pause';
    },
    pauseLabel() {
      return this.runner.paused ? I18N_RESUME : I18N_PAUSE;
    },
    pauseTooltip() {
      return this.runner.paused ? I18N_RESUME_TOOLTIP : I18N_PAUSE_TOOLTIP;
    },
    disableLabel() {
      return I18N_DISABLE_RUNNER_PROJECT;
    },
    deleteLabel() {
      return I18N_DELETE_RUNNER;
    },
  },
};
</script>

<template>
  <div class="!gl-text-left">
    <gl-button-group>
      <runner-edit-button v-if="canUpdate && runner.editUrl" :href="runner.editUrl" />
      <gl-button
        v-if="canUpdate && runner.pauseUrl"
        v-gl-tooltip="pauseTooltip"
        :icon="pauseIcon"
        :aria-label="pauseLabel"
        :href="runner.paused ? runner.resumeUrl : runner.pauseUrl"
        data-method="post"
        :data-confirm="__('Are you sure?')"
      />
      <gl-button
        v-if="runner.runnerBelongsToOneProject && canDelete && runner.deleteUrl"
        variant="danger"
        category="secondary"
        :href="runner.deleteUrl"
        data-method="post"
        :data-confirm="__('Are you sure?')"
        :aria-label="__('Disable')"
        data-confirm-btn-variant="danger"
        >{{ disableLabel }}</gl-button
      >
      <gl-button
        v-else-if="canDelete && runner.deleteUrl"
        v-gl-tooltip="deleteLabel"
        icon="close"
        variant="danger"
        category="secondary"
        :aria-label="deleteLabel"
        :href="runner.deleteUrl"
        data-method="post"
        :data-confirm="__('Are you sure?')"
        data-confirm-btn-variant="danger"
      />
    </gl-button-group>
  </div>
</template>
