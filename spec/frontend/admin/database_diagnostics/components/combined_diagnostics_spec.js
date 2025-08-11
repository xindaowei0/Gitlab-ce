import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import CombinedDiagnostics from '~/admin/database_diagnostics/components/combined_diagnostics.vue';
import CollationCheckerApp from '~/admin/database_diagnostics/components/collation_checker_app.vue';
import SchemaCheckerApp from '~/admin/database_diagnostics/components/schema_checker_app.vue';

describe('CombinedDiagnostics component', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(CombinedDiagnostics);
  };

  const findCollationChecker = () => wrapper.findComponent(CollationCheckerApp);
  const findSchemaChecker = () => wrapper.findComponent(SchemaCheckerApp);
  const findSections = () => wrapper.findAll('section');
  const findContainer = () => wrapper.find('.diagnostics-container');

  beforeEach(() => {
    createComponent();
  });

  describe('component structure', () => {
    it('renders main container with proper class', () => {
      expect(findContainer().exists()).toBe(true);
      expect(findContainer().classes()).toContain('diagnostics-container');
    });

    it('renders both diagnostic components', () => {
      expect(findCollationChecker().exists()).toBe(true);
      expect(findSchemaChecker().exists()).toBe(true);
    });

    it('wraps each component in semantic section elements', () => {
      const sections = findSections();
      expect(sections).toHaveLength(2);

      sections.wrappers.forEach((section) => {
        expect(section.element.tagName).toBe('SECTION');
      });
    });

    it('applies proper spacing to sections', () => {
      const sections = findSections();
      sections.wrappers.forEach((section) => {
        expect(section.classes()).toContain('gl-mb-8');
      });
    });
  });

  describe('component ordering', () => {
    it('renders CollationCheckerApp in first section', () => {
      const sections = findSections();
      const firstSection = sections.at(0);

      expect(firstSection.findComponent(CollationCheckerApp).exists()).toBe(true);
      expect(firstSection.findComponent(SchemaCheckerApp).exists()).toBe(false);
    });

    it('renders SchemaCheckerApp in second section', () => {
      const sections = findSections();
      const secondSection = sections.at(1);

      expect(secondSection.findComponent(CollationCheckerApp).exists()).toBe(false);
      expect(secondSection.findComponent(SchemaCheckerApp).exists()).toBe(true);
    });

    it('maintains correct visual hierarchy', () => {
      const sections = findSections();
      const firstSection = sections.at(0);
      const secondSection = sections.at(1);

      // First section should come before second section in DOM
      expect(firstSection.element.nextElementSibling).toBe(secondSection.element);
    });
  });

  describe('component isolation', () => {
    it('does not pass any props to child components', () => {
      // Both components use dependency injection, so no props needed
      expect(findCollationChecker().props()).toEqual({});
      expect(findSchemaChecker().props()).toEqual({});
    });

    it('provides independent containers for error isolation', () => {
      const collationSection = findCollationChecker().element.closest('section');
      const schemaSection = findSchemaChecker().element.closest('section');

      expect(collationSection).not.toBe(schemaSection);
    });

    it('allows components to function independently', () => {
      // Components should not be nested within each other
      const collationParent = findCollationChecker().element.parentElement;
      const schemaParent = findSchemaChecker().element.parentElement;

      expect(collationParent).not.toBe(schemaParent);
    });
  });

  describe('template simplicity', () => {
    it('has minimal template structure', () => {
      const html = wrapper.html();

      // Should contain exactly what we expect, no more
      expect(html).toContain('diagnostics-container');
      expect(html).toContain('collation-checker-app');
      expect(html).toContain('schema-checker-app');
    });
  });
});
