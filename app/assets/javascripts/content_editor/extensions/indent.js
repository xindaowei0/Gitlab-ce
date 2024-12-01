import { Extension } from '@tiptap/core';
import { Plugin, PluginKey, TextSelection } from '@tiptap/pm/state';

const INDENT_SPACES = '\u00a0\u00a0\u00a0\u00a0';

export default Extension.create({
  name: 'indent',

  addProseMirrorPlugins() {
    return [
      new Plugin({
        key: new PluginKey('indent'),
        props: {
          handleKeyDown: (view, event) => {
            if (event.key !== 'Tab') return false;

            event.preventDefault();

            const { state, dispatch } = view;
            const {
              tr,
              schema,
              selection: { $from, from, to },
              doc,
            } = state;

            let dispatchAction;
            if (event.shiftKey && $from) {
              // outdent
              const afterSelection = $from.nodeAfter?.text?.match(/^[^\S\n]*/)[0] || '';
              const beforeSelection = $from.nodeBefore?.text || '';

              const lineContent = doc.textBetween($from.before() || 0, $from.after() || 0);
              const beforeText = lineContent?.trim() ? lineContent.match(/^(\s*)(?=\S)/)[0] : '';

              let range;
              if (afterSelection.length && !beforeSelection.trim().length) {
                range = [from, Math.min(INDENT_SPACES.length, afterSelection.length) + from];
              } else if (!beforeSelection.trim().length) {
                range = [from - Math.min(INDENT_SPACES.length, beforeSelection.length), from];
              } else if (beforeText.length) {
                const firstTextPos = lineContent.match(/\S/).index;
                range = [
                  $from.before(),
                  1 + Math.min(INDENT_SPACES.length, firstTextPos) + $from.before(),
                ];
              }

              dispatchAction = range ? tr.deleteRange(...range) : null;
            } else {
              // indent
              dispatchAction = tr.insert(from, schema.text(INDENT_SPACES));

              if (from !== to) {
                const newSelection = TextSelection.create(tr.doc, from, to + INDENT_SPACES.length);

                dispatchAction = tr.setSelection(newSelection);
              }
            }

            if (dispatchAction) {
              dispatch(dispatchAction);
              return true;
            }
            return false;
          },
        },
      }),
    ];
  },
});
