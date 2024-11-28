<script>
import { uniqueId } from 'lodash';
import { GlButton, GlModalDirective } from '@gitlab/ui';
import UploadBlobModal from '~/repository/components/upload_blob_modal.vue';

export default {
  components: {
    GlButton,
    UploadBlobModal,
  },
  directives: {
    GlModal: GlModalDirective,
  },
  inject: {
    targetBranch: {
      default: '',
    },
    originalBranch: {
      default: '',
    },
    canPushCode: {
      default: false,
    },
    canPushToBranch: {
      default: true,
    },
    path: {
      default: '',
    },
    projectPath: {
      default: '',
    },
  },
  computed: {
    uploadBlobModalId() {
      return uniqueId('upload-modal');
    },
  },
};
</script>
<template>
  <span>
    <gl-button
      v-gl-modal="uploadBlobModalId"
      variant="link"
      icon="upload"
      class="stat-link !gl-px-0"
      button-text-classes="gl-ml-2"
      data-testid="upload-file-button"
      >{{ __('Upload File') }}</gl-button
    >
    <upload-blob-modal
      :ref="uploadBlobModalId"
      :modal-id="uploadBlobModalId"
      :commit-message="__('Upload New File')"
      :target-branch="targetBranch"
      :original-branch="originalBranch"
      :can-push-code="canPushCode"
      :can-push-to-branch="canPushToBranch"
      :path="path"
    />
  </span>
</template>
