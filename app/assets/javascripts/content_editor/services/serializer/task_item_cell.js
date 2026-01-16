import { omit } from 'lodash';
import { renderTagClose, renderTagOpen } from '../serialization_helpers';
import { isInBlockTable } from './table';

export default function taskItemCell(state, node) {
  if (isInBlockTable(node)) {
    renderTagOpen(
      state,
      node.attrs.tableCellKind,
      omit(node.attrs, 'checked', 'inapplicable', 'tableCellKind'),
    );
    renderTagOpen(state, 'input', {
      type: 'checkbox',
      class: 'task-list-item-checkbox',
      checked: node.attrs.checked,
      'data-inapplicable': node.attrs.inapplicable,
    });
    renderTagClose(state, node.attrs.tableCellKind);
  } else {
    let symbol = ' ';
    if (node.attrs.inapplicable) symbol = '~';
    else if (node.attrs.checked) symbol = 'x';

    state.write(`[${symbol}]`);
  }
}
