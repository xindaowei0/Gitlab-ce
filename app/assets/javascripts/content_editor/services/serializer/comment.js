import { openTag, closeTag } from '../serialization_helpers';

const generateCommentTag = (wrapTagName = openTag) => {
  return (_, mark) => {
    const type = /^(<comment).*/.exec(mark.attrs.sourceMarkdown)?.[1];

    switch (type) {
      // eslint-disable-next-line @gitlab/require-i18n-strings
      case '<comment':
        return wrapTagName('comment');
      default:
        return wrapTagName('comment', mark.attrs);
    }
  };
};

export const comment = {
  open: generateCommentTag(),
  close: generateCommentTag(closeTag),
  mixable: true,
  expelEnclosingWhitespace: true,
};
