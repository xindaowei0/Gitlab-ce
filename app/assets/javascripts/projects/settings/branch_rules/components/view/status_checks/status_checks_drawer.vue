<script>
import { GlDrawer } from '@gitlab/ui';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { I18N } from '../constants';
import StatusChecksForm from './status_checks_form.vue';

export default {
  DRAWER_Z_INDEX,
  name: 'StatusChecksDrawer',
  i18n: I18N,
  components: {
    GlDrawer,
    StatusChecksForm,
  },
  props: {
    selectedStatusCheck: {
      type: Object,
      required: false,
      default: () => null,
    },
    isOpen: {
      type: Boolean,
      required: false,
      default: false,
    },
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
    serverValidationErrors: {
      type: Array,
      required: false,
      default: () => [],
    },
  },

  computed: {
    getDrawerHeaderHeight() {
      return getContentWrapperHeight();
    },
  },
  methods: {
    saveChanges(statusCheck) {
      this.$emit('save', statusCheck, this.selectedStatusCheck ? 'edit' : 'create');
    },
  },
};
</script>

<template>
  <gl-drawer
    :header-height="getDrawerHeaderHeight"
    :z-index="$options.DRAWER_Z_INDEX"
    :open="isOpen"
    v-on="$listeners"
  >
    <template #title>
      <h2 class="gl-mt-0 gl-text-size-h2">
        {{ selectedStatusCheck ? $options.i18n.editStatusCheck : $options.i18n.addStatusCheck }}
      </h2>
    </template>

    <template #default>
      <status-checks-form
        :status-check="selectedStatusCheck"
        :is-loading="isLoading"
        :server-validation-errors="serverValidationErrors"
        data-testid="status-checks-form"
        @save="saveChanges"
        @close="$emit('close')"
      />
    </template>
  </gl-drawer>
</template>
