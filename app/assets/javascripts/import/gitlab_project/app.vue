<script>
import { GlForm, GlButton, GlFormGroup, GlFormInput } from '@gitlab/ui';
import { kebabCase } from 'lodash';
import { __ } from '~/locale';
import validation from '~/vue_shared/directives/validation';
import csrf from '~/lib/utils/csrf';
import { numberToHumanSize } from '~/lib/utils/number_utils';
import FileIcon from '~/vue_shared/components/file_icon.vue';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import UploadDropzone from '~/vue_shared/components/upload_dropzone/upload_dropzone.vue';
import { START_RULE, CONTAINS_RULE } from '~/projects/project_name_rules';
import NewProjectDestinationSelect from '~/projects/new_v2/components/project_destination_select.vue';

const feedbackMap = {
  valueMissing: {
    isInvalid: (el) => el.validity?.valueMissing,
    message: __('Please fill out this field.'),
  },
  nameStartPattern: {
    isInvalid: (el) => el.validity?.patternMismatch && !START_RULE.reg.test(el.value),
    message: START_RULE.msg,
  },
  nameContainsPattern: {
    isInvalid: (el) => el.validity?.patternMismatch && !CONTAINS_RULE.reg.test(el.value),
    message: CONTAINS_RULE.msg,
  },
};

const initFormField = ({ value, required = true }) => ({
  value,
  required,
  state: null,
  feedback: null,
});

export default {
  components: {
    GlForm,
    GlButton,
    GlFormGroup,
    GlFormInput,
    FileIcon,
    MultiStepFormTemplate,
    UploadDropzone,
    NewProjectDestinationSelect,
  },
  directives: {
    validation: validation(feedbackMap),
  },
  props: {
    newProjectPath: {
      type: String,
      required: true,
    },
    namespaceFullPath: {
      type: String,
      required: true,
    },
    namespaceId: {
      type: String,
      required: true,
    },
    rootPath: {
      type: String,
      required: true,
    },
  },
  data() {
    const form = {
      state: false,
      showValidation: false,
      fields: {
        namespace: initFormField({
          value: null,
        }),
        name: initFormField({ value: '' }),
        path: initFormField({ value: '' }),
      },
    };
    return {
      file: null,
      filePreviewURL: null,
      form,
    };
  },
  computed: {
    formattedFileSize() {
      return numberToHumanSize(this.file.size);
    },
  },
  watch: {
    // eslint-disable-next-line func-names
    'form.fields.name.value': function (newVal) {
      this.form.fields.path.value = kebabCase(newVal);
    },
  },
  methods: {
    setFile(file) {
      this.file = file;

      const fileUurlReader = new FileReader();

      fileUurlReader.readAsDataURL(this.file);

      fileUurlReader.onload = (e) => {
        this.filePreviewURL = e.target?.result;
      };
    },
    removeFile() {
      this.file = null;
      this.filePreviewURL = null;
    },
  },
  csrf,
  projectNamePattern: `(${START_RULE.reg.source})|(${CONTAINS_RULE.reg.source})`,
  validFileMimetypes: [],
};
</script>

<template>
  <gl-form method="POST">
    <multi-step-form-template
      :title="__('Import an exported GitLab project')"
      :current-step="3"
      :steps-total="3"
    >
      <template #form>
        <input type="hidden" name="authenticity_token" :value="$options.csrf.token" />

        <gl-form-group
          :label="__('Project name')"
          :description="
            s__(
              'ProjectsNew|Must start with a lowercase or uppercase letter, digit, emoji, or underscore. Can also contain dots, pluses, dashes, or spaces.',
            )
          "
          :invalid-feedback="form.fields.name.feedback"
        >
          <gl-form-input
            v-model="form.fields.name.value"
            v-validation:[form.showValidation]
            :state="form.fields.name.state"
            :pattern="$options.projectNamePattern"
            name="name"
            required
            :placeholder="s__('ProjectsNew|My awesome project')"
          />
        </gl-form-group>

        <div class="gl-flex gl-flex-col gl-items-end gl-gap-4 sm:gl-flex-row">
          <gl-form-group :label="s__('ProjectsNew|Choose a group')" class="gl-w-full">
            <new-project-destination-select
              :namespace-full-path="namespaceFullPath"
              :namespace-id="namespaceId"
              :root-url="rootPath"
            />
          </gl-form-group>

          <div class="gl-mb-5 gl-hidden gl-pb-2 sm:gl-block">{{ __('/') }}</div>

          <gl-form-group
            :label="s__('ProjectsNew|Project slug')"
            class="gl-w-full"
            :invalid-feedback="form.fields.path.feedback"
          >
            <gl-form-input
              id="path"
              v-model="form.fields.path.value"
              v-validation:[form.showValidation]
              :state="form.fields.path.state"
              name="path"
              required
              :placeholder="s__('ProjectsNew|my-awesome-project')"
            />
          </gl-form-group>
        </div>

        <p class="-gl-mt-3 gl-text-base gl-leading-normal gl-text-subtle">
          {{
            s__(
              "ProjectsNew|To move or copy an entire GitLab project from another GitLab installation to this one, navigate to the original project's settings page, generate an export file, and upload it here.",
            )
          }}
        </p>

        <gl-form-group :label="s__('ProjectsNew|GitLab project export')">
          <upload-dropzone
            single-file-selection
            :valid-file-mimetypes="$options.validFileMimetypes"
            :is-file-valid="() => true"
            @change="setFile"
          >
            <div
              v-if="file"
              class="card upload-dropzone-card upload-dropzone-border gl-w-full gl-items-center gl-justify-center gl-px-3 gl-pb-3 gl-pt-5"
            >
              <file-icon :file-name="file.name" :size="24" class="gl-flex" />
              <div class="gl-mb-2">
                {{ file.name }}
                &middot;
                <span class="gl-text-subtle">{{ formattedFileSize }}</span>
              </div>
              <gl-button category="tertiary" variant="confirm" @click="removeFile">{{
                __('Remove file')
              }}</gl-button>
            </div>
          </upload-dropzone>
        </gl-form-group>
      </template>
      <template #back>
        <gl-button type="submit" category="primary" variant="default" :href="newProjectPath">
          {{ __('Go back') }}
        </gl-button>
      </template>
      <template #next>
        <gl-button :disabled="true" category="primary" variant="confirm">
          {{ __('Import project') }}
        </gl-button>
      </template>
    </multi-step-form-template>
  </gl-form>
</template>
