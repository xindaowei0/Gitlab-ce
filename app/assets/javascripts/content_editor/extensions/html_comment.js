import { Node } from '@tiptap/core';
import { VueNodeViewRenderer } from '@tiptap/vue-2';
import HTMLCommentWrapper from '../components/wrappers/html_comment.vue';

export const commentInputRegex = /^<!--[\s\n]$/;

export default Node.create({
  name: 'htmlComment',
  group: 'block',
  code: true,
  isolating: true,
  defining: true,
  selectable: true,

  addAttributes() {
    return {
      description: {
        default: null,
        parseHTML(element) {
          return (
            element.textContent.replace(/&#x([0-9A-F]{2,4});/gi, (_, code) =>
              String.fromCharCode(parseInt(code, 16)),
            ) || ' '
          ).trim();
        },
      },
    };
  },

  parseHTML() {
    return [{ tag: 'comment' }];
  },

  addNodeView() {
    return VueNodeViewRenderer(HTMLCommentWrapper);
  },
});
