import { serialize, builders } from '../../serialization_utils';

const { paragraph, emoji, code } = builders;

it('correctly serializes emoji', () => {
  expect(serialize(paragraph(emoji({ name: 'dog' })))).toBe(':dog:');
});

it('correctly serializes emoji in a code block', () => {
  expect(serialize(paragraph(code(emoji({ name: 'dog' }))))).toBe('`:dog:`');
});
