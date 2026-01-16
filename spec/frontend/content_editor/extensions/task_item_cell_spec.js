import { builders } from 'prosemirror-test-builder';
import Bold from '@tiptap/extension-bold';
import Table from '~/content_editor/extensions/table';
import TableCell from '~/content_editor/extensions/table_cell';
import TaskItemCell from '~/content_editor/extensions/task_item_cell';
import TableRow from '~/content_editor/extensions/table_row';
import TableHeader from '~/content_editor/extensions/table_header';
import { createTestEditor } from '../test_utils';

describe('content_editor/extensions/task_item_cell', () => {
  let tiptapEditor;
  let doc;
  let p;
  let bold;
  let table;
  let tableCell;
  let taskItemCell;
  let tableHeader;
  let tableRow;

  beforeEach(() => {
    tiptapEditor = createTestEditor({
      extensions: [Bold, Table, TableCell, TaskItemCell, TableRow, TableHeader],
    });

    ({
      doc,
      paragraph: p,
      bold,
      table,
      tableCell,
      taskItemCell,
      tableHeader,
      tableRow,
    } = builders(tiptapEditor.schema));
  });

  it('renders a task item cell in the table', () => {
    const initialDoc = doc(
      table(
        { isMarkdown: true },
        tableRow(tableHeader(p('This is')), tableHeader(p('a table'))),
        tableRow(tableCell(p('this is')), taskItemCell()),
      ),
    );

    tiptapEditor.commands.setContent(initialDoc.toJSON());

    expect(tiptapEditor.view.dom.querySelector('td[data-checked]')).toMatchInlineSnapshot(`
<td
  align="left"
  class="selectedCell"
  colspan="1"
  colwidth="null"
  data-checked="false"
  dir="auto"
  inapplicable="false"
  rowspan="1"
  tablecellkind="TD"
>
  <input
    aria-label="Check option in column "a table""
    type="checkbox"
  />
  <div />
</td>
`);
  });

  it('sets aria-label with column header text', () => {
    const initialDoc = doc(
      table(
        { isMarkdown: true },
        tableRow(
          tableHeader(p('Emoji')),
          tableHeader(p('Status ', bold('(important)'))),
          tableHeader(p('Task')),
        ),
        tableRow(tableCell(p('🐰')), taskItemCell(), tableCell(p('Do something'))),
      ),
    );

    tiptapEditor.commands.setContent(initialDoc.toJSON());

    const checkbox = tiptapEditor.view.dom.querySelector('input[type="checkbox"]');

    const ariaLabel = checkbox.getAttribute('aria-label');
    expect(ariaLabel).toBe('Check option in column "Status (important)"');
  });

  it('sets aria-label to default when no header text is available', () => {
    const initialDoc = doc(
      table(
        tableRow(tableHeader(p('')), tableHeader(p('Header'))),
        tableRow(taskItemCell(), tableCell(p('content'))),
      ),
    );

    tiptapEditor.commands.setContent(initialDoc.toJSON());

    const checkbox = tiptapEditor.view.dom.querySelector('input[type="checkbox"]');
    expect(checkbox.getAttribute('aria-label')).toBe('Check option');
  });

  describe('when parsing HTML', () => {
    it('parses a table cell with task-table-item class as taskItemCell', () => {
      const html = `
        <table>
          <tr>
            <td class="task-table-item">
              <input type="checkbox" class="task-list-item-checkbox" />
            </td>
          </tr>
        </table>
      `;

      tiptapEditor.commands.setContent(html);

      const parsedDoc = tiptapEditor.getJSON();
      const tableNode = parsedDoc.content[0];
      const tableRowNode = tableNode.content[0];
      const taskItemCellNode = tableRowNode.content[0];

      expect(taskItemCellNode.type).toBe('taskItemCell');
    });

    it('parses a checked task item cell', () => {
      const html = `
        <table>
          <tr>
            <td class="task-table-item">
              <input type="checkbox" class="task-list-item-checkbox" checked />
            </td>
          </tr>
        </table>
      `;

      tiptapEditor.commands.setContent(html);

      const parsedDoc = tiptapEditor.getJSON();
      const tableNode = parsedDoc.content[0];
      const tableRowNode = tableNode.content[0];
      const taskItemCellNode = tableRowNode.content[0];

      expect(taskItemCellNode.type).toBe('taskItemCell');
      expect(taskItemCellNode.attrs.checked).toBe(true);
    });

    it('parses an inapplicable task item cell', () => {
      const html = `
        <table>
          <tr>
            <td class="task-table-item">
              <input type="checkbox" class="task-list-item-checkbox" data-inapplicable disabled />
            </td>
          </tr>
        </table>
      `;

      tiptapEditor.commands.setContent(html);

      const parsedDoc = tiptapEditor.getJSON();
      const tableNode = parsedDoc.content[0];
      const tableRowNode = tableNode.content[0];
      const taskItemCellNode = tableRowNode.content[0];

      expect(taskItemCellNode.type).toBe('taskItemCell');
      expect(taskItemCellNode.attrs.inapplicable).toBe(true);
    });

    it('parses a table header with task-table-item class as taskItemCell with TH kind', () => {
      const html = `
        <table>
          <tr>
            <th class="task-table-item">
              <input type="checkbox" class="task-list-item-checkbox" />
            </th>
          </tr>
        </table>
      `;

      tiptapEditor.commands.setContent(html);

      const parsedDoc = tiptapEditor.getJSON();
      const tableNode = parsedDoc.content[0];
      const tableRowNode = tableNode.content[0];
      const taskItemCellNode = tableRowNode.content[0];

      expect(taskItemCellNode.type).toBe('taskItemCell');
      expect(taskItemCellNode.attrs.tableCellKind).toBe('TH');
    });
  });
});
