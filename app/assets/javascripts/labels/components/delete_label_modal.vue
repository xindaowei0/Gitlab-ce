<script>
import { GlModal, GlSprintf, GlButton } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import axios from '~/lib/utils/axios_utils';
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import eventHub, {
  EVENT_OPEN_DELETE_LABEL_MODAL,
  EVENT_DELETE_LABEL_MODAL_SUCCESS,
} from '../event_hub';

export default {
  components: {
    GlModal,
    GlSprintf,
    GlButton,
  },
  props: {
    remoteDestroy: {
      type: Boolean,
      required: false,
    },
  },
  data() {
    return {
      labelId: '',
      labelName: '',
      subjectName: '',
      destroyPath: '',
      modalId: uniqueId('modal-delete-label-'),
    };
  },
  mounted() {
    eventHub.$on(
      EVENT_OPEN_DELETE_LABEL_MODAL,
      ({ labelId, labelName, subjectName, destroyPath }) => {
        this.labelId = labelId;
        this.labelName = labelName;
        this.subjectName = subjectName;
        this.destroyPath = destroyPath;
        this.openModal();
      },
    );
  },
  methods: {
    openModal() {
      this.$refs.modal.show();
    },
    closeModal() {
      this.$refs.modal.hide();
    },
    deleteThroughAjax(event) {
      event.preventDefault();
      event.stopPropagation();

      axios
        .delete(`${this.destroyPath}.js`)
        .then(() => {
          eventHub.$emit(EVENT_DELETE_LABEL_MODAL_SUCCESS, this.labelId);
        })
        .catch((e) => {
          Sentry.captureException(e);
          createAlert({
            message: __('Failed to delete label'),
          });
        })
        .finally(() => {
          this.closeModal();
        });
    },
  },
};
</script>

<template>
  <gl-modal ref="modal" :modal-id="modalId">
    <template #modal-title>
      <gl-sprintf :message="__('Delete label: %{labelName}')">
        <template #labelName>
          {{ labelName }}
        </template>
      </gl-sprintf>
    </template>
    <gl-sprintf
      v-if="subjectName"
      :message="
        __('%{labelName} will be permanently deleted from %{subjectName}. This cannot be undone.')
      "
    >
      <template #labelName>
        <strong>{{ labelName }}</strong>
      </template>
      <template #subjectName>{{ subjectName }}</template>
    </gl-sprintf>
    <gl-sprintf
      v-else
      :message="__('%{labelName} will be permanently deleted. This cannot be undone.')"
    >
      <template #labelName>
        <strong>{{ labelName }}</strong>
      </template>
    </gl-sprintf>
    <template #modal-footer>
      <gl-button category="secondary" @click="closeModal">{{ __('Cancel') }}</gl-button>
      <gl-button
        category="primary"
        variant="danger"
        :href="destroyPath"
        data-method="delete"
        data-testid="delete-button"
        v-on="remoteDestroy ? { click: deleteThroughAjax } : {}"
        >{{ __('Delete label') }}</gl-button
      >
    </template>
  </gl-modal>
</template>
