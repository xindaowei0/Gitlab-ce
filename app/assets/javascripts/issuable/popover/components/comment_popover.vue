<script>
import { GlAvatar, GlPopover } from '@gitlab/ui';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { TYPENAME_NOTE } from '~/graphql_shared/constants';
import SafeHtml from '~/vue_shared/directives/safe_html';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import noteQuery from '../queries/note.query.graphql';
import { renderGFM } from '../../../behaviors/markdown/render_gfm';

export default {
  safeHtmlConfig: { ADD_TAGS: ['gl-emoji'] },
  components: {
    GlAvatar,
    GlPopover,
  },
  directives: {
    SafeHtml,
  },
  mixins: [timeagoMixin],
  props: {
    target: {
      type: HTMLAnchorElement,
      required: true,
    },
  },
  apollo: {
    note: {
      skip() {
        return !this.noteId; // || this.isSyntheticNote;
      },
      query: noteQuery,
      variables() {
        return {
          id: convertToGraphQLId(TYPENAME_NOTE, this.noteId),
        };
      },
      result(result) {
        if (result?.errors?.length > 0) {
          this.fallback(result.errors[0].message);
        }

        if (!result?.data?.note) {
          this.fallback();
        }

        return result.data.note;
      },
      error(error) {
        this.fallback(error);
      },
    },
  },
  data() {
    return {
      note: null,
    };
  },
  computed: {
    urlHash() {
      return this.target.href.split('#')[1] || '';
    },
    noteId() {
      const [, noteId] = this.urlHash.match(/note_([0-9]+)/) || [];
      return noteId || '';
    },
    author() {
      return this.note?.author;
    },
    noteCreatedAt() {
      return this.timeFormatted(this.note?.createdAt);
    },
    noteText() {
      return this.note?.bodyFirstLineHtml;
    },
  },
  methods: {
    renderGFM() {
      renderGFM(this.$refs.gfm);
    },
    fallback() {
      throw new Error('uhoh');
    },
  },
};
</script>

<template>
  <gl-popover :target="target" boundary="viewport" show @shown="renderGFM">
    <div v-if="author" class="gl-flex gl-align-items-center gl-text-secondary gl-gap-2">
      <gl-avatar :src="author.avatarUrl" :size="16" />
      <div class="gl-text-sm">{{ author.name }}</div>
      <div class="gl-text-sm">{{ noteCreatedAt }}</div>
    </div>
    <div ref="gfmContent" v-safe-html:[$options.safeHtmlConfig]="noteText" class="md gl-mt-2"></div>
  </gl-popover>
</template>
