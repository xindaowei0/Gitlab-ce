import {
  GlButton,
  // GlDisclosureDropdown,
  // GlDisclosureDropdownGroup,
  // GlDisclosureDropdownItem,
} from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { extendedWrapper } from 'helpers/vue_test_utils_helper';
import CommentTypeDropdown from '~/notes/components/comment_type_dropdown.vue';
import * as constants from '~/notes/constants';
import { COMMENT_FORM } from '~/notes/i18n';

describe('CommentTypeDropdown component', () => {
  let wrapper;

  const findCommentButton = () => wrapper.findComponent(GlButton);
  const findCommentDropdownItem = () => wrapper.findByTestId('comment-menu-item');
  const findThreadDropdownItem = () => wrapper.findByTestId('discussion-menu-item');

  const mountComponent = ({ props = {} } = {}) => {
    wrapper = extendedWrapper(
      mount(CommentTypeDropdown, {
        propsData: {
          noteableDisplayName: 'issue',
          ...props,
        },
        stubs: {
          // GlDisclosureDropdown,
          // GlDisclosureDropdownGroup,
          // GlDisclosureDropdownItem,
        },
      }),
    );
  };

  it('has correct button type for quick submit', () => {
    mountComponent();

    expect(findCommentButton().attributes('type')).toBe('submit');
  });

  it.each`
    isInternalNote | isReviewDropdown | buttonText
    ${false}       | ${false}         | ${COMMENT_FORM.comment}
    ${true}        | ${false}         | ${COMMENT_FORM.internalComment}
    ${false}       | ${true}          | ${COMMENT_FORM.addToReviewButton.saveComment}
    ${true}        | ${true}          | ${COMMENT_FORM.internalComment}
  `(
    'Should label action button as "$buttonText" for comment when `isInternalNote` is $isInternalNote and `isReviewDropdown` is $isReviewDropdown',
    ({ isInternalNote, isReviewDropdown, buttonText }) => {
      mountComponent({ props: { isInternalNote, isReviewDropdown } });

      expect(findCommentButton().text()).toBe(buttonText);
    },
  );

  it.each`
    noteType                | type
    ${constants.COMMENT}    | ${constants.COMMENT}
    ${constants.DISCUSSION} | ${constants.DISCUSSION}
  `('Should emit click event with arg "$type" when clicking on "$noteType" dropdown item', () => {
    mountComponent();

    findCommentDropdownItem().find('button').trigger('click');
    findThreadDropdownItem().find('button').trigger('click');

    expect(wrapper.emitted('click')[0]).toEqual([constants.COMMENT]);
    expect(wrapper.emitted('click')[1]).toEqual([constants.DISCUSSION]);
  });

  it('Should emit click event with arg "comment" when clicking on the action button', () => {
    mountComponent();

    findCommentButton().vm.$emit('click');

    expect(wrapper.emitted('click')[0]).toEqual(['comment']);
  });
});
