import { serialize, builders } from '../../serialization_utils';

const { table, tableRow, tableCell, tableHeader, taskItemCell, paragraph: p } = builders;

it('correctly serializes a task item cell in a table', () => {
  expect(
    serialize(
      table(
        tableRow(tableHeader(p('header')), tableHeader(p('header'))),
        tableRow(taskItemCell(), tableCell(p('content'))),
      ),
    ).trim(),
  ).toBe(
    `
| header | header |
|--------|--------|
| [ ] | content |
    `.trim(),
  );
});

it('correctly serializes a checked task item cell in a table', () => {
  expect(
    serialize(
      table(
        tableRow(tableHeader(p('header')), tableHeader(p('header'))),
        tableRow(taskItemCell({ checked: true }), tableCell(p('content'))),
      ),
    ).trim(),
  ).toBe(
    `
| header | header |
|--------|--------|
| [x] | content |
    `.trim(),
  );
});

it('correctly serializes an inapplicable task item cell in a table', () => {
  expect(
    serialize(
      table(
        tableRow(tableHeader(p('header')), tableHeader(p('header'))),
        tableRow(taskItemCell({ inapplicable: true }), tableCell(p('content'))),
      ),
    ).trim(),
  ).toBe(
    `
| header | header |
|--------|--------|
| [~] | content |
    `.trim(),
  );
});
