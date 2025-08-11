import { GlAlert, GlCard } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import SchemaSection from '~/admin/database_diagnostics/components/schema_section.vue';
import { complexIssueData } from '../schema_mock_data';

describe('SchemaSection component', () => {
  let wrapper;

  const defaultProps = {
    title: 'Test Section',
    sectionKey: 'testSection',
    issues: {},
    isExpanded: false,
  };

  const findCard = () => wrapper.findComponent(GlCard);
  const findSuccessAlert = () => wrapper.findComponent(GlAlert);

  const createComponent = ({ props = {} } = {}) => {
    wrapper = mountExtended(SchemaSection, {
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  };

  describe('when no issues exist', () => {
    beforeEach(() => {
      createComponent({ props: { issues: {} } });
    });

    it('wraps content in a card', () => {
      expect(findCard().exists()).toBe(true);
    });

    it('shows success alert message', () => {
      expect(findSuccessAlert().exists()).toBe(true);
      expect(findSuccessAlert().props('variant')).toBe('success');
      expect(findSuccessAlert().text()).toBe('No issues detected.');
    });
  });

  describe('when issues exist', () => {
    beforeEach(() => {
      createComponent({ props: { issues: complexIssueData } });
    });

    it('wraps content in a card', () => {
      expect(findCard().exists()).toBe(true);
    });

    it('does not show success alert', () => {
      expect(findSuccessAlert().exists()).toBe(false);
    });
  });

  describe('when expanded with issues', () => {
    beforeEach(() => {
      createComponent({
        props: {
          issues: complexIssueData,
          isExpanded: true,
        },
      });
    });

    it('displays expanded content', () => {
      const expandedContent = wrapper.find('.gl-p-3');
      expect(expandedContent.exists()).toBe(true);
    });

    it('shows category headers for each issue type', () => {
      const text = wrapper.text().replace(/\s+/g, ' '); // Normalize whitespace
      expect(text).toContain('Missing');
      expect(text).toContain('Extra');
      expect(text).toContain('Invalid');
      expect(text).toContain('Inconsistent');
    });

    it('displays individual issues within categories', () => {
      const text = wrapper.text().replace(/\s+/g, ' '); // Normalize whitespace
      expect(text).toContain('missing_index_1');
      expect(text).toContain('missing_index_2');
      expect(text).toContain('extra_column_1');
      expect(text).toContain('invalid_constraint_1');
      expect(text).toContain('inconsistent_data_1');
      expect(text).toContain('inconsistent_data_2');
    });
  });

  describe('when collapsed with issues', () => {
    beforeEach(() => {
      createComponent({
        props: {
          issues: complexIssueData,
          isExpanded: false,
        },
      });
    });

    it('does not display expanded content', () => {
      const expandedContent = wrapper.find('.gl-p-3');
      expect(expandedContent.exists()).toBe(false);
    });
  });

  describe('with mixed issue types', () => {
    beforeEach(() => {
      const partialIssues = {
        missing: ['item1', 'item2'],
        extra: [], // Empty array
        invalid: ['item3'],
        // inconsistent missing entirely
      };

      createComponent({
        props: {
          issues: partialIssues,
          isExpanded: true,
        },
      });
    });

    it('shows only categories that have issues', () => {
      const text = wrapper.text().replace(/\s+/g, ' '); // Normalize whitespace
      expect(text).toContain('Missing');
      expect(text).toContain('Invalid');
      expect(text).toContain('item1');
      expect(text).toContain('item3');
    });
  });

  describe('component behavior with different props', () => {
    it('renders correctly with minimal required props', () => {
      createComponent({
        props: {
          title: 'Test Section',
          sectionKey: 'test',
        },
      });

      expect(findCard().exists()).toBe(true);
      expect(findSuccessAlert().exists()).toBe(true);
    });

    it('handles different title values', () => {
      const titles = ['Indexes', 'Tables', 'Foreign Keys', 'Sequences'];

      titles.forEach((title) => {
        createComponent({
          props: {
            title,
            sectionKey: title.toLowerCase(),
          },
        });

        expect(wrapper.text()).toContain(title);
        expect(findCard().exists()).toBe(true);
      });
    });
  });

  describe('edge cases', () => {
    it('handles empty issues object', () => {
      createComponent({ props: { issues: {} } });

      expect(findSuccessAlert().exists()).toBe(true);
      expect(findSuccessAlert().text()).toBe('No issues detected.');
    });

    it('handles issues with empty arrays', () => {
      const emptyArrayIssues = {
        missing: [],
        extra: [],
        invalid: [],
        inconsistent: [],
      };

      createComponent({ props: { issues: emptyArrayIssues } });

      expect(findSuccessAlert().exists()).toBe(true);
    });

    it('handles mixed empty and populated arrays when expanded', () => {
      const mixedIssues = {
        missing: ['item1'],
        extra: [],
        invalid: ['item2', 'item3'],
        inconsistent: [],
      };

      createComponent({
        props: {
          issues: mixedIssues,
          isExpanded: true,
        },
      });

      const text = wrapper.text().replace(/\s+/g, ' '); // Normalize whitespace
      expect(text).toContain('Missing');
      expect(text).toContain('Invalid');
      expect(text).toContain('item1');
      expect(text).toContain('item2');
      expect(text).toContain('item3');
    });
  });

  describe('component stability', () => {
    it('renders without crashing with various props', () => {
      const testCases = [
        { issues: {} },
        { issues: complexIssueData },
        { issues: complexIssueData, isExpanded: true },
        { issues: { missing: ['test'] }, isExpanded: false },
      ];

      testCases.forEach((props) => {
        expect(() => {
          createComponent({ props });
        }).not.toThrow();

        expect(findCard().exists()).toBe(true);
      });
    });

    it('maintains consistent card structure across states', () => {
      // No issues
      createComponent({ props: { issues: {} } });
      expect(findCard().exists()).toBe(true);

      // With issues
      createComponent({ props: { issues: complexIssueData } });
      expect(findCard().exists()).toBe(true);

      // Expanded
      createComponent({ props: { issues: complexIssueData, isExpanded: true } });
      expect(findCard().exists()).toBe(true);
    });
  });
});
