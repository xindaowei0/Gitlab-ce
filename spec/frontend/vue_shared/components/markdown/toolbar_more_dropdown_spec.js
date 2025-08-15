import { GlDisclosureDropdown, GlTooltip } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import Tracking from '~/tracking';
import ToolbarMoreDropdown from '~/vue_shared/components/markdown/toolbar_more_dropdown.vue';
import GlqlPopover from '~/vue_shared/components/markdown/glql_popover.vue';
import { updateText } from '~/lib/utils/text_markdown';

jest.mock('~/tracking');
jest.mock('~/lib/utils/text_markdown');
jest.mock('~/content_editor/extensions/code_block_highlight', () => ({
  DEFAULT_GLQL_VIEW_CONTENT:
    'query: assignee = currentUser()\nfields: title, createdAt, milestone, assignee\ntitle: Issues assigned to current user',
}));

describe('ToolbarMoreDropdown', () => {
  let wrapper;

  const createWrapper = () => {
    wrapper = mountExtended(ToolbarMoreDropdown);
  };

  beforeEach(() => {
    createWrapper();
  });

  it('renders the dropdown with correct props', () => {
    const dropdown = wrapper.findComponent(GlDisclosureDropdown);

    expect(dropdown.exists()).toBe(true);
    expect(dropdown.props()).toMatchObject({
      size: 'small',
      category: 'tertiary',
      icon: 'plus',
      toggleText: 'More options',
      textSrOnly: true,
    });
  });

  it('renders the GLQL popover', () => {
    const popover = wrapper.findComponent(GlqlPopover);

    expect(popover.exists()).toBe(true);
    expect(popover.props()).toMatchObject({
      target: 'toolbar-more-dropdown',
      value: true,
    });
  });

  it('hides GLQL popover when dropdown is clicked', async () => {
    const dropdown = wrapper.findComponent(GlDisclosureDropdown);

    await dropdown.vm.$emit('click');

    expect(wrapper.vm.glqlPopoverVisible).toBe(false);
  });

  it('renders tooltip', () => {
    const tooltip = wrapper.findComponent(GlTooltip);

    expect(tooltip.exists()).toBe(true);
    expect(tooltip.props('placement')).toBe('top');
  });

  describe.each`
    name                     | expectedMarkdown                                                                                                                          | trackingProperty
    ${'Alert'}               | ${'> [!NOTE]\n> {text}'}                                                                                                                  | ${'alert'}
    ${'Code block'}          | ${'```\n{text}\n```'}                                                                                                                     | ${'codeBlock'}
    ${'Collapsible section'} | ${'<details>\n<summary>Click to expand</summary>\n\n{text}\n\n</details>'}                                                                | ${'details'}
    ${'Bullet list'}         | ${'- {text}'}                                                                                                                             | ${'bulletList'}
    ${'Ordered list'}        | ${'1. {text}'}                                                                                                                            | ${'orderedList'}
    ${'Task list'}           | ${'- [ ] {text}'}                                                                                                                         | ${'taskList'}
    ${'Horizontal rule'}     | ${'\n---\n'}                                                                                                                              | ${'horizontalRule'}
    ${'Embedded view New'}   | ${'```glql\nquery: assignee = currentUser()\nfields: title, createdAt, milestone, assignee\ntitle: Issues assigned to current user\n```'} | ${'glqlView'}
    ${'Mermaid diagram'}     | ${'```mermaid\ngraph TD;\n    A-->B;\n    A-->C;\n    B-->D;\n    C-->D;\n```'}                                                           | ${'diagram'}
    ${'PlantUML diagram'}    | ${'```plantuml\n@startuml\nAlice -> Bob: Authentication Request\nBob --> Alice: Authentication Response\n@enduml\n```'}                   | ${'diagram'}
    ${'Table of contents'}   | ${'[[_TOC_]]'}                                                                                                                            | ${'tableOfContents'}
  `('when $name option is clicked', ({ name, expectedMarkdown, trackingProperty }) => {
    let mockTextArea;

    beforeEach(() => {
      mockTextArea = document.createElement('textarea');
      document.body.innerHTML = '<div class="md-area"></div>';
      document.querySelector('.md-area').appendChild(mockTextArea);

      // Mock the DOM traversal
      jest.spyOn(wrapper.vm.$el, 'closest').mockReturnValue(document.querySelector('.md-area'));
    });

    afterEach(() => {
      document.body.innerHTML = '';
    });

    it(`inserts correct markdown for ${name}`, async () => {
      const btn = wrapper.findByRole('button', { name });

      await btn.trigger('click');

      expect(updateText).toHaveBeenCalledWith({
        textArea: mockTextArea,
        tag: expectedMarkdown,
        cursorOffset: 0,
        wrap: false,
      });

      expect(Tracking.event).toHaveBeenCalledWith(undefined, 'execute_toolbar_control', {
        label: 'markdown_editor',
        property: trackingProperty,
      });
    });
  });

  describe('getCurrentTextArea', () => {
    it('handles missing textarea gracefully', () => {
      jest.spyOn(wrapper.vm.$el, 'closest').mockReturnValue(null);

      expect(() => wrapper.vm.insertMarkdown('test')).not.toThrow();
      expect(updateText).not.toHaveBeenCalled();
    });
  });

  describe('a11y tests', () => {
    it('sets toggleText and text-sr-only properties to the dropdown', () => {
      const dropdown = wrapper.findComponent(GlDisclosureDropdown);

      expect(dropdown.props()).toMatchObject({
        textSrOnly: true,
        toggleText: 'More options',
      });
    });
  });

  it('shows a "New" badge for the embedded view option', () => {
    const embeddedViewItem = wrapper.vm.items.find((item) => item.text === 'Embedded view');

    expect(embeddedViewItem.badge).toMatchObject({
      text: 'New',
      variant: 'info',
      size: 'small',
      target: '_blank',
      href: '/help/user/glql/_index',
    });
  });
});
