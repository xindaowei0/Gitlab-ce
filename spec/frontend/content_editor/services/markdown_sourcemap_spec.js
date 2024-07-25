import { builders } from 'prosemirror-test-builder';
import Bold from '~/content_editor/extensions/bold';
import BulletList from '~/content_editor/extensions/bullet_list';
import Code from '~/content_editor/extensions/code';
import Italic from '~/content_editor/extensions/italic';
import ListItem from '~/content_editor/extensions/list_item';
import TaskList from '~/content_editor/extensions/task_list';
import TaskItem from '~/content_editor/extensions/task_item';
import Sourcemap from '~/content_editor/extensions/sourcemap';
import Strike from '~/content_editor/extensions/strike';
import markdownDeserializer from '~/content_editor/services/gl_api_markdown_deserializer';
import { getFullSource } from '~/content_editor/services/markdown_sourcemap';
import { createTestEditor } from '../test_utils';

const BULLET_LIST_MARKDOWN = `+ list item 1
+ list item 2
  - embedded list item 3`;
const BULLET_LIST_HTML = `<ul data-sourcepos="1:1-3:24" dir="auto">
  <li data-sourcepos="1:1-1:13">list item 1</li>
  <li data-sourcepos="2:1-3:24">list item 2
    <ul data-sourcepos="3:3-3:24">
      <li data-sourcepos="3:3-3:24">embedded list item 3</li>
    </ul>
  </li>
</ul>`;

const MALFORMED_BULLET_LIST_HTML =
  `<ul data-sourcepos="1:1-3:24" dir="auto">
  <li data-sourcepos="1:1-1:13">list item 1</li>` +
  // below line has malformed sourcepos
  `<li data-sourcepos="5:1-5:24">list item 2
    <ul data-sourcepos="3:3-3:24">
      <li data-sourcepos="3:3-3:24">embedded list item 3</li>
    </ul>
  </li>
</ul>`;

const BULLET_TASK_LIST_MARKDOWN = `- [ ] list item 1
+ [x] checked list item 2
  + [ ] embedded list item 1
  - [x] checked embedded list item 2`;
const BULLET_TASK_LIST_HTML = `<ul data-sourcepos="1:1-4:36" class="task-list" dir="auto">
  <li data-sourcepos="1:1-1:17" class="task-list-item"><input type="checkbox" class="task-list-item-checkbox"> list item 1</li>
  <li data-sourcepos="2:1-4:36" class="task-list-item"><input type="checkbox" class="task-list-item-checkbox" checked> checked list item 2
    <ul data-sourcepos="3:3-4:36" class="task-list">
      <li data-sourcepos="3:3-3:28" class="task-list-item"><input type="checkbox" class="task-list-item-checkbox"> embedded list item 1</li>
      <li data-sourcepos="4:3-4:36" class="task-list-item"><input type="checkbox" class="task-list-item-checkbox" checked> checked embedded list item 2</li>
    </ul>
  </li>
</ul>`;

const PARAGRAPHS_MARKDOWN = `You could bold with **asterisks** or you could bold with __underscores__. You could even bold with <strong>strong</strong> or <b>b</b> html tags. You could add newlines in your paragraph, or \`code\` tags with \`\` nested \`backticks\` \`\`.

You could italicise with *asterisks* or you could italicise with _underscores_. You could even italicise with <em>em</em> or <i>i</i> html tags.

As long as you don't touch a paragraph, it will ~~discard~~ <s>destroy</s> <del>delete</del> <strike>remove</strike> preserve the original markdown style.`;
const PARAGRAPHS_HTML = `<p data-sourcepos="1:1-1:233" dir="auto">
  You could bold with <strong data-sourcepos="1:21-1:33">asterisks</strong> or you could bold with
  <strong data-sourcepos="1:58-1:72">underscores</strong>. You could even bold with
  <strong>strong</strong> or <b>b</b> html tags. You could add newlines in your paragraph,
  or <code data-sourcepos="1:193-1:196">code</code> tags with
  <code data-sourcepos="1:211-1:230">nested \`backticks\`</code>.
</p>
<p data-sourcepos="3:1-3:144" dir="auto">
  You could italicise with <em data-sourcepos="3:26-3:36">asterisks</em> or
  you could italicise with <em data-sourcepos="3:66-3:78">underscores</em>.
  You could even italicise with <em>em</em> or <i>i</i> html tags.
</p>
<p data-sourcepos="5:1-5:154" dir="auto">
  As long as you don't touch a paragraph, it will
  <del data-sourcepos="5:49-5:59">discard</del> <s>destroy</s> <del>delete</del>
  <strike>remove</strike> preserve the original markdown style.
</p>`;

const tiptapEditor = createTestEditor({
  extensions: [BulletList, ListItem, TaskList, TaskItem, Sourcemap, Bold, Italic, Strike, Code],
});

const { doc, bulletList, listItem, taskList, taskItem, paragraph, bold, italic, strike, code } =
  builders(tiptapEditor.schema);

const text = (val) => tiptapEditor.state.schema.text(val);

const sourceAttrs = jest.fn().mockImplementation((sourceTagName, sourceMapKey, sourceMarkdown) => ({
  sourceTagName,
  sourceMapKey,
  sourceMarkdown,
}));

const bulletListDoc = () =>
  doc(
    bulletList(
      { bullet: '+', ...sourceAttrs('ul', '1:1-3:24', BULLET_LIST_MARKDOWN) },
      listItem(sourceAttrs('li', '1:1-1:13', '+ list item 1'), paragraph('list item 1')),
      listItem(
        sourceAttrs('li', '2:1-3:24', '+ list item 2\n  - embedded list item 3'),
        paragraph('list item 2'),
        bulletList(
          { bullet: '-', ...sourceAttrs('ul', '3:3-3:24', '  - embedded list item 3') },
          listItem(
            sourceAttrs('li', '3:3-3:24', '  - embedded list item 3'),
            paragraph('embedded list item 3'),
          ),
        ),
      ),
    ),
  );

const bulletListDocWithMalformedSourcepos = () =>
  doc(
    bulletList(
      { bullet: '+', ...sourceAttrs('ul', '1:1-3:24', BULLET_LIST_MARKDOWN) },
      listItem(sourceAttrs('li', '1:1-1:13', '+ list item 1'), paragraph('list item 1')),
      listItem(
        // source not included for out of bounds list item here
        sourceAttrs('li', '5:1-5:24'),
        paragraph('list item 2'),
        bulletList(
          { bullet: '-', ...sourceAttrs('ul', '3:3-3:24', '  - embedded list item 3') },
          listItem(
            sourceAttrs('li', '3:3-3:24', '  - embedded list item 3'),
            paragraph('embedded list item 3'),
          ),
        ),
      ),
    ),
  );

const bulletTaskListDoc = () =>
  doc(
    taskList(
      { bullet: '-', ...sourceAttrs('ul', '1:1-4:36', BULLET_TASK_LIST_MARKDOWN) },
      taskItem(sourceAttrs('li', '1:1-1:17', '- [ ] list item 1'), paragraph('list item 1')),
      taskItem(
        {
          ...sourceAttrs(
            'li',
            '2:1-4:36',
            '+ [x] checked list item 2\n  + [ ] embedded list item 1\n  - [x] checked embedded list item 2',
          ),
          checked: true,
        },
        paragraph('checked list item 2'),
        taskList(
          {
            bullet: '+',
            ...sourceAttrs(
              'ul',
              '3:3-4:36',
              '  + [ ] embedded list item 1\n  - [x] checked embedded list item 2',
            ),
          },
          taskItem(
            sourceAttrs('li', '3:3-3:28', '  + [ ] embedded list item 1'),
            paragraph('embedded list item 1'),
          ),
          taskItem(
            {
              ...sourceAttrs('li', '4:3-4:36', '  - [x] checked embedded list item 2'),
              checked: true,
            },
            paragraph('checked embedded list item 2'),
          ),
        ),
      ),
    ),
  );

const paragraphsDoc = () =>
  doc(
    paragraph(
      sourceAttrs(
        'p',
        '1:1-1:233',
        'You could bold with **asterisks** or you could bold with __underscores__. You could even bold with <strong>strong</strong> or <b>b</b> html tags. You could add newlines in your paragraph, or `code` tags with `` nested `backticks` ``.',
      ),
      text('You could bold with '),
      bold(sourceAttrs('strong', '1:21-1:33', '**asterisks**'), 'asterisks'),
      text(' or you could bold with '),
      bold(sourceAttrs('strong', '1:58-1:72', '__underscores__'), 'underscores'),
      text('. You could even bold with '),
      bold(sourceAttrs('strong'), 'strong'),
      text(' or '),
      bold(sourceAttrs('b'), 'b'),
      text(' html tags. You could add newlines in your paragraph, or '),
      code(sourceAttrs('code', '1:193-1:196', 'code'), 'code'),
      text(' tags with '),
      code(sourceAttrs('code', '1:211-1:230', ' nested `backticks` '), 'nested `backticks`'),
      text('.'),
    ),
    paragraph(
      sourceAttrs(
        'p',
        '3:1-3:144',
        'You could italicise with *asterisks* or you could italicise with _underscores_. You could even italicise with <em>em</em> or <i>i</i> html tags.',
      ),
      text('You could italicise with '),
      italic(sourceAttrs('em', '3:26-3:36', '*asterisks*'), 'asterisks'),
      text(' or you could italicise with '),
      italic(sourceAttrs('em', '3:66-3:78', '_underscores_'), 'underscores'),
      text('. You could even italicise with '),
      italic(sourceAttrs('em'), 'em'),
      text(' or '),
      italic(sourceAttrs('i'), 'i'),
      text(' html tags.'),
    ),
    paragraph(
      sourceAttrs(
        'p',
        '5:1-5:154',
        "As long as you don't touch a paragraph, it will ~~discard~~ <s>destroy</s> <del>delete</del> <strike>remove</strike> preserve the original markdown style.",
      ),
      text("As long as you don't touch a paragraph, it will "),
      strike(sourceAttrs('del', '5:49-5:59', '~~discard~~'), 'discard'),
      text(' '),
      strike({ ...sourceAttrs('s'), htmlTag: 's' }, 'destroy'),
      text(' '),
      strike(sourceAttrs('del'), 'delete'),
      text(' '),
      strike({ ...sourceAttrs('strike'), htmlTag: 'strike' }, 'remove'),
      text(' preserve the original markdown style.'),
    ),
  );

describe('content_editor/services/markdown_sourcemap', () => {
  describe('getFullSource', () => {
    it.each`
      lastChild                                                                | expected
      ${null}                                                                  | ${[]}
      ${{ nodeName: 'paragraph' }}                                             | ${[]}
      ${{ nodeName: '#comment', textContent: null }}                           | ${[]}
      ${{ nodeName: '#comment', textContent: '+ list item 1\n+ list item 2' }} | ${['+ list item 1', '+ list item 2']}
    `('with lastChild=$lastChild, returns $expected', ({ lastChild, expected }) => {
      const element = {
        ownerDocument: {
          body: {
            lastChild,
          },
        },
      };

      expect(getFullSource(element)).toEqual(expected);
    });
  });

  describe('when preserveMarkdown feature is enabled', () => {
    beforeEach(() => {
      gon.features = { preserveMarkdown: true };
    });

    afterEach(() => {
      gon.features = {};
    });

    it.each`
      description                               | sourceMarkdown               | sourceHTML                    | expectedDoc
      ${'bullet list'}                          | ${BULLET_LIST_MARKDOWN}      | ${BULLET_LIST_HTML}           | ${bulletListDoc}
      ${'bullet list with malformed sourcepos'} | ${BULLET_LIST_MARKDOWN}      | ${MALFORMED_BULLET_LIST_HTML} | ${bulletListDocWithMalformedSourcepos}
      ${'bullet task list'}                     | ${BULLET_TASK_LIST_MARKDOWN} | ${BULLET_TASK_LIST_HTML}      | ${bulletTaskListDoc}
      ${'paragraphs with inline elements'}      | ${PARAGRAPHS_MARKDOWN}       | ${PARAGRAPHS_HTML}            | ${paragraphsDoc}
    `(
      'gets markdown source for a rendered $description',
      async ({ sourceMarkdown, sourceHTML, expectedDoc }) => {
        const { document } = await markdownDeserializer({
          render: () => ({
            body: sourceHTML,
          }),
        }).deserialize({
          schema: tiptapEditor.schema,
          markdown: sourceMarkdown,
        });

        expect(document.content.toJSON()).toEqual(expectedDoc().content.toJSON());
      },
    );
  });

  describe('when preserveMarkdown feature is disabled', () => {
    beforeEach(() => {
      sourceAttrs.mockImplementation(() => ({}));
    });

    it.each`
      description                               | sourceMarkdown               | sourceHTML                    | expectedDoc
      ${'bullet list'}                          | ${BULLET_LIST_MARKDOWN}      | ${BULLET_LIST_HTML}           | ${bulletListDoc}
      ${'bullet list with malformed sourcepos'} | ${BULLET_LIST_MARKDOWN}      | ${MALFORMED_BULLET_LIST_HTML} | ${bulletListDocWithMalformedSourcepos}
      ${'bullet task list'}                     | ${BULLET_TASK_LIST_MARKDOWN} | ${BULLET_TASK_LIST_HTML}      | ${bulletTaskListDoc}
      ${'paragraphs with inline elements'}      | ${PARAGRAPHS_MARKDOWN}       | ${PARAGRAPHS_HTML}            | ${paragraphsDoc}
    `(
      'does not include any source information for $description',
      async ({ sourceMarkdown, sourceHTML, expectedDoc }) => {
        const { document } = await markdownDeserializer({
          render: () => ({
            body: sourceHTML,
          }),
        }).deserialize({
          schema: tiptapEditor.schema,
          markdown: sourceMarkdown,
        });

        expect(document.content.toJSON()).toEqual(expectedDoc().content.toJSON());
      },
    );
  });
});
