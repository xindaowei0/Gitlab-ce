import {
  serialize,
  builders,
  source,
  text,
  sourceTag,
  serializeWithOptions,
} from '../../serialization_utils';

const { paragraph, link } = builders;

it('escapes < and > in a paragraph', () => {
  expect(
    serialize(paragraph(text("some prose: <this> and </this> looks like code, but isn't"))),
  ).toBe("some prose: \\<this\\> and \\</this\\> looks like code, but isn't");
});

it('correctly serializes a paragraph as markdown', () => {
  const sourceMarkdown = source('some prose', 'p');
  expect(serialize(paragraph(sourceMarkdown, 'some prose'))).toBe('some prose');

  expect(
    serializeWithOptions(
      { pristineDoc: paragraph(sourceMarkdown, 'some prose') },
      paragraph(sourceMarkdown, 'new content'),
    ),
  ).toBe('new content');
});

it('correctly serializes paragraph as a <p> tag', () => {
  const sourceMarkdown = sourceTag('p');
  expect(serialize(paragraph(sourceMarkdown, 'some prose'))).toBe('<p>some prose</p>');

  expect(
    serializeWithOptions(
      { pristineDoc: paragraph(sourceMarkdown, 'some prose') },
      paragraph(sourceMarkdown, 'new content'),
    ),
  ).toBe('<p>new content</p>');
});

it('correctly serializes paragraph with reference link definitions from source document', () => {
  // when unchanged
  const referenceDefinitions = '[link]: https://example.com';
  const paragraphSource = source('some prose with a reference [link][link]', 'p');
  const linkSource = source('[link][link]', 'a');

  const doc = paragraph(
    paragraphSource,
    text('some prose with a reference '),
    link({ href: 'https://example.com', ...linkSource }, 'link'),
  );
  expect(serializeWithOptions({ referenceDefinitions, pristineDoc: doc }, doc)).toBe(
    'some prose with a reference [link][link]\n\n[link]: https://example.com',
  );

  // when paragraph changed but link unchanged
  expect(
    serializeWithOptions(
      { referenceDefinitions, pristineDoc: doc },
      paragraph(
        paragraphSource,
        text('some prose with a reference '),
        link({ href: 'https://example.com', ...linkSource }, 'link'),
        text(' changed'),
      ),
    ),
  ).toBe('some prose with a reference [link][link] changed\n\n[link]: https://example.com');

  // both paragraph and link changed
  expect(
    serializeWithOptions(
      { referenceDefinitions, pristineDoc: doc },
      paragraph(
        paragraphSource,
        text('some prose with a reference '),
        link({ href: 'https://example.com', ...linkSource }, 'link changed'),
      ),
    ),
  ).toBe(
    'some prose with a reference [link changed](https://example.com)\n\n[link]: https://example.com',
  );
});
