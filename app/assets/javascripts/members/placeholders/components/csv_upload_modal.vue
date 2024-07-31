<script>
import { GlModal, GlLink, GlSprintf, GlButton, GlAlert } from '@gitlab/ui';
import { validateFileFromAllowList } from '~/lib/utils/file_upload';
import { helpPagePath } from '~/helpers/help_page_helper';
import { s__ } from '~/locale';
import csrf from '~/lib/utils/csrf';
import UploadDropzone from '~/vue_shared/components/upload_dropzone/upload_dropzone.vue';

export default {
  components: {
    GlModal,
    GlLink,
    GlSprintf,
    GlButton,
    GlAlert,
    UploadDropzone,
  },
  inject: ['reassignmentCsvPath'],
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
  },
  data() {
    return {
      dropzoneAllowList: ['.csv'],
      fileName: null,
      fileContents: null,
      uploadError: false,
    };
  },
  computed: {
    dropzoneDescription() {
      return this.fileName ?? this.$options.i18n.dropzoneDescriptionText;
    },
  },
  methods: {
    reassignContributions() {
      // this.$refs.form.submit();
    },
    isValidFileType(file) {
      return validateFileFromAllowList(file.name, this.dropzoneAllowList);
    },
    clearError() {
      this.uploadError = false;
    },
    onChange(file) {
      this.clearError();
      this.fileName = file?.name;
      this.readFile(file);
    },
    onError() {
      this.uploadError = this.$options.i18n.errorMessage;
    },
    readFile(file) {
      const reader = new FileReader();
      reader.readAsText(file);
      reader.onload = (evt) => {
        this.fileContents = evt.target.result;
      };
    },
    close() {
      this.clearError();
      this.$refs[this.modalId].hide();
    },
  },
  docsLink: helpPagePath('user/project/import/index'),
  i18n: {
    description: s__(
      'UserMapping|Use a CSV file to reassign contributions from placeholder users to existing group members. This can be done in a few steps. %{linkStart}Learn more about matching users by CSV%{linkEnd}.',
    ),
    errorMessage: s__(
      'UserMapping|Unable to upload the file. Check that the file follows the CSV template and try again.',
    ),
    dropzoneDescriptionText: s__(
      'UserMapping|Drop your file here or %{linkStart}click to upload%{linkEnd}.',
    ),
  },
  csrf,
};
</script>
<template>
  <gl-modal
    :ref="modalId"
    :modal-id="modalId"
    :title="modalTitle"
    :ok-title="s__('UserMapping|Reassign')"
    @primary="reassignContributions"
    @canceled="close"
  >
    <gl-sprintf :message="$options.i18n.description">
      <template #link="{ content }">
        <gl-link :href="$options.docsLink" target="_blank">
          {{ content }}
        </gl-link>
      </template>
    </gl-sprintf>
    <ol class="gl-ml-0 gl-mt-5">
      <li>
        <gl-button
          :href="reassignmentCsvPath"
          variant="link"
          icon="download"
          data-testid="csv-download-button"
          >{{ s__('UserMapping|Donwload the pre-filled CSV template.') }}</gl-button
        >
      </li>
      <li>{{ s__('UserMapping|Review and complete filling out the CSV file.') }}</li>
      <li>{{ s__('UserMapping|Upload reviewed and completed CSV file.') }}</li>
    </ol>
    <upload-dropzone
      class="gl-my-5"
      :is-file-valid="isValidFileType"
      :valid-file-mimetypes="dropzoneAllowList"
      :should-update-input-on-file-drop="true"
      :single-file-selection="true"
      :enable-drag-behavior="false"
      @change="onChange"
      @error="onError"
    >
      <template #upload-text="{ openFileUpload }">
        <gl-sprintf :message="dropzoneDescription">
          <template #link="{ content }">
            <gl-link @click.stop="openFileUpload">{{ content }}</gl-link>
          </template>
        </gl-sprintf>
      </template>

      <template #invalid-drag-data-slot>
        {{ $options.i18n.errorMessage }}
      </template>
    </upload-dropzone>
    <gl-alert v-if="uploadError" variant="danger" :dismissible="false" class="gl-mb-5">
      {{ uploadError }}
    </gl-alert>
    <gl-alert variant="warning" :dismissible="false">
      {{
        s__(
          'UserMapping|Once you select "Reassign", the processing will start and users will receive an email to accept the contribution reassignment. Once a users has accepted the reassignment, it cannot be undone. Check all data is correct before continuing.',
        )
      }}
    </gl-alert>
    <form ref="form" :action="reassignmentCsvPath" method="post">
      <input :value="$options.csrf.token" type="hidden" name="authenticity_token" />
      <input :value="fileContents || false" type="hidden" name="csv" />
    </form>
  </gl-modal>
</template>
