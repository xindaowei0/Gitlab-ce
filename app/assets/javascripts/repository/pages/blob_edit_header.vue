<script>
import { GlButton } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { __, sprintf } from '~/locale';
import CommitChangesModal from '~/repository/components/commit_changes_modal.vue';
import getRefMixin from '../mixins/get_ref';

export default {
  components: {
    CommitChangesModal,
    GlButton,
  },
  mixins: [getRefMixin],
  inject: [
    'editor',
    'updatePath',
    'cancelPath',
    'originalBranch',
    'targetBranch',
    'blobName',
    'canPushCode',
    'canPushToBranch',
    'emptyRepo',
    'isUsingLfs',
  ],
  data() {
    return {
      isCommitChangeModalOpen: false,
      fileContent: null,
    };
  },
  computed: {
    updateModalId() {
      return uniqueId('update-modal');
    },
    updateModalCommitMessage() {
      return sprintf(__('Edit %{name}'), { name: this.blobName });
    },
  },
  methods: {
    openModal() {
      this.fileContent = this.editor.getFileContent();
      this.$refs[this.updateModalId].show();
    },
  },
  i18n: {
    headerText: __('Edit file'),
    cancelButtonText: __('Cancel'),
    commitButtonText: __('Commit changes'),
  },
};
</script>

<template>
  <div class="gl-flex gl-items-center gl-justify-between">
    <h1 class="page-title blob-edit-page-title gl-text-size-h-display">
      {{ $options.i18n.headerText }}
    </h1>
    <div>
      <gl-button :href="cancelPath">{{ $options.i18n.cancelButtonText }}</gl-button>
      <gl-button class="gl-ml-3" variant="confirm" data-testid="commit-btn" @click="openModal">
        {{ $options.i18n.commitButtonText }}
      </gl-button>
    </div>
    <commit-changes-modal
      :ref="updateModalId"
      :modal-id="updateModalId"
      :action-path="updatePath"
      :commit-message="updateModalCommitMessage"
      :target-branch="targetBranch || ref"
      :original-branch="originalBranch || ref"
      :can-push-code="canPushCode"
      :empty-repo="emptyRepo"
      :can-push-to-branch="canPushToBranch"
      :is-using-lfs="isUsingLfs"
      :file-content="fileContent"
      method="put"
      is-edit
    />
  </div>
</template>
