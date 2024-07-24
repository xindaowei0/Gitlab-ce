import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { horizontalRule } = builders;

it('correctly serializes horizontal rule', () => {
  expect(serialize(horizontalRule(), horizontalRule(), horizontalRule())).toBe(
    `
---

---

---
      `.trim(),
  );
});
