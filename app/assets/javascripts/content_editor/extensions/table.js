import { Table } from '@tiptap/extension-table';
import { debounce } from 'lodash';
import { TextSelection } from '@tiptap/pm/state';
import { VARIANT_WARNING } from '~/alert';
import { __ } from '~/locale';
import { ALERT_EVENT } from '../constants';
import { getMarkdownSource } from '../services/markdown_source';
import { shouldRenderHTMLTable } from '../services/serializer/table';

function getTableNodeTypes(schema) {
  if (schema.cached.tableNodeTypes) {
    return schema.cached.tableNodeTypes;
  }

  const roles = {};

  Object.keys(schema.nodes).forEach((type) => {
    const nodeType = schema.nodes[type];

    // This is the override: check that type isn't 'taskItemCell'.
    // Otherwise it ends up overwriting 'tableCell' in the roles dictionary,
    // and becomes the default cell in newly created tables, which is Bad.
    if (nodeType.spec.tableRole && type !== 'taskItemCell') {
      roles[nodeType.spec.tableRole] = nodeType;
    }
  });

  // eslint-disable-next-line no-param-reassign
  schema.cached.tableNodeTypes = roles;

  return roles;
}

// Implements the same `createTable` as upstream, but we override `getTableNodeTypes`.
// eslint-disable-next-line max-params
function createTable(schema, rowsCount, colsCount, withHeaderRow) {
  const types = getTableNodeTypes(schema);
  const headerCells = [];
  const cells = [];

  for (let index = 0; index < colsCount; index += 1) {
    const cell = types.cell.createAndFill();

    if (cell) {
      cells.push(cell);
    }

    if (withHeaderRow) {
      const headerCell = types.header_cell.createAndFill();

      if (headerCell) {
        headerCells.push(headerCell);
      }
    }
  }

  const rows = [];

  for (let index = 0; index < rowsCount; index += 1) {
    rows.push(types.row.createChecked(null, withHeaderRow && index === 0 ? headerCells : cells));
  }

  return types.table.createChecked(null, rows);
}

export default Table.extend({
  addAttributes() {
    return {
      isMarkdown: {
        default: null,
        parseHTML: (element) => Boolean(getMarkdownSource(element)),
      },
    };
  },

  addCommands() {
    return {
      ...this.parent?.(),
      insertTable:
        ({ rows = 3, cols = 3, withHeaderRow = true } = {}) =>
        ({ tr, dispatch, editor }) => {
          // Implements the same as upstream, but we override `createTable`
          // so as to choose the correct node types.
          const node = createTable(editor.schema, rows, cols, withHeaderRow);

          if (dispatch) {
            const offset = tr.selection.from + 1;

            tr.replaceSelectionWith(node)
              .scrollIntoView()
              .setSelection(TextSelection.near(tr.doc.resolve(offset)));
          }

          return true;
        },
    };
  },

  onUpdate: debounce(function onUpdate({ editor }) {
    if (this.options.alertShown) return;

    editor.state.doc.descendants((node) => {
      if (node.type.name === 'table' && node.attrs.isMarkdown && shouldRenderHTMLTable(node)) {
        this.options.eventHub.$emit(ALERT_EVENT, {
          message: __(
            'Tables containing block elements (like multiple paragraphs, lists or blockquotes) are not supported in Markdown and will be converted to HTML.',
          ),
          variant: VARIANT_WARNING,
        });

        this.options.alertShown = true;

        return false;
      }

      return true;
    });
  }, 1000),
});
