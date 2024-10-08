import {
  serialize,
  serializeWithOptions,
  builders,
  sourceTag,
  source,
} from '../../serialization_utils';

const { paragraph, blockquote, hardBreak, codeBlock, bold } = builders;

it('correctly serializes blockquotes with hard breaks', () => {
  expect(serialize(blockquote('some text', hardBreak(), hardBreak(), 'new line'))).toBe(
    `
> some text\\
> \\
> new line
      `.trim(),
  );
});

it('correctly serializes blockquote with multiple block nodes', () => {
  expect(serialize(blockquote(paragraph('some paragraph'), codeBlock('var x = 10;')))).toBe(
    `
> some paragraph
>
> \`\`\`
> var x = 10;
> \`\`\`
      `.trim(),
  );
});

it('correctly serializes a blockquote with a nested blockquote', () => {
  expect(
    serialize(
      blockquote(
        paragraph('some paragraph'),
        blockquote(paragraph('nested paragraph'), codeBlock('var x = 10;')),
      ),
    ),
  ).toBe(
    `
> some paragraph
>
> > nested paragraph
> >
> > \`\`\`
> > var x = 10;
> > \`\`\`
      `.trim(),
  );
});

it('skips serializing an empty blockquote if skipEmptyNodes=true', () => {
  expect(serializeWithOptions({ skipEmptyNodes: true }, blockquote())).toBe('');
  expect(serializeWithOptions({ skipEmptyNodes: true }, blockquote(paragraph()))).toBe('');
});

it('correctly serializes a multiline blockquote', () => {
  expect(
    serialize(
      blockquote(
        { multiline: true },
        paragraph('some paragraph with ', bold('bold')),
        codeBlock('var y = 10;'),
      ),
    ),
  ).toBe(
    `
>>>
some paragraph with **bold**

\`\`\`
var y = 10;
\`\`\`

>>>
      `.trim(),
  );
});

it('serializes multiple levels of nested multiline blockquotes', () => {
  expect(
    serialize(
      blockquote(
        { multiline: true },
        paragraph('some paragraph with ', bold('bold')),
        blockquote(
          { multiline: true },
          paragraph('some paragraph with ', bold('bold')),
          blockquote({ multiline: true }, paragraph('some paragraph with ', bold('bold'))),
        ),
      ),
    ),
  ).toBe(`>>>>>
some paragraph with **bold**

>>>>
some paragraph with **bold**

>>>
some paragraph with **bold**

>>>

>>>>

>>>>>`);
});

it('serializes a text-only blockquote with an HTML tag as inline', () => {
  expect(serialize(blockquote(sourceTag('blockquote'), paragraph('hello')))).toBe(
    '<blockquote>hello</blockquote>',
  );
});

it('serializes a blockquote with an HTML tag containing markdown as block', () => {
  expect(
    serialize(
      blockquote(
        sourceTag('blockquote'),
        paragraph('Some ', bold('bold'), ' text'),
        codeBlock('const x = 42;'),
      ),
    ),
  ).toBe(
    `<blockquote>

Some **bold** text

\`\`\`
const x = 42;
\`\`\`

</blockquote>`,
  );
});

it('serializes blockquote with a sourcemap (inline)', () => {
  expect(
    serialize(
      blockquote(source('> a\n>\n> b\n>\n> c'), paragraph('a'), paragraph('b'), paragraph('c')),
    ),
  ).toBe(
    `> a
>
> b
>
> c`,
  );

  expect(
    serializeWithOptions(
      {
        pristineDoc: blockquote(
          source('> a\n> b\n> c'),
          paragraph('a'),
          paragraph('b'),
          paragraph('c'),
        ),
      },
      blockquote(source('> d\n\n> b\n\n> c'), paragraph('d'), paragraph('b'), paragraph('c')),
    ),
  ).toBe(
    `> d
>
> b
>
> c`,
  );
});

it('serializes blockquote with a sourcemap (multiline)', () => {
  expect(
    serialize(
      blockquote(
        { ...source('>>>\na\n\nb\n\nc\n>>>'), multiline: true },
        paragraph('a'),
        paragraph('b'),
        paragraph('c'),
      ),
    ),
  ).toBe(
    `>>>
a

b

c
>>>`,
  );

  expect(
    serializeWithOptions(
      {
        pristineDoc: blockquote(
          { ...source('>>>\na\n\nb\n\nc\n>>>'), multiline: true },
          paragraph('a'),
          paragraph('b'),
          paragraph('c'),
        ),
      },
      blockquote(
        { ...source('>>>\nd\n\nb\n\nc\n>>>'), multiline: true },
        paragraph('d'),
        paragraph('b'),
        paragraph('c'),
      ),
    ),
  ).toBe(
    `>>>
d

b

c

>>>`,
  );

  it('ignores sourcemaps for any children of blockquotes', () => {
    //
  });
});
