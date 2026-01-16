import { TableCell } from '@tiptap/extension-table-cell';
import { __, sprintf } from '~/locale';
import { PARSE_HTML_PRIORITY_HIGHEST } from '../constants';

function getColumnHeaderText(doc, pos) {
  const resolvedPos = doc.resolve(pos);
  const row = resolvedPos.parent;
  const table = resolvedPos.node(resolvedPos.depth - 1);

  if (table.type.name !== 'table') return null;

  let columnIndex = null;
  row.forEach((child, _, index) => {
    if (child === resolvedPos.nodeAfter) {
      columnIndex = index;
    }
  });

  if (columnIndex === null) return null;

  const firstRow = table.child(0);
  if (!firstRow) return null;

  const headerCell = firstRow.child(columnIndex);
  if (!headerCell) return null;

  let headerText = '';
  headerCell.forEach((node) => {
    if (node.type.name === 'paragraph') {
      headerText = node.textContent;
    }
  });

  return headerText;
}

export default TableCell.extend({
  name: 'taskItemCell',

  content: '',

  addOptions() {
    return {
      ...this.parent?.(),
      nested: true,
      HTMLAttributes: { dir: 'auto' },
    };
  },

  addAttributes() {
    return {
      ...this.parent?.(),
      align: {
        default: 'left',
        parseHTML: (element) => element.getAttribute('align') || element.style.textAlign || 'left',
        renderHTML: () => '',
      },
      checked: {
        default: false,
        parseHTML: (element) => {
          const checkbox = element.querySelector('input[type=checkbox].task-list-item-checkbox');

          return checkbox?.checked;
        },
        renderHTML: (attributes) => attributes.checked && { 'data-checked': true },
        keepOnSplit: false,
      },
      inapplicable: {
        default: false,
        parseHTML: (element) => {
          const checkbox = element.querySelector('input[type=checkbox].task-list-item-checkbox');

          return typeof checkbox?.dataset.inapplicable !== 'undefined';
        },
        keepOnSplit: false,
      },
      tableCellKind: {
        default: 'TD',
        parseHTML: (element) => {
          return element.tagName;
        },
      },
    };
  },

  parseHTML() {
    return [
      {
        tag: 'th.task-table-item, td.task-table-item',
        priority: PARSE_HTML_PRIORITY_HIGHEST,
      },
    ];
  },

  addNodeView() {
    // This NodeView is based on extension-task-item's; that one is too specific to lists,
    // so we must reimplement.

    return ({ node, HTMLAttributes, getPos, editor }) => {
      const tableCell = document.createElement(node.attrs.tableCellKind);
      const checkbox = document.createElement('input');
      const content = document.createElement('div');

      const updateA11Y = () => {
        if (typeof getPos !== 'function') return;

        const pos = getPos();
        const headerText = getColumnHeaderText(editor.state.doc, pos);

        if (headerText) {
          checkbox.setAttribute(
            'aria-label',
            sprintf(__('Check option in column "%{column}"'), {
              column: headerText,
            }),
          );
        } else {
          checkbox.setAttribute('aria-label', __('Check option'));
        }
      };

      updateA11Y();

      tableCell.contentEditable = 'false';
      tableCell.rowspan = '1';
      tableCell.colspan = '1';
      tableCell.align = node.attrs.align || 'left';
      tableCell.dir = 'auto';
      tableCell.class = 'gl-relative !gl-m-0 !gl-p-0';
      checkbox.type = 'checkbox';

      // Below is verbatim from extension-task-item.

      checkbox.addEventListener('mousedown', (event) => event.preventDefault());
      checkbox.addEventListener('change', (event) => {
        // if the editor isn’t editable and we don't have a handler for
        // readonly checks we have to undo the latest change
        if (!editor.isEditable && !this.options.onReadOnlyChecked) {
          checkbox.checked = !checkbox.checked;

          return;
        }

        const { checked } = event.target;

        if (editor.isEditable && typeof getPos === 'function') {
          editor
            .chain()
            .focus(undefined, { scrollIntoView: false })
            .command(({ tr }) => {
              const position = getPos();

              if (typeof position !== 'number') {
                return false;
              }
              const currentNode = tr.doc.nodeAt(position);

              tr.setNodeMarkup(position, undefined, {
                ...currentNode?.attrs,
                checked,
              });

              return true;
            })
            .run();
        }
        if (!editor.isEditable && this.options.onReadOnlyChecked) {
          // Reset state if onReadOnlyChecked returns false
          if (!this.options.onReadOnlyChecked(node, checked)) {
            checkbox.checked = !checkbox.checked;
          }
        }
      });

      // Above is verbatim from extension-task-item.

      tableCell.dataset.checked = node.attrs.checked;
      checkbox.checked = node.attrs.checked;
      if (node.attrs.inapplicable) {
        checkbox.disabled = true;
      }

      tableCell.append(checkbox, content);

      Object.entries(HTMLAttributes).forEach(([key, value]) => {
        tableCell.setAttribute(key, value);
      });

      return {
        dom: tableCell,
        contentDOM: content,
        update: (updatedNode) => {
          if (updatedNode.type !== this.type) return false;

          tableCell.dataset.checked = updatedNode.attrs.checked;
          checkbox.checked = updatedNode.attrs.checked;
          updateA11Y();

          return true;
        },
      };
    };
  },
});
