import { Table } from '@tiptap/extension-table';
import { debounce } from 'lodash';
import { VARIANT_WARNING } from '~/alert';
import { __ } from '~/locale';
import { getMarkdownSource } from '../services/markdown_sourcemap';
import { shouldRenderHTMLTable } from '../services/serialization_helpers';

let alertShown = false;
const onUpdate = debounce((editor, eventHub) => {
  if (alertShown) return;

  editor.state.doc.descendants((node) => {
    if (node.type.name === 'table' && node.attrs.isMarkdown && shouldRenderHTMLTable(node)) {
      eventHub.$emit('alert', {
        message: __(
          'Tables containing block elements (like lists or blockquotes) are not supported in Markdown. They will be rendered as HTML.',
        ),
        variant: VARIANT_WARNING,
      });

      alertShown = true;

      return false;
    }

    return true;
  });
}, 1000);

export default Table.extend({
  addOptions() {
    return {
      eventHub: null,
    };
  },

  addAttributes() {
    return {
      isMarkdown: {
        default: null,
        parseHTML: (element) => Boolean(getMarkdownSource(element)),
      },
    };
  },

  onUpdate({ editor }) {
    onUpdate(editor, this.options.eventHub);
  },
});
