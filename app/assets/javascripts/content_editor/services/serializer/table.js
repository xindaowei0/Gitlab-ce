import { uniq } from 'lodash';
import { renderTagClose, renderTagOpen } from '../serialization_helpers';

const tableMap = new WeakMap();

function getChildren(node) {
  const children = [];
  for (let i = 0; i < node.childCount; i += 1) {
    children.push(node.child(i));
  }
  return children;
}

function getRowsAndCells(t) {
  const cells = [];
  const rows = [];
  t.descendants((n) => {
    if (
      n.type.name === 'tableCell' ||
      n.type.name === 'tableHeader' ||
      n.type.name === 'taskItemCell'
    ) {
      cells.push(n);
      return false;
    }

    if (n.type.name === 'tableRow') {
      rows.push(n);
    }

    return true;
  });
  return { rows, cells };
}

function unsetIsInBlockTable(t) {
  tableMap.delete(t);

  const { rows, cells } = getRowsAndCells(t);
  rows.forEach((row) => tableMap.delete(row));
  cells.forEach((cell) => {
    tableMap.delete(cell);
    if (cell.childCount) tableMap.delete(cell.child(0));
  });
}

function cellTypesOkayForMarkdown(cellTypes, validCellType) {
  return cellTypes.every((type) => type === validCellType || type === 'taskItemCell');
}

export function shouldRenderHTMLTable(t) {
  const { rows, cells } = getRowsAndCells(t);

  const cellChildCount = Math.max(...cells.map((cell) => cell.childCount));
  const maxColspan = Math.max(...cells.map((cell) => cell.attrs.colspan));
  const maxRowspan = Math.max(...cells.map((cell) => cell.attrs.rowspan));

  const rowChildren = rows.map((row) => uniq(getChildren(row).map((cell) => cell.type.name)));
  const cellTypesInFirstRow = rowChildren[0];
  const cellTypesInOtherRows = uniq(
    rowChildren.slice(1).map(([type]) => (type === 'taskItemCell' ? 'tableCell' : type)),
  );

  // If the first row has only headers/task item cells, and the remaining rows have only
  // table cells/task items, we might be able to render a Markdown table. If not, force HTML.
  if (
    !cellTypesOkayForMarkdown(cellTypesInFirstRow, 'tableHeader') ||
    !cellTypesOkayForMarkdown(cellTypesInOtherRows, 'tableCell')
  ) {
    return true;
  }

  if (cellChildCount === 1 && maxColspan === 1 && maxRowspan === 1) {
    // If all cells contain only one paragraph each and no rowspan/colspan greater than 1,
    // or if they are a task item cell (no contents), we can render a Markdown table.
    const childrenTypes = uniq(
      cells.map((cell) =>
        cell.type.name === 'taskItemCell' ? cell.type.name : cell.child(0).type.name,
      ),
    );
    if (cellTypesOkayForMarkdown(childrenTypes, 'paragraph')) {
      return false;
    }
  }

  return true;
}

export function isInBlockTable(node) {
  return tableMap.get(node);
}

export function isInTable(node) {
  return tableMap.has(node);
}

function setIsInBlockTable(t, value) {
  tableMap.set(t, value);

  const { rows, cells } = getRowsAndCells(t);
  rows.forEach((row) => tableMap.set(row, value));
  cells.forEach((cell) => {
    tableMap.set(cell, value);
    if (cell.childCount && cell.child(0).type.name === 'paragraph')
      tableMap.set(cell.child(0), value);
  });
}

function table(state, node) {
  state.flushClose();
  setIsInBlockTable(node, shouldRenderHTMLTable(node));

  if (isInBlockTable(node)) renderTagOpen(state, 'table');

  state.renderContent(node);

  if (isInBlockTable(node)) renderTagClose(state, 'table');

  // ensure at least one blank line after any table
  state.closeBlock(node);
  state.flushClose();

  unsetIsInBlockTable(node);
}

export default table;
