import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { shallowMount } from '@vue/test-utils';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import InstanceSection from '~/performance_bar/components/info_modal/instance_section.vue';
import InfoSection from '~/performance_bar/components/info_modal/info_section.vue';
import getInstanceSaas from '~/performance_bar/graphql/queries/get_instance_saas.query.graphql';

Vue.use(VueApollo);

let wrapper;
const instanceSaasMockResponse = jest.fn();

const createComponent = () => {
  const handlers = [[getInstanceSaas, instanceSaasMockResponse]];
  const apolloProvider = createMockApollo(handlers);

  wrapper = shallowMount(InstanceSection, {
    apolloProvider,
  });

  return waitForPromises();
};

const findInfoSection = () => wrapper.findComponent(InfoSection);

beforeEach(() => {
  instanceSaasMockResponse.mockResolvedValue({ data: { instanceSaas: false } });
});

describe('Instance Section component', () => {
  it('passes the title prop', () => {
    createComponent();

    expect(findInfoSection().props().title).toBe('Instance');
  });
  describe('loading states', () => {
    describe('when loading', () => {
      beforeEach(() => {
        createComponent();
      });

      it(`passes 'true' as the loading value`, () => {
        expect(findInfoSection().props().isLoading).toBe(true);
      });
    });

    describe('when queries have loaded', () => {
      beforeEach(async () => {
        await createComponent();
      });

      it("passes 'false' as the loading value", () => {
        expect(findInfoSection().props().isLoading).toBe(false);
      });
    });
  });

  describe.each`
    isSaas   | instanceType
    ${false} | ${'self-hosted'}
    ${true}  | ${'saas'}
  `('when instance is $instanceType', ({ isSaas }) => {
    beforeEach(async () => {
      instanceSaasMockResponse.mockResolvedValue({ data: { instanceSaas: isSaas } });
      await createComponent();
    });

    it(`passes ${isSaas} to InfoSection prop`, () => {
      expect(findInfoSection().props().items).toEqual([
        {
          property: 'Running as SAAS',
          value: isSaas,
        },
      ]);
    });
  });
});
