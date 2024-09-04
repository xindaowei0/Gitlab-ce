import { renderTextInline } from '../serialization_helpers';

const emoji = (state, node) => {
  renderTextInline(`:${node.attrs.name}:`, state, node);
};

export default emoji;
