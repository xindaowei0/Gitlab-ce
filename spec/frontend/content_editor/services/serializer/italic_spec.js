import { serialize, builders, source, serializeWithOptions } from '../../serialization_utils';

const { paragraph, italic } = builders;

it('correctly serializes italics', () => {
  expect(serialize(paragraph(italic('italics')))).toBe('_italics_');
});

it.each`
  italicStyle
  ${'*'}
  ${'_'}
`('correctly serializes italic with sourcemap including $italicStyle', ({ italicStyle }) => {
  const sourceMarkdown = source(`${italicStyle}italic\ncontent${italicStyle}`);

  // whitespace is preserved
  expect(serialize(paragraph(italic(sourceMarkdown, 'italic content')))).toBe(
    `${italicStyle}italic\ncontent${italicStyle}`,
  );

  expect(
    serializeWithOptions(
      { pristineDoc: paragraph(italic(sourceMarkdown, 'italic content')) },
      paragraph(italic(sourceMarkdown, 'new content')),
    ),
  ).toBe(`${italicStyle}new content${italicStyle}`);
});
