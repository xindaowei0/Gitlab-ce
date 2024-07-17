import { defaultMarkdownSerializer } from '~/lib/prosemirror_markdown_serializer';

const heading = (state, node) => {
  if (state.options.skipEmptyNodes && !node.childCount) return;

  defaultMarkdownSerializer.nodes.heading(state, node);
};

export default heading;
