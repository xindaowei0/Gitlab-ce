import { uniqueId } from 'lodash';
import { builders } from 'prosemirror-test-builder';
import Sourcemap from '~/content_editor/extensions/sourcemap';
import MarkdownSerializer from '~/content_editor/services/markdown_serializer';
import { createTiptapEditor } from './test_utils';

jest.mock('~/emoji');

export const tiptapEditor = createTiptapEditor([Sourcemap]);
const { doc, ...b } = builders(tiptapEditor.schema);
const text = (val) => tiptapEditor.state.schema.text(val);
const docWithAttrs = (attrs, ...content) => Object.assign(doc(...content), { attrs });

export { b as builders, doc, text };

export const serializeWithOptions = (
  { pristineDoc, referenceDefinitions = '', ...options },
  ...content
) =>
  new MarkdownSerializer().serialize(
    {
      doc: doc(...content),
      pristineDoc: pristineDoc && docWithAttrs({ referenceDefinitions }, pristineDoc),
    },
    options,
  );

export const serialize = (...content) =>
  new MarkdownSerializer().serialize({ doc: doc(...content), pristineDoc: doc(...content) });

export const source = (sourceMarkdown, sourceTagName) => ({
  sourceMarkdown,
  sourceMapKey: uniqueId('key-'),
  sourceTagName,
});

export const sourceTag = (sourceTagName) => ({ sourceTagName });
