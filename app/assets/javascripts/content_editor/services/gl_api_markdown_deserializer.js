import { DOMParser as ProseMirrorDOMParser } from '@tiptap/pm/model';
import { unified } from 'unified';
import remarkParse from 'remark-parse';
import { replaceCommentsWith } from '~/lib/utils/dom_utils';

const markdownToAst = (markdown) => {
  return unified().use(remarkParse).parse(markdown);
};

const extractReferenceDefinitions = (markdown) => {
  const ast = markdownToAst(markdown);

  return ast.children
    .filter((node) => {
      return node.type === 'definition';
    })
    .map((node) => {
      const { start, end } = node.position;
      return markdown.substring(start.offset, end.offset);
    })
    .join('\n');
};

export default ({ render }) => {
  /**
   * Converts a Markdown string into a ProseMirror JSONDocument based
   * on a ProseMirror schema.
   *
   * @param {Object} options — The schema and content for deserialization
   * @param {ProseMirror.Schema} params.schema A ProseMirror schema that defines
   * the types of content supported in the document
   * @param {String} params.content An arbitrary markdown string
   *
   * @returns An object with the following properties:
   *  - document: A ProseMirror document object generated from the deserialized Markdown
   *  - dom: The Markdown Deserializer renders Markdown as HTML to generate the ProseMirror
   *    document. The dom property contains the HTML generated from the Markdown Source.
   */
  return {
    deserialize: async ({ schema, markdown }) => {
      const html = markdown ? await render(markdown) : '<p></p>';
      const parser = new DOMParser();
      const { body } = parser.parseFromString(`<body>${html}</body>`, 'text/html');

      replaceCommentsWith(body, 'comment');

      // append original source as a comment that nodes can access
      body.append(document.createComment(markdown));

      const doc = ProseMirrorDOMParser.fromSchema(schema).parse(body);

      doc.attrs = {
        source: markdown,
        referenceDefinitions: extractReferenceDefinitions(markdown),
      };

      return { document: doc };
    },
  };
};
