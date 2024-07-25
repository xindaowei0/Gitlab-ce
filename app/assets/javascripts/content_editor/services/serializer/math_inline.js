import { defaultMarkdownSerializer } from '~/lib/prosemirror_markdown_serializer';
import { preserveUnchangedMark } from '../serialization_helpers';

const mathInline = preserveUnchangedMark({
  open: (...args) => `$${defaultMarkdownSerializer.marks.code.open(...args)}`,
  close: (...args) => `${defaultMarkdownSerializer.marks.code.close(...args)}$`,
  escape: false,
});

export default mathInline;
