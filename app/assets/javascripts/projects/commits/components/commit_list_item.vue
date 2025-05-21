<script>
import { GlButton, GlButtonGroup } from '@gitlab/ui';
import CommitInfo from '~/repository/components/commit_info.vue';
import SignatureBadge from '~/commit/components/signature_badge.vue';
import ClipboardButton from '~/vue_shared/components/clipboard_button.vue';

export default {
  name: 'CommitItem',
  components: {
    ClipboardButton,
    SignatureBadge,
    CommitInfo,
    GlButton,
    GlButtonGroup,
  },
  props: {
    commit: {
      type: Object,
      required: true,
    },
  },
  computed: {
    showCommitId() {
      return this.commit?.sha?.substr(0, 8);
    },
  },
};
</script>

<template>
  <commit-info :commit="commit">
    <div class="commit-actions gl-my-2 gl-flex gl-items-start gl-gap-3">
      <signature-badge v-if="commit.signature" :signature="commit.signature" class="gl-h-7" />
      <gl-button-group class="js-commit-sha-group gl-ml-4 gl-flex gl-items-center">
        <gl-button
          label
          class="gl-font-monospace dark:!gl-bg-strong"
          data-testid="last-commit-id-label"
          >{{ showCommitId }}</gl-button
        >
        <clipboard-button
          :text="commit.sha"
          :title="__('Copy commit SHA')"
          class="input-group-text dark:!gl-border-l-section"
        />
      </gl-button-group>
    </div>
  </commit-info>
</template>
