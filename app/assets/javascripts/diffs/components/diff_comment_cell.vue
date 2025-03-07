<script>
// eslint-disable-next-line no-restricted-imports
import { mapActions } from 'vuex';
import { GlModal, GlButton } from '@gitlab/ui';
import { visitUrl } from '~/lib/utils/url_utility';
import { __ } from '~/locale';
import DiffDiscussionReply from './diff_discussion_reply.vue';
import DiffDiscussions from './diff_discussions.vue';
import DiffLineNoteForm from './diff_line_note_form.vue';

export default {
  components: {
    DiffDiscussions,
    DiffLineNoteForm,
    DiffDiscussionReply,
    GlModal,
    GlButton,
  },
  props: {
    line: {
      type: Object,
      required: true,
    },
    diffFileHash: {
      type: String,
      required: true,
    },
    helpPagePath: {
      type: String,
      required: false,
      default: '',
    },
    hasDraft: {
      type: Boolean,
      required: false,
      default: false,
    },
    lineRange: {
      type: Object,
      required: false,
      default: null,
    },
    linePosition: {
      type: String,
      required: false,
      default: '',
    },
  },
  data() {
    return {
      showLoginModal: false,
    };
  },
  computed: {
    signInPath() {
      return window.gon?.signin_path || '/users/sign_in';
    },
    modalTitle() {
      return __('Sign in required');
    },
    modalText() {
      return __('You need to sign in to comment on this merge request.');
    },
    signInButtonText() {
      return __('Sign in');
    },
    modalId() {
      return 'sign-in-modal';
    },
  },
  methods: {
    ...mapActions('diffs', ['showCommentForm']),

    showSignInModal() {
      if (document.activeElement) {
        document.activeElement.blur();
      }

      this.showLoginModal = true;
    },

    hideModal() {
      if (document.activeElement) {
        document.activeElement.blur();
      }

      this.showLoginModal = false;
    },

    goToSignIn() {
      if (document.activeElement) {
        document.activeElement.blur();
      }

      this.showLoginModal = false;
      setTimeout(() => {
        visitUrl(this.signInPath);
      }, 1);
    },
  },
};
</script>

<template>
  <div class="content">
    <diff-discussions
      v-if="line.renderDiscussion"
      :line="line"
      :discussions="line.discussions"
      :help-page-path="helpPagePath"
    />
    <diff-discussion-reply
      v-if="!hasDraft"
      :has-form="line.hasCommentForm"
      :render-reply-placeholder="Boolean(line.discussions.length)"
      @showNewDiscussionForm="showCommentForm({ lineCode: line.line_code, fileHash: diffFileHash })"
      @showSignInModal="showSignInModal"
    >
      <template #form>
        <diff-line-note-form
          :diff-file-hash="diffFileHash"
          :line="line"
          :range="lineRange"
          :note-target-line="line"
          :help-page-path="helpPagePath"
          :line-position="linePosition"
        />
      </template>
    </diff-discussion-reply>

    <gl-modal :modal-id="modalId" :visible="showLoginModal" :title="modalTitle" @hide="hideModal">
      <p>{{ modalText }}</p>
      <template #modal-footer>
        <gl-button
          variant="confirm"
          category="primary"
          data-testid="sign-in-button"
          @click="goToSignIn"
        >
          {{ signInButtonText }}
        </gl-button>
      </template>
    </gl-modal>
  </div>
</template>
