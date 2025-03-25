<script>
import { GlFormGroup, GlLink, GlSprintf, GlAlert, GlButton } from '@gitlab/ui';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { validateFileFromAllowList } from '~/lib/utils/file_upload';
import { helpPagePath } from '~/helpers/help_page_helper';
import { s__ } from '~/locale';
import csrf from '~/lib/utils/csrf';
import HelpIcon from '~/vue_shared/components/help_icon/help_icon.vue';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import NewProjectUrlSelect from '~/projects/new/components/new_project_url_select.vue';
import UploadDropzone from '~/vue_shared/components/upload_dropzone/upload_dropzone.vue';

export default {
  components: {
    GlFormGroup,
    GlLink,
    GlSprintf,
    GlButton,
    GlAlert,
    HelpIcon,
    MultiStepFormTemplate,
    NewProjectUrlSelect,
    UploadDropzone,
  },
  props: {
    backButtonPath: {
      type: String,
      required: true,
    },
    formPath: {
      type: String,
      required: true,
      uploadError: false,
    },
  },
  apolloProvider: new VueApollo({
    defaultClient: createDefaultClient(),
  }),
  data() {
    return {
      fileName: null,
      fileContents: null,
      uploadError: false,
    };
  },
  computed: {
    dropzoneDescription() {
      return (
        this.fileName ??
        s__('ManifestImport|Drop your file here or %{linkStart}click to upload%{linkEnd}.')
      );
    },
  },
  methods: {
    isValidFileType(file) {
      return validateFileFromAllowList(file.name, this.$options.dropzoneAllowList);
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
      this.uploadError = s__('ManifestImport|Unable to upload the file.');
    },
    readFile(file) {
      const reader = new FileReader();
      reader.readAsText(file);
      reader.onload = (evt) => {
        this.fileContents = evt.target.result;
      };
    },
    onSubmit() {
      if (!this.uploadError) {
        if (this.file) {
          this.$refs.form.submit();
        } else {
          this.uploadError = s__('ManifestImport|Please upload a manifest file.');
        }
      }
    },
  },
  dropzoneAllowList: ['.xml'],
  csrf,
  manifestImportHelpLink: helpPagePath('user/project/import/manifest'),
};
</script>

<template>
  <form ref="form" method="post" :action="formPath" enctype="mulitpart/form-data">
    <input :value="$options.csrf.token" type="hidden" name="authenticity_token" />
    <input :value="fileContents || false" type="hidden" name="file" />
    <multi-step-form-template
      :title="s__('ProjectsNew|Manifest file import')"
      :current-step="3"
      :steps-total="3"
    >
      <template #form>
        <gl-form-group id="group" :label="__('Group')">
          <new-project-url-select id="group" />
          <p class="form-text gl-text-subtle">
            {{ __('Choose the top-level group for your repository imports.') }}
          </p>
        </gl-form-group>
        <gl-form-group id="file" :label="__('Manifest')">
          <upload-dropzone
            class="gl-my-5"
            :is-file-valid="isValidFileType"
            :valid-file-mimetypes="$options.dropzoneAllowList"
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
          <gl-alert
            v-if="uploadError"
            data-testid="upload-error"
            variant="danger"
            :dismissible="false"
            class="gl-mb-5"
          >
            {{ uploadError }}
          </gl-alert>
          <p class="form-text gl-text-subtle">
            {{ __('Import multiple repositories by uploading a manifest file.') }}
            <gl-link :href="$options.manifestImportHelpLink" target="_blank"><help-icon /></gl-link>
          </p>
        </gl-form-group>
      </template>
      <template #back>
        <gl-button
          category="primary"
          variant="default"
          :href="backButtonPath"
          data-testid="back-button"
        >
          {{ __('Go back') }}
        </gl-button>
      </template>
      <template #next>
        <gl-button
          category="primary"
          variant="confirm"
          data-testid="list-all-repositories"
          @click="onSubmit"
        >
          {{ __('List available repositories') }}
        </gl-button>
      </template>
    </multi-step-form-template>
  </form>
</template>
