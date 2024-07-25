import { serialize, builders, source, serializeWithOptions } from '../../serialization_utils';

const { paragraph, bold } = builders;

it('correctly serializes bold', () => {
  expect(serialize(paragraph(bold('bold')))).toBe('**bold**');
});

it.each`
  boldStyle
  ${'**'}
  ${'__'}
`('correctly serializes bold with sourcemap including $boldStyle', ({ boldStyle }) => {
  const sourceMarkdown = source(`${boldStyle}bolded\ncontent${boldStyle}`);

  // whitespace is preserved
  expect(serialize(paragraph(bold(sourceMarkdown, 'bolded content')))).toBe(
    `${boldStyle}bolded\ncontent${boldStyle}`,
  );

  expect(
    serializeWithOptions(
      { pristineDoc: paragraph(bold(sourceMarkdown, 'bolded content')) },
      paragraph(bold(sourceMarkdown, 'new content')),
    ),
  ).toBe(`${boldStyle}new content${boldStyle}`);
});
