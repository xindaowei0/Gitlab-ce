<script>
import { GlButton, GlButtonGroup, GlTooltipDirective } from '@gitlab/ui';
import RunnerEditButton from '~/ci/runner/components/runner_edit_button.vue';
import RunnerPauseButton from '~/ci/runner/components/runner_pause_button.vue';
import { I18N_DISABLE_RUNNER_PROJECT, I18N_DELETE_RUNNER } from '~/ci/runner/constants';

export default {
  name: 'RunnerActionsCell',
  components: {
    GlButton,
    GlButtonGroup,
    RunnerEditButton,
    RunnerPauseButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    runner: {
      type: Object,
      required: true,
    },
    actions: {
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
    disableLabel() {
      return I18N_DISABLE_RUNNER_PROJECT;
    },
    deleteLabel() {
      return I18N_DELETE_RUNNER;
    },
    runnerBelongsToOneProjectCheck() {
      return Boolean(this.actions.runnerBelongsToOneProject);
    },
  },
  methods: {
    onToggledPaused() {
      this.$emit('toggledPaused');
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-justify-end">
    <gl-button-group>
      <runner-edit-button v-if="canUpdate && actions.editUrl" :href="actions.editUrl" />
      <runner-pause-button
        v-if="canUpdate"
        :runner="runner"
        :compact="true"
        @toggledPaused="onToggledPaused"
      />
      <gl-button
        v-if="runnerBelongsToOneProjectCheck && canDelete && actions.projectUrl"
        v-gl-tooltip="deleteLabel"
        icon="close"
        variant="danger"
        category="secondary"
        :aria-label="deleteLabel"
        :href="actions.projectUrl"
        data-method="delete"
        :data-confirm="__('Are you sure?')"
        data-confirm-btn-variant="danger"
      />
      <gl-button
        v-else-if="canDelete && actions.projectUrl"
        variant="danger"
        category="secondary"
        :href="actions.projectUrl"
        data-method="delete"
        :data-confirm="__('Are you sure?')"
        :aria-label="__('Disable')"
        data-confirm-btn-variant="danger"
        >{{ disableLabel }}</gl-button
      >
    </gl-button-group>
  </div>
</template>
