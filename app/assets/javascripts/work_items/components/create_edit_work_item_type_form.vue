<script>
import { GlModal, GlFormGroup, GlFormInput, GlButton, GlIcon } from '@gitlab/ui';
import {
  ENTER_KEY,
  ARROW_DOWN_KEY,
  ARROW_UP_KEY,
  ARROW_LEFT_KEY,
  ARROW_RIGHT_KEY,
} from '~/lib/utils/keys';
import {
  WI_TYPE_ICON_SELECTION_SET_SCREEN_READER_TEXT_MAP,
  WORK_ITEM_ICON_OPTIONS as ICON_OPTIONS,
  NAME_TO_ICON_MAP,
} from '~/work_items/constants';
import createWorkItemTypeMutation from '~/work_items/graphql/create_work_item_type.mutation.graphql';
import updateWorkItemTypeMutation from '~/work_items/graphql/update_work_item_type.mutation.graphql';
import { s__ } from '~/locale';

export default {
  name: 'CreateEditWorkItemTypeForm',
  components: {
    GlModal,
    GlFormGroup,
    GlFormInput,
    GlButton,
    GlIcon,
  },
  props: {
    isVisible: {
      type: Boolean,
      required: true,
    },
    isEditMode: {
      type: Boolean,
      required: false,
      default: false,
    },
    workItemType: {
      type: Object,
      required: false,
      default: null,
    },
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  emits: ['save', 'cancel', 'close'],
  data() {
    return {
      form: {
        name: this.workItemType?.name || '',
        iconName: NAME_TO_ICON_MAP[this.workItemType?.name] || ICON_OPTIONS[0],
      },
      errors: {},
      isSubmitting: false,
    };
  },
  computed: {
    modalTitle() {
      return this.isEditMode ? s__('WorkItem|Edit type name and icon') : s__('WorkItem|New type');
    },
  },
  watch: {
    workItemType() {
      // Reinitialize form whenever the workItemType prop changes
      this.initializeForm();
    },
  },
  methods: {
    initializeForm() {
      if (this.isEditMode && this.workItemType) {
        this.form = {
          name: this.workItemType?.name,
          iconName: NAME_TO_ICON_MAP[this.workItemType?.name] || ICON_OPTIONS[0],
        };
      } else {
        this.form = {
          name: '',
          iconName: ICON_OPTIONS[0],
        };
      }
      this.errors = {};
    },
    validateForm() {
      const newErrors = {};

      if (!this.form.name.trim()) {
        newErrors.name = s__('WorkItem|Name is required');
      }

      this.errors = newErrors;
      return Object.keys(newErrors).length === 0;
    },
    async handleSubmit() {
      if (!this.validateForm()) {
        return;
      }

      this.isSubmitting = true;

      try {
        await this.$apollo.mutate({
          mutation: this.isEditMode ? updateWorkItemTypeMutation : createWorkItemTypeMutation,
          variables: {
            input: {
              name: this.form.name,
              iconName: this.form.iconName,
              ...(this.isEditMode && { id: this.workItemType?.id }),
            },
          },
          update: (cache, { data }) => {
            // Manually update cache here if needed
            // This runs after mutation succeeds
          },
        });

        this.$emit('close');
      } catch (error) {
        this.errors.form = error.message;
      } finally {
        this.isSubmitting = false;
      }
    },
    handleCancel() {
      this.initializeForm();
      this.$emit('close');
    },
    handleClose() {
      this.initializeForm();
      this.$emit('close');
    },
    onVisibilityChange(visible) {
      if (visible) {
        this.initializeForm();
      }
    },
    handleIconKeydown(event) {
      const currentIndex = ICON_OPTIONS.indexOf(this.form.iconName);
      let newIndex = currentIndex;

      if (event.key === ARROW_LEFT_KEY || event.key === ARROW_UP_KEY) {
        event.preventDefault();
        newIndex = currentIndex === 0 ? ICON_OPTIONS.length - 1 : currentIndex - 1;
        this.form.iconName = ICON_OPTIONS[newIndex];
        this.focusIcon(newIndex);
      } else if (event.key === ARROW_RIGHT_KEY || event.key === ARROW_DOWN_KEY) {
        event.preventDefault();
        newIndex = currentIndex === ICON_OPTIONS.length - 1 ? 0 : currentIndex + 1;
        this.form.iconName = ICON_OPTIONS[newIndex];
        this.focusIcon(newIndex);
      } else if (event.key === ' ' || event.key === ENTER_KEY) {
        event.preventDefault();
      }
    },
    focusIcon(index) {
      this.$nextTick(() => {
        const iconRefs = this.$refs[`icon-${ICON_OPTIONS[index]}`];
        if (iconRefs && iconRefs.length) {
          iconRefs[0].focus();
        }
      });
    },
  },
  WI_TYPE_ICON_SELECTION_SET_SCREEN_READER_TEXT_MAP,
  ICON_OPTIONS,
};
</script>

<template>
  <gl-modal
    :visible="isVisible"
    :title="modalTitle"
    size="sm"
    modal-id="create-edit-work-item-type-modal"
    @hidden="handleClose"
    @change="onVisibilityChange"
  >
    <form @submit.prevent="handleSubmit">
      <div v-if="errors.form" class="gl-mb-4" role="alert">
        <div class="gl-alert gl-alert-danger">
          <p class="gl-alert-message">{{ errors.form }}</p>
        </div>
      </div>

      <div class="gl-flex gl-gap-3">
        <gl-form-group
          :label="s__('WorkItem|Name')"
          label-for="work-item-type-name"
          :state="errors.name ? false : null"
          :invalid-feedback="errors.name"
          class="gl-mb-4 gl-flex-1"
        >
          <gl-form-input
            id="work-item-type-name"
            v-model="form.name"
            :maxlength="48"
            :placeholder="s__('WorkItem|Bug')"
            :state="errors.name ? false : null"
            data-testid="work-item-type-name-input"
            autocomplete="off"
          />
        </gl-form-group>
      </div>

      <gl-form-group class="gl-mb-4">
        <template #label>
          <span id="icon-selection-legend">
            {{ s__('WorkItem|Icon') }}
            <span aria-hidden="true">*</span>
            <span class="gl-sr-only">{{ s__('WorkItem|required') }}</span>
          </span>
        </template>
        <div
          id="work-item-type-icon"
          class="icon-selection-set gl-flex gl-flex-wrap gl-gap-3"
          role="radiogroup"
          aria-labelledby="icon-selection-legend"
          :aria-roledescription="s__('WorkItem|icon picker')"
          @keydown="handleIconKeydown"
        >
          <div aria-live="polite" aria-atomic="true" class="gl-sr-only">
            {{ $options.WI_TYPE_ICON_SELECTION_SET_SCREEN_READER_TEXT_MAP[form.iconName] }}
          </div>
          <label
            v-for="iconOption in $options.ICON_OPTIONS"
            :ref="`icon-${iconOption}`"
            :key="iconOption"
            class="gl-flex gl-cursor-pointer gl-items-center gl-rounded-lg gl-p-3 gl-transition-colors"
            :class="form.iconName === iconOption ? 'selected-icon' : ''"
            :style="
              form.iconName === iconOption
                ? { backgroundColor: 'var(--gl-control-background-color-selected-default)' }
                : { backgroundColor: 'var(--gl-control-background-color-default)' }
            "
            :aria-label="$options.WI_TYPE_ICON_SELECTION_SET_SCREEN_READER_TEXT_MAP[iconOption]"
            role="radio"
            :aria-checked="form.iconName === iconOption"
            :tabindex="form.iconName === iconOption ? 0 : -1"
            @click="form.iconName = iconOption"
          >
            <input
              type="radio"
              :value="iconOption"
              :checked="form.iconName === iconOption"
              class="gl-sr-only"
              name="work-item-icon"
            />
            <gl-icon
              :name="iconOption"
              :size="16"
              :style="form.iconName === iconOption ? { filter: 'invert(1)' } : {}"
            />
          </label>
        </div>
      </gl-form-group>
    </form>

    <template #modal-footer>
      <gl-button data-testid="work-item-type-cancel-button" @click="handleCancel">
        {{ s__('WorkItem|Cancel') }}
      </gl-button>
      <gl-button
        variant="confirm"
        :loading="isSubmitting || isLoading"
        data-testid="work-item-type-submit-button"
        @click="handleSubmit"
      >
        {{ s__('WorkItem|Save') }}
      </gl-button>
    </template>
  </gl-modal>
</template>
