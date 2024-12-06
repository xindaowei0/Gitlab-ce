import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { GlCollapsibleListbox } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import WorkItemDescriptionTemplateListbox from '~/work_items/components/work_item_description_template_listbox.vue';
import descriptionTemplatesListQuery from '~/work_items/graphql/work_item_description_templates_list.query.graphql';

Vue.use(VueApollo);

const mockTemplatesList = [
  { name: 'template 1', __typename: 'WorkItemDescriptionTemplate' },
  { name: 'template 2', __typename: 'WorkItemDescriptionTemplate' },
  { name: 'template 3', __typename: 'WorkItemDescriptionTemplate' },
  { name: 'template 4', __typename: 'WorkItemDescriptionTemplate' },
];

const mockDescriptionTemplatesResult = {
  data: {
    namespace: {
      __typename: 'Namespace',
      id: 'gid://gitlab/Project/1',
      workItemDescriptionTemplates: {
        __typename: 'WorkItemDescriptionTemplateConnection',
        nodes: mockTemplatesList,
      },
    },
  },
};

const handler = jest.fn().mockResolvedValue(mockDescriptionTemplatesResult);

describe('WorkItemDescriptionTemplateListbox', () => {
  let wrapper;

  const createComponent = ({ template } = {}) => {
    wrapper = mount(WorkItemDescriptionTemplateListbox, {
      apolloProvider: createMockApollo([[descriptionTemplatesListQuery, handler]]),
      propsData: {
        fullPath: 'gitlab-org/gitlab',
        template,
      },
    });
  };

  const findListbox = () => wrapper.findComponent(GlCollapsibleListbox);

  describe('when there is no template already selected', () => {
    beforeEach(() => {
      createComponent();
    });

    it('mounts', () => {
      expect(wrapper.exists()).toBe(true);
    });

    it('renders a collapsible-listbox component', () => {
      expect(findListbox().exists()).toBe(true);
    });

    it('displays "Choose a template" by default', () => {
      expect(findListbox().text()).toContain('Choose a template');
    });

    it('displays a header in the listbox that says "Select template"', () => {
      expect(findListbox().text()).toContain('Select template');
    });
  });

  describe('when there is already a template selected', () => {
    beforeEach(() => {
      createComponent({
        template: mockTemplatesList[0].name,
      });
    });

    it('displays the template name in the listbox', () => {
      expect(findListbox().text()).toContain(mockTemplatesList[0].name);
    });
  });

  describe('when the listbox is opened', () => {
    beforeEach(() => {
      createComponent();
      findListbox().vm.$emit('shown');
    });

    it('requests the description templates', () => {
      expect(handler).toHaveBeenCalled();
    });

    it('shows a loading spinner', () => {
      expect(findListbox().props('loading')).toBe(true);
    });

    describe('and the results have been fetched', () => {
      beforeEach(waitForPromises);

      it('displays a list of templates', () => {
        const text = findListbox().text();
        for (const template of mockTemplatesList) {
          expect(text).toContain(template.name);
        }
      });

      it('allows searching to narrow down results', async () => {
        findListbox().vm.$emit('search', 'cool template bro');
        await waitForPromises();
        expect(handler).toHaveBeenCalledWith({
          fullPath: 'gitlab-org/gitlab',
          search: 'cool template bro',
        });
      });
    });
  });

  describe('when a template is selected from the list', () => {
    beforeEach(async () => {
      createComponent();
      findListbox().vm.$emit('shown');
      await waitForPromises();
      findListbox().vm.$emit('select', mockTemplatesList[0]);
    });

    it('emits the selected template', () => {
      expect(wrapper.emitted('selectTemplate')).toEqual([[mockTemplatesList[0]]]);
    });
  });
});
