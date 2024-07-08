<script>
import { GlModal, GlSprintf, GlLink, GlButton, GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import { validateFileFromAllowList } from '~/lib/utils/file_upload';
import UploadDropzone from '~/vue_shared/components/upload_dropzone/upload_dropzone.vue';

export default {
  components: {
    GlModal,
    GlSprintf,
    GlLink,
    GlButton,
    GlAlert,
    UploadDropzone,
  },
  props: {
    modalId: {
      type: String,
      required: true,
    },
    modalTitle: {
      type: String,
      default: s__('UserMapping|Reassign with CSV file'),
      required: false,
    },
    downloadCsvPath: {
      type: String,
      required: true,
    },
    uploadCsvUrl: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      dropzoneAllowList: ['.csv'],
    };
  },
  methods: {
    reassignContributions() {},
    isValidFileType(file) {
      return validateFileFromAllowList(file.name, this.dropzoneAllowList);
    },
    onChange() {},
    onError() {},
  },
  i18n: {
    description: s__(
      'UserMapping|Use a CSV file to reassign contributions from placeholder users to existing group members. This can be done in a few steps. %{linkStart}Learn more about matching users by CSV.%{linkEnd}',
    ),
    dropzoneDescriptionText: s__('UserMapping|Drop your file to start the upload.'),
  },
};
</script>
<template>
  <gl-modal
    :ref="modalId"
    :modal-id="modalId"
    :title="modalTitle"
    :ok-title="s__('UserMapping|Reassign')"
    @primary="reassignContributions"
  >
    <gl-sprintf :message="$options.i18n.description">
      <template #link="{ content }">
        <gl-link :href="downloadCsvPath" target="_blank">
          {{ content }}
        </gl-link>
      </template>
    </gl-sprintf>
    <ol class="gl-ml-0 gl-mt-5">
      <li>
        <gl-button variant="link" icon="download">{{
          s__('UserMapping|Donwload the pre-filled CSV template.')
        }}</gl-button>
      </li>
      <li>{{ s__('UserMapping|Review and complete filling out the CSV file.') }}</li>
      <li>{{ s__('UserMapping|Upload reviewed and completed CSV file.') }}</li>
    </ol>
    <upload-dropzone
      class="gl-my-5"
      :is-file-valid="isValidFileType"
      :valid-file-mimetypes="dropzoneAllowList"
      :single-file-selection="true"
      @change="onChange"
      @error="onError"
    />
    <gl-alert variant="warning" :dismissible="false">
      {{
        s__(
          'UserMapping|Once you select "Reassign", the processing will start and users will receive and email to accept the contribution reassignment. Once a users has accepted the reassignment, it cannot be undone. Check all data is correct before continuing.',
        )
      }}
    </gl-alert>
  </gl-modal>
</template>
