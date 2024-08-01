<script>
import { GlButton, GlForm, GlFormFields, GlSprintf, GlLoadingIcon } from '@gitlab/ui';
import { formValidators } from '@gitlab/ui/dist/utils';
import { escape, debounce } from 'lodash';
// eslint-disable-next-line no-restricted-imports
import { mapActions, mapState } from 'vuex';
import SafeHtml from '~/vue_shared/directives/safe_html';
import { createAlert, VARIANT_INFO } from '~/alert';
import { s__, sprintf } from '~/locale';
import createEmptyBadge from '../empty_badge';
import { PLACEHOLDERS } from '../constants';
import Badge from './badge.vue';
import SupportedPlaceholders from './supported_placeholders.vue';

const badgePreviewDelayInMilliseconds = 1500;

export default {
  name: 'BadgeForm',
  components: {
    Badge,
    GlButton,
    GlForm,
    GlFormFields,
    GlSprintf,
    GlLoadingIcon,
    SupportedPlaceholders,
  },
  directives: {
    SafeHtml,
  },
  props: {
    isEditing: {
      type: Boolean,
      required: true,
    },
    inModal: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    ...mapState(['badgeInAddForm', 'badgeInEditForm', 'isRendering', 'isSaving', 'renderedBadge']),
    badge() {
      if (this.isEditing) {
        return this.badgeInEditForm;
      }

      return this.badgeInAddForm;
    },
    helpText() {
      const placeholders = PLACEHOLDERS.map((placeholder) => `<code>%{${placeholder}}</code>`).join(
        ', ',
      );
      return sprintf(
        s__('Badges|Supported %{docsLinkStart}variables%{docsLinkEnd}: %{placeholders}'),
        {
          docsLinkEnd: '</a>',
          docsLinkStart: `<a href="${escape(this.docsUrl)}">`,
          placeholders,
        },
        false,
      );
    },
    renderedImageUrl() {
      return this.renderedBadge ? this.renderedBadge.renderedImageUrl : '';
    },
    renderedLinkUrl() {
      return this.renderedBadge ? this.renderedBadge.renderedLinkUrl : '';
    },
    badgeImageUrlExample() {
      const exampleUrl =
        'https://example.gitlab.com/%{project_path}/badges/%{default_branch}/pipeline.svg';
      return sprintf(s__('Badges|Example: %{exampleUrl}'), {
        exampleUrl,
      });
    },
    cancelButtonType() {
      return this.isEditing ? 'button' : 'reset';
    },
    saveText() {
      return this.isEditing ? s__('Badges|Save changes') : s__('Badges|Add badge');
    },
  },
  watch: {
    'badge.linkUrl': function (value) {
      if (!value) {
        return;
      }

      this.debouncedPreview();
    },
    'badge.imageUrl': function (value) {
      if (!value) {
        return;
      }

      this.debouncedPreview();
    },
  },
  mounted() {
    // declared here to make it cancel-able
    this.debouncedPreview = debounce(function search() {
      this.renderBadge();
    }, badgePreviewDelayInMilliseconds);
  },
  methods: {
    ...mapActions(['addBadge', 'renderBadge', 'saveBadge', 'stopEditing', 'updateBadgeInForm']),
    onFormFieldsInput(fieldValues) {
      const badge = this.badge || createEmptyBadge();
      this.updateBadgeInForm({
        ...badge,
        ...fieldValues,
      });
    },
    onSubmit() {
      this.debouncedPreview.cancel();
      this.renderBadge();

      if (this.isEditing) {
        return this.saveBadge()
          .then(() => {
            createAlert({
              message: s__('Badges|Badge saved.'),
              variant: VARIANT_INFO,
            });
          })
          .catch((error) => {
            createAlert({
              message: s__(
                'Badges|Saving the badge failed, please check the entered URLs and try again.',
              ),
            });
            throw error;
          });
      }

      return this.addBadge()
        .then(() => {
          createAlert({
            message: s__('Badges|New badge added.'),
            variant: VARIANT_INFO,
          });
          this.wasValidated = false;
          this.$emit('close-add-form');
        })
        .catch((error) => {
          createAlert({
            message: s__('Badges|Failed to add new badge. Check the URLs, then try again.'),
          });
          throw error;
        });
    },
    closeForm() {
      this.$refs.form.reset();
      this.$emit('close-add-form');
    },
    handleCancel() {
      if (this.isEditing) {
        this.stopEditing();
      } else {
        this.closeForm();
      }
    },
  },
  PLACEHOLDERS,
  fields: {
    name: {
      label: s__('Badges|Name'),
      validators: [formValidators.required(s__('Badges|Badge name is required.'))],
      inputAttrs: {
        width: {
          lg: 'xl',
        },
      },
    },
    linkUrl: {
      label: s__('Badges|Link'),
      validators: [formValidators.required(s__('Badges|Badge link is required.'))],
      inputAttrs: {
        width: {
          lg: 'xl',
        },
      },
    },
    imageUrl: {
      label: s__('Badges|Badge image URL'),
      validators: [formValidators.required(s__('Badges|Badge image URL is required.'))],
      inputAttrs: {
        width: {
          lg: 'xl',
        },
      },
    },
  },
  formId: 'new-badge-form',
  i18n: {
    example: s__('Badges|Example: %{exampleUrl}'),
    supportedVariables: s__(
      'Badges|Supported %{docsLinkStart}variables%{docsLinkEnd}: %{placeholders}',
    ),
  },
  linkExampleUrl: 'https://example.gitlab.com/%{project_path}',
  imageExampleUrl:
    'https://example.gitlab.com/%{project_path}/badges/%{default_branch}/pipeline.svg',
};
</script>

<template>
  <gl-form :id="$options.formId">
    <gl-form-fields
      :values="badge"
      :form-id="$options.formId"
      :fields="$options.fields"
      @input="onFormFieldsInput"
      @submit="onSubmit"
    >
      <template #group(linkUrl)-label-description>
        <supported-placeholders />
      </template>

      <template #group(linkUrl)-description>
        <gl-sprintf :message="$options.i18n.example">
          <template #exampleUrl>{{ $options.linkExampleUrl }}</template>
        </gl-sprintf>
      </template>

      <template #group(imageUrl)-label-description>
        <supported-placeholders />
      </template>

      <template #group(imageUrl)-description>
        <gl-sprintf :message="$options.i18n.example">
          <template #exampleUrl>{{ $options.imageExampleUrl }}</template>
        </gl-sprintf>
      </template>
    </gl-form-fields>
    <div class="gl-mb-5">
      <p class="gl-mt-0 gl-mb-3 gl-font-bold gl-text-strong">
        {{ s__('Badges|Badge image preview') }}
      </p>
      <gl-loading-icon v-if="isRendering" size="sm" :inline="true" />
      <badge v-else-if="renderedBadge" :image-url="renderedImageUrl" :link-url="renderedLinkUrl" />
      <p v-else class="gl-text-subtle gl-m-0">
        {{ s__('Badges|No image to preview') }}
      </p>
    </div>
    <div v-if="!inModal" class="form-group" data-testid="action-buttons">
      <gl-button
        :loading="isSaving"
        type="submit"
        variant="confirm"
        category="primary"
        data-testid="add-badge-button"
        class="gl-mr-3"
      >
        {{ saveText }}
      </gl-button>
      <gl-button :type="cancelButtonType" @click="handleCancel">
        {{ __('Cancel') }}
      </gl-button>
    </div>
  </gl-form>
</template>
