<script>
import { GlFormInput, GlModal } from '@gitlab/ui';
import { __ } from '~/locale';
import NoteSignedOutWidget from './note_signed_out_widget.vue';

export default {
  name: 'ReplyPlaceholder',
  components: {
    GlFormInput,
    GlModal,
    NoteSignedOutWidget,
  },
  props: {
    placeholderText: {
      type: String,
      required: false,
      default: __('Reply…'),
    },
    labelText: {
      type: String,
      required: false,
      default: __('Reply to comment'),
    },
    isLoggedIn: {
      type: Boolean,
      required: true,
    },
    signInLink: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      showModal: false,
    };
  },
  methods: {
    handleFocus() {
      if (!this.isLoggedIn) {
        this.showModal = true;
      } else {
        this.$emit('focus');
      }
    },
    redirectToSignIn() {
      window.location.href = this.signInLink;
    },
    hideModal() {
      this.showModal = false;
    },
  },
};
</script>

<template>
  <div>
    <gl-form-input
      class="reply-placeholder-input-field js-discussion-reply-field-placeholder"
      data-testid="discussion-reply-tab"
      :placeholder="placeholderText"
      :aria-label="labelText"
      @focus="handleFocus"
    />
    <gl-modal
      v-if="!isLoggedIn"
      :visible="showModal"
      :title="__('Sign in required')"
      size="sm"
      :ok-title="__('Sign in')"
      :cancel-title="__('Cancel')"
      @ok="redirectToSignIn"
      @cancel="hideModal"
      @close="hideModal"
    >
      {{ __('Please sign in to reply to this discussion.') }}
    </gl-modal>
    <note-signed-out-widget v-if="!isLoggedIn" />
  </div>
</template>

<style>
</style>
