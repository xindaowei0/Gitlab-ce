import { serialize, builders, source } from '../../serialization_utils';

const { paragraph, strike } = builders;

it('correctly serializes strikethrough', () => {
  expect(serialize(paragraph(strike('deleted content')))).toBe('~~deleted content~~');
});

it.each`
  attrs                          | tagName
  ${{ sourceTagName: 's' }}      | ${'s'}
  ${{ sourceTagName: 'strike' }} | ${'strike'}
  ${{ sourceTagName: 'del' }}    | ${'del'}
  ${{ htmlTag: 's' }}            | ${'s'}
  ${{ htmlTag: 'strike' }}       | ${'strike'}
`('correctly serializes strikethrough with a attrs $attrs', ({ attrs, tagName }) => {
  expect(serialize(paragraph(strike(attrs, 'deleted content')))).toBe(
    `<${tagName}>deleted content</${tagName}>`,
  );
});

it('correctly serializes strikethrough with sourcemap', () => {
  expect(serialize(paragraph(strike(source('~~deleted\ncontent~~'), 'deleted content')))).toBe(
    '~~deleted\ncontent~~',
  );
});
